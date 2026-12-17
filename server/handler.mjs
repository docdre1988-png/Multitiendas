import { createClient } from '@supabase/supabase-js';
import { authenticated, token, cookie, equal, sessionConfigured, sameOrigin } from './auth.mjs';
let client;
function db() { if (!process.env.MULTIDEPORTES_SUPABASE_URL || !process.env.MULTIDEPORTES_SUPABASE_SERVICE_ROLE_KEY) throw new Error('Falta conectar Supabase en las variables del servidor.'); return client ??= createClient(process.env.MULTIDEPORTES_SUPABASE_URL, process.env.MULTIDEPORTES_SUPABASE_SERVICE_ROLE_KEY, { auth: { persistSession: false, autoRefreshToken: false } }); }
const text = (v, max = 200) => typeof v === 'string' && v.trim().length <= max ? v.trim() : '';
function validate(kind, raw) {
  const name = text(raw.name); if (!name) throw new Error('El nombre es obligatorio (máximo 200 caracteres).');
  if (kind === 'categories') return { name, subtitle: text(raw.subtitle) };
  if (!Number.isFinite(raw.price) || raw.price < 0 || raw.price > 999999) throw new Error('Precio inválido.');
  if (!Array.isArray(raw.sizes) || raw.sizes.length > 30 || raw.sizes.some(s => !text(s, 60))) throw new Error('Indica hasta 30 opciones válidas o déjalas vacías para consultas.');
  const image = text(raw.image, 2000); if (image && !image.startsWith('/images/') && !/^https:\/\//.test(image)) throw new Error('Imagen inválida.');
  const extras = {};
  if (raw.images !== undefined) { if (!Array.isArray(raw.images) || raw.images.length > 10 || raw.images.some(s => typeof s !== 'string' || s.length > 2000 || (!s.startsWith('/images/') && !/^https:\/\//.test(s)))) throw new Error('Galería inválida.'); extras.images = raw.images; }
  if (raw.stock !== undefined) { if (raw.stock !== null && (!Number.isInteger(raw.stock) || raw.stock < 0)) throw new Error('Stock inválido.'); extras.stock = raw.stock; }
  if (raw.originalPrice !== undefined) { if (raw.originalPrice !== null && (!Number.isFinite(raw.originalPrice) || raw.originalPrice < 0)) throw new Error('Precio anterior inválido.'); extras.originalPrice = raw.originalPrice; }
  if (raw.sourceId !== undefined) extras.sourceId = text(raw.sourceId);
  if (raw.sourceUrl !== undefined) extras.sourceUrl = text(raw.sourceUrl, 2000);
  return { ...extras, name, price: Math.round(raw.price * 100) / 100, categoryId: text(raw.categoryId), description: text(raw.description, 4000), image, color: text(raw.color), sizes: [...new Set(raw.sizes.map(s => s.trim()))], available: raw.available === true, visible: raw.visible === true, demo: raw.demo === true, badge: text(raw.badge, 40) };
}
async function body(req) { if (req.body) return typeof req.body === 'string' ? JSON.parse(req.body) : req.body; let value = ''; for await (const chunk of req) { value += chunk; if (Buffer.byteLength(value) > 3200000) throw new Error('Archivo demasiado grande.'); } return JSON.parse(value || '{}'); }
export default async function handler(req, res) {
  const send = (status, data) => { res.statusCode = status; res.setHeader('Content-Type', 'application/json'); res.setHeader('Cache-Control', 'no-store'); res.end(JSON.stringify(data)); };
  try {
    const params = new URL(req.url, 'http://local').searchParams;
    const action = params.get('action') || 'session';
    const method = req.method;
    if (action === 'public' && method === 'GET') {
      const categoryId = params.get('categoria');
      if (categoryId !== null && !/^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$/i.test(categoryId)) return send(200, { products: [], categories: [] });
      if (!process.env.MULTIDEPORTES_SUPABASE_URL || !process.env.MULTIDEPORTES_SUPABASE_SERVICE_ROLE_KEY) return send(200, { demo: true });
      let productQuery = db().from('products').select('*').eq('visible',true).order('created_at');
      let categoryQuery = db().from('categories').select('*').order('created_at');
      if (categoryId !== null) { productQuery = productQuery.eq('categoryId', categoryId); categoryQuery = categoryQuery.eq('id', categoryId); }
      const [p,c] = await Promise.all([productQuery, categoryQuery]);
      if(p.error || c.error) throw new Error('No se pudo cargar el catálogo.');
      return send(200,{products:p.data,categories:c.data});
    }
    if (method !== 'GET') { if (!sameOrigin(req)) return send(403, { error: 'Solicitud no permitida desde otra página.' }); if (!req.headers['content-type']?.startsWith('application/json')) return send(415, { error: 'Se requiere JSON.' }); }
    if (action === 'session' && method === 'GET') return send(200, { authenticated: authenticated(req.headers.cookie), configured: Boolean(process.env.MULTIDEPORTES_ADMIN_USER && process.env.MULTIDEPORTES_ADMIN_PASSWORD && sessionConfigured()), database: Boolean(process.env.MULTIDEPORTES_SUPABASE_URL && process.env.MULTIDEPORTES_SUPABASE_SERVICE_ROLE_KEY) });
    if (action === 'login' && method === 'POST') {
      if (!process.env.MULTIDEPORTES_ADMIN_USER || !process.env.MULTIDEPORTES_ADMIN_PASSWORD) return send(503, { error: 'Configura usuario y contraseña administrativa en el servidor.' });
      const input = await body(req);
      if (!equal(input.username, process.env.MULTIDEPORTES_ADMIN_USER) || !equal(input.password, process.env.MULTIDEPORTES_ADMIN_PASSWORD)) { await new Promise(r => setTimeout(r, 700)); return send(401, { error: 'Credenciales incorrectas.' }); }
      res.setHeader('Set-Cookie', cookie(token())); return send(200, { ok: true });
    }
    if (!authenticated(req.headers.cookie)) return send(401, { error: 'Inicia sesión para continuar.' });
    if (action === 'logout' && method === 'POST') { res.setHeader('Set-Cookie', cookie('', true)); return send(200, { ok: true }); }
    if (action === 'catalog' && method === 'GET') { const [p,c] = await Promise.all([db().from('products').select('*').order('created_at', { ascending: false }),db().from('categories').select('*').order('created_at')]); if (p.error || c.error) throw new Error('No se pudo cargar el catálogo. Comprueba setup.sql.'); return send(200, { products: p.data, categories: c.data }); }
    if (['products','categories'].includes(action)) {
      const input = await body(req);
      if (method === 'POST' || method === 'PUT') { const record = validate(action, input); const query = method === 'POST' ? db().from(action).insert(record) : db().from(action).update(record).eq('id', text(input.id)); const { error } = await query; if (error) throw new Error('No se pudo guardar. Comprueba la categoría y los datos.'); return send(200, { ok: true }); }
      if (method === 'DELETE') { const {error} = await db().from(action).delete().eq('id', text(input.id)); if(error) throw new Error('No se pudo eliminar. Retira primero los productos de esta categoría.'); return send(200,{ok:true}); }
    }
    if (action === 'image' && method === 'POST') { const input = await body(req); const bytes = Buffer.from(input.data || '', 'base64'); const mime = input.type; const ext = ({'image/jpeg':'jpg','image/png':'png','image/webp':'webp'})[mime]; if (!ext || !bytes.length || bytes.length > 2000000) throw new Error('Usa JPG, PNG o WebP de hasta 2 MB.'); const path = `${crypto.randomUUID()}.${ext}`; const {error} = await db().storage.from('products').upload(path, bytes, {contentType:mime,upsert:false}); if(error) throw new Error('No se pudo subir la imagen.'); return send(200,{url:db().storage.from('products').getPublicUrl(path).data.publicUrl}); }
    if (action === 'image' && method === 'DELETE') { const input = await body(req); const base = `${process.env.MULTIDEPORTES_SUPABASE_URL}/storage/v1/object/public/products/`; if (!input.url?.startsWith(base)) throw new Error('Solo se pueden eliminar imágenes de esta tienda.'); const path = input.url.slice(base.length); if (!/^[a-f0-9-]+\.(jpg|png|webp)$/.test(path)) throw new Error('Ruta de imagen inválida.'); const refs = await db().from('products').select('id').eq('image',input.url); if(refs.error || refs.data.length) throw new Error('Quita y guarda la imagen en todos los productos antes de eliminar el archivo.'); const {error} = await db().storage.from('products').remove([path]); if(error) throw new Error('No se pudo eliminar la imagen.'); return send(200,{ok:true}); }
    return send(405,{error:'Operación no permitida.'});
  } catch(e) { return send(400,{error:e.message || 'No se pudo completar la operación.'}); }
}
