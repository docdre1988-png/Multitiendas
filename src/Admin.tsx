import { useEffect, useState } from 'react';
import type { Catalog, Product, Category } from './types';
import { ProductImage, Dialog } from './components';
import { sameProduct } from './product-match';
import { money } from './cart';
import ImageUpload, { preparePhoto } from './ImageUpload';
import { palette, colorHex } from './colors';
import { store } from './store.config';
const blank: Product = { id: '', name: '', price: 0, categoryId: '', description: '', image: '', color: '', sizes: ['Única'], available: true, visible: true, demo: false };
async function api(action: string, method = 'GET', data?: unknown) {
  const r = await fetch(`/api/admin?action=${action}`, { method, credentials: 'same-origin', headers: data ? { 'Content-Type': 'application/json' } : {}, body: data ? JSON.stringify(data) : undefined });
  const result = await r.json(); if (!r.ok) throw new Error(result.error || 'No se pudo completar la operación.'); return result;
}
export default function Admin() {
  const [session, setSession] = useState<{ authenticated: boolean; configured: boolean; database: boolean } | null>(null);
  const [catalog, setCatalog] = useState<Catalog>({ products: [], categories: [] });
  const [error, setError] = useState(''); const [notice, setNotice] = useState(''); const [busy, setBusy] = useState(false);
  const [product, setProduct] = useState<Product | null>(null); const [category, setCategory] = useState<Category | null>(null);
  const [preview, setPreview] = useState(false);
  async function refresh() { setCatalog(await api('catalog')); }
  useEffect(() => { api('session').then(async s => { setSession(s); if (s.authenticated && s.database) await refresh(); }).catch(e => setError(e.message)); }, []);
  async function run(work: () => Promise<void>) { setError(''); setNotice(''); setBusy(true); try { await work(); } catch(e) { setError((e as Error).message); } finally { setBusy(false); } }
  async function importCatalog() {
    const response = await fetch('/catalog.json');
    if (!response.ok) throw new Error('No se pudo leer el catálogo inicial.');
    const initial: Catalog = await response.json();
    const existing: Catalog = await api('catalog');
    const categoryIds = new Map(existing.categories.map(c => [c.name, c.id]));
    for (const c of initial.categories) {
      if (!categoryIds.has(c.name)) {
        await api('categories', 'POST', c);
        const updated: Catalog = await api('catalog');
        const match = updated.categories.find(item => item.name === c.name);
        if (!match) throw new Error('No se pudo crear la categoría.');
        categoryIds.set(c.name, match.id);
      }
    }
    let added = 0;
    for (const p of initial.products) {
      if (existing.products.some(item => sameProduct(item, p))) continue;
      const category = initial.categories.find(c => c.id === p.categoryId);
      await api('products', 'POST', { ...p, categoryId: categoryIds.get(category?.name ?? '') });
      existing.products.push(p);
      added++;
    }
    await refresh();
    setNotice(added + ' productos importados. Ya puedes verlos en la tienda.');
  }
  async function upload(file: File) { const data = await preparePhoto(file); const result = await api('image','POST',{data,type:'image/jpeg'}); setProduct(p => p ? {...p,image:result.url}:null); setNotice('Foto subida. Guarda el producto para publicarla.'); }
  function deleteProduct(p: Product) { if(confirm('¿Eliminar '+p.name+'? Esta acción no se puede deshacer.')) void run(async()=>{await api('products','DELETE',{id:p.id});await refresh();setProduct(null);setNotice('Producto eliminado.');}); }
  const alerts = <>{error && <p className="admin-error" role="alert">{error}</p>}{notice && <p className="admin-notice" role="status">{notice}</p>}</>;
  return <main className="admin-shell"><header className="admin-header"><a className="brand" href="/"><img src={store.logo} width="44" alt=""/><span>{store.name}<small>ADMINISTRACIÓN</small></span></a><a className="text-link" href="/" target="_blank" rel="noreferrer">Ver tienda</a></header>
    {!session ? <>{alerts}<p>Cargando acceso…</p></> : !session.authenticated ? <section className="admin-login"><span className="eyebrow">MULTIDEPORTES INTERNACIONAL · ADMINISTRACIÓN</span><h1>Tu equipo, en orden.</h1><p>Ingresa para actualizar tu catálogo.</p>{alerts}{!session.configured && <p className="demo-inline">Antes del primer acceso, configura MULTIDEPORTES_ADMIN_USER, MULTIDEPORTES_ADMIN_PASSWORD y la conexión de Supabase en las variables del servidor. Consulta la guía de administración.</p>}<form onSubmit={e => { e.preventDefault(); const data = new FormData(e.currentTarget); void run(async () => { await api('login','POST',{username:data.get('username'),password:data.get('password')}); const s = await api('session'); setSession(s); if(s.database) await refresh(); }); }}><label>Usuario<input name="username" autoComplete="username" placeholder="usuario o correo" required/></label><label>Contraseña<input name="password" type="password" autoComplete="current-password" placeholder="••••••••" required/></label><button className="button primary full" disabled={busy || !session.configured}>{busy ? 'Ingresando…' : 'Ingresar'}</button></form></section> : <>
    <div className="admin-heading"><div><span className="eyebrow">TU COLECCIÓN</span><h1>Todo en su lugar.</h1></div><button className="button secondary" disabled={busy} onClick={() => void run(async () => { await api('logout','POST',{}); setSession(await api('session')); setCatalog({products:[],categories:[]}); })}>Cerrar sesión</button></div>{alerts}
    {!session.database ? <p className="demo-inline">El acceso está configurado. Conecta Supabase y ejecuta setup.sql para administrar los productos.</p> : <><div className="admin-heading"><h2>Productos</h2><button className="button secondary" disabled={busy} onClick={() => void run(importCatalog)}>{busy ? 'Procesando…' : 'Importar catálogo Multideportes'}</button><button className="button primary" onClick={() => {setProduct({...blank,categoryId:catalog.categories[0]?.id || ''});setError('');setNotice('');}}>Nuevo producto</button></div><div className="admin-list">{catalog.products.length === 0 && <p>Todavía no hay productos. Crea tu primer producto.</p>}{catalog.products.map(p => <article className="admin-row" key={p.id}><ProductImage src={p.image} alt={p.name}/><div><h3>{p.name}</h3><span>{p.sizes.length ? money(p.price) : 'Consultar precio'} · {p.visible ? 'Visible' : 'Oculto'} · {p.available ? 'Disponible' : 'Agotado'}</span></div><button className="button secondary" onClick={() => {setProduct({...p});setError('');setNotice('');}}>Editar</button><button className="button danger" disabled={busy} onClick={()=>deleteProduct(p)}>Eliminar<span className="sr-only"> {p.name}</span></button></article>)}</div><div className="admin-heading"><h2>Categorías</h2><button className="button secondary" onClick={() => setCategory({id:'',name:'',subtitle:''})}>Nueva categoría</button></div>{catalog.categories.map(c => <div className="admin-row" key={c.id}><div><strong>{c.name}</strong><p>{c.subtitle}</p></div><button className="button secondary" onClick={() => setCategory({...c})}>Editar</button></div>)}</>}
    </>}
    {product && <Dialog title={product.id ? 'Editar producto' : 'Nuevo producto'} onClose={() => {if(!busy){setProduct(null);setPreview(false);}}}><form className="admin-form" onSubmit={e => {e.preventDefault();void run(async () => {await api('products',product.id?'PUT':'POST',product);await refresh();setProduct(null);setPreview(false);setNotice('Producto guardado.');});}}>{alerts}<label>Nombre<input required maxLength={200} value={product.name} onChange={e=>setProduct({...product,name:e.target.value})}/></label><div className="admin-columns"><label>Precio (S/)<input type="number" min="0" max="999999" step="0.01" required value={product.price} onChange={e=>setProduct({...product,price:Number(e.target.value)})}/></label><label>Categoría<select required value={product.categoryId} onChange={e=>setProduct({...product,categoryId:e.target.value})}><option value="">Elige categoría</option>{catalog.categories.map(c=><option key={c.id} value={c.id}>{c.name}</option>)}</select></label></div><label>Descripción<textarea maxLength={4000} rows={4} value={product.description} onChange={e=>setProduct({...product,description:e.target.value})}/></label><fieldset className="color-picker"><legend>Color del producto</legend><p>Elige el tono que más se parece al producto.</p><div className="color-options">{palette.map(([name,hex])=><button type="button" key={name} className={product.color===name?'chosen':''} aria-pressed={product.color===name} aria-label={'Color '+name} onClick={()=>setProduct({...product,color:name})}><span style={{background:hex}}/>{name}</button>)}</div><div className="selected-color"><span className="swatch" style={{background:colorHex(product.color)}}/><strong>{product.color || 'Selecciona un color'}</strong></div></fieldset><label>Opciones, separadas por coma (ejemplo: Única, Pequeño, Grande) (vacío para consultar)<input value={product.sizes.join(',')} onChange={e=>setProduct({...product,sizes:e.target.value.trim() ? e.target.value.split(',') : []})}/></label><label>Etiqueta opcional<input maxLength={40} value={product.badge || ''} onChange={e=>setProduct({...product,badge:e.target.value})}/></label><div className="admin-checks">{(['visible','available','demo'] as const).map((key,i)=><label key={key}><input type="checkbox" checked={product[key]} onChange={e=>setProduct({...product,[key]:e.target.checked})}/>{['Mostrar en catálogo','Disponible para pedir','Producto de demostración'][i]}</label>)}</div><ImageUpload image={product.image} busy={busy} onFile={file=>void run(()=>upload(file))} onRemove={()=>setProduct({...product,image:''})}/><button type="button" className="button secondary" onClick={()=>setPreview(!preview)}>Vista previa</button>{preview && <article className="admin-preview"><ProductImage src={product.image} alt={product.name}/><h3>{product.name || 'Nombre del producto'}</h3><strong>{product.sizes.length ? money(product.price) : 'Consultar precio'}</strong><p>{product.description}</p><p className="selected-color"><span className="swatch" style={{background:colorHex(product.color)}}/>Color: {product.color || 'Por elegir'}</p><p>{product.sizes.join(' · ')}</p></article>}<div className="admin-heading"><button className="button primary" disabled={busy}>{busy?'Guardando…':'Guardar producto'}</button>{product.id && <button type="button" className="button danger" disabled={busy} onClick={()=>{if(confirm(`¿Eliminar ${product.name}? Esta acción no se puede deshacer.`))void run(async()=>{await api('products','DELETE',{id:product.id});await refresh();setProduct(null);setNotice('Producto eliminado.');});}}>Eliminar producto</button>}</div></form></Dialog>}
    {category && <Dialog title="Categoría" onClose={()=>{if(!busy)setCategory(null);}}><form className="admin-form" onSubmit={e=>{e.preventDefault();void run(async()=>{await api('categories',category.id?'PUT':'POST',category);await refresh();setCategory(null);setNotice('Categoría guardada.');});}}>{alerts}<label>Nombre<input required maxLength={200} value={category.name} onChange={e=>setCategory({...category,name:e.target.value})}/></label><label>Subtítulo<input maxLength={200} value={category.subtitle} onChange={e=>setCategory({...category,subtitle:e.target.value})}/></label><div className="admin-heading"><button className="button primary" disabled={busy}>Guardar</button>{category.id && <button type="button" className="button danger" disabled={busy} onClick={()=>{if(confirm(`¿Eliminar categoría ${category.name}?`))void run(async()=>{await api('categories','DELETE',{id:category.id});await refresh();setCategory(null);});}}>Eliminar</button>}</div></form></Dialog>}
  </main>;
}
