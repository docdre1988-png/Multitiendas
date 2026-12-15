import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(__dirname, '..');
const extractionDir = path.resolve(root, '..', 'extracciones', 'multideportes-2026-12-15');
const outDir = path.join(root, 'db');

const initialCatalog = JSON.parse(
  await fs.readFile(path.join(root, 'public', 'catalog.json'), 'utf8')
);
const selection = JSON.parse(
  await fs.readFile(path.join(root, 'seleccion-productos.json'), 'utf8')
);
const source = JSON.parse(
  await fs.readFile(path.join(extractionDir, 'catalogo.json'), 'utf8')
);

const selectedIds = new Set(selection.ids.map(String));
const categoryBySourceName = new Map(
  initialCatalog.categories.map((c) => [c.sourceName, c])
);

function formatName(raw) {
  const trimmed = String(raw || '').trim();
  if (!trimmed) return 'Producto sin nombre';
  return trimmed.toLocaleLowerCase('es').replace(/^./, (ch) => ch.toUpperCase());
}

const products = source.productos.map((p) => {
  const id = String(p.id);
  const cat = categoryBySourceName.get(p.categoria);
  if (!cat) {
    throw new Error(`Categoría no mapeada para producto ${id}: ${p.categoria}`);
  }

  const imageResources = (p.recursos || []).filter(
    (r) => r.tipo === 'imagen' && r.archivo_local
  );
  const localImages = imageResources.map(
    (r) => '/images/' + path.basename(r.archivo_local)
  );
  const backupFiles = imageResources.map((r) => r.archivo_local);

  const regularPrice = Number(p.precio) || 0;
  const discountPrice = Number(p.precio_descuento) || 0;
  const price = discountPrice > 0 ? discountPrice : regularPrice;
  const originalPrice = discountPrice > 0 ? regularPrice : undefined;
  const stock = Number(p.stock_publicado ?? p.stock ?? 0);
  const isPublishedInitially = selectedIds.has(id);

  return {
    id: `de202026-1215-4001-8000-${id.padStart(12, '0')}`,
    name: formatName(p.nombre),
    categoryId: cat.id,
    categoryName: cat.name,
    price,
    ...(originalPrice !== undefined ? { originalPrice } : {}),
    description: String(p.descripcion || ''),
    image: localImages[0] || '/images/placeholder.svg',
    images: localImages.length ? localImages : ['/images/placeholder.svg'],
    color: String(p.colores || '').trim(),
    sizes: String(p.tallas || '').trim()
      ? String(p.tallas)
          .split(',')
          .map((s) => s.trim())
          .filter(Boolean)
      : ['Estándar'],
    stock,
    available: stock > 0,
    visible: isPublishedInitially,
    demo: false,
    badge: discountPrice > 0 ? 'Oferta' : p.mas_pedido === '1' ? 'Destacado' : '',
    sourceId: id,
    sourceUrl: p.url_origen,
    backupImages: backupFiles,
  };
});

await fs.mkdir(outDir, { recursive: true });

// 1. JSON completo (195 productos + 9 categorías)
const fullJson = {
  meta: {
    store: 'Multideportes Internacional SAC',
    extractedAt: source.fecha,
    totalCategories: initialCatalog.categories.length,
    totalProducts: products.length,
    publishedInitially: products.filter((p) => p.visible).length,
    pendingToPublish: products.filter((p) => !p.visible).length,
    note: 'Los 20 productos iniciales tienen visible=true; los 175 restantes tienen visible=false para activarlos progresivamente.',
  },
  categories: initialCatalog.categories,
  products,
};

await fs.writeFile(
  path.join(outDir, 'catalogo-completo-195.json'),
  JSON.stringify(fullJson, null, 2)
);

// 2. SQL completo idempotente para Supabase (9 categorías + 195 productos)
const quote = (x) =>
  x === null || x === undefined
    ? 'null'
    : typeof x === 'boolean' || typeof x === 'number'
      ? String(x)
      : "'" + String(typeof x === 'object' ? JSON.stringify(x) : x).replaceAll("'", "''") + "'";

const catRows = initialCatalog.categories
  .map((c) => `(${[c.id, c.name, c.subtitle].map(quote).join(',')})`)
  .join(',\n');

const cols = [
  'id',
  'name',
  'categoryId',
  'price',
  'description',
  'image',
  'images',
  'color',
  'sizes',
  'stock',
  'available',
  'visible',
  'demo',
  'badge',
  'originalPrice',
  'sourceId',
  'sourceUrl',
];

const prodRows = products
  .map((p) => `(${cols.map((k) => quote(p[k])).join(',')})`)
  .join(',\n');

const sql = `-- MULTIDEPORTES INTERNACIONAL: Base de datos completa (${initialCatalog.categories.length} categorías, ${products.length} productos)
-- Ejecutar en el proyecto Supabase de Multideportes DESPUÉS de setup.sql (o sobre las tablas ya creadas).
-- Los 20 productos iniciales quedan visibles (visible = true) y los 175 restantes quedan ocultos (visible = false)
-- para que el cliente los revise, actualice precios/stock y los publique progresivamente desde /admin.
begin;

insert into public.categories (id, name, subtitle) values
${catRows}
on conflict (id) do update set
  name = excluded.name,
  subtitle = excluded.subtitle;

insert into public.products (${cols.map((k) => `"${k}"`).join(', ')}) values
${prodRows}
on conflict (id) do update set
  name = excluded.name,
  "categoryId" = excluded."categoryId",
  price = excluded.price,
  description = excluded.description,
  image = excluded.image,
  images = excluded.images,
  color = excluded.color,
  sizes = excluded.sizes,
  stock = excluded.stock,
  available = excluded.available,
  badge = excluded.badge,
  "originalPrice" = excluded."originalPrice",
  "sourceId" = excluded."sourceId",
  "sourceUrl" = excluded."sourceUrl";

commit;
`;

await fs.writeFile(path.join(outDir, 'catalogo-completo-195.sql'), sql);

// 3. CSV para Excel / Google Sheets (UTF-8 con BOM)
const csvEscape = (v) => {
  const s = String(v ?? '').replace(/\r?\n/g, ' ');
  return /[",;\n]/.test(s) ? `"${s.replaceAll('"', '""')}"` : s;
};

const csvHeader = [
  'sourceId',
  'nombre',
  'categoria',
  'precio',
  'precio_original',
  'stock',
  'disponible',
  'publicado_inicial',
  'tallas',
  'colores',
  'url_origen',
  'imagenes_respaldo',
];

const csvLines = [
  csvHeader.join(','),
  ...products.map((p) =>
    [
      p.sourceId,
      p.name,
      p.categoryName,
      p.price,
      p.originalPrice ?? '',
      p.stock,
      p.available ? 'SI' : 'NO',
      p.visible ? 'SI' : 'NO',
      p.sizes.join(' | '),
      p.color,
      p.sourceUrl,
      p.backupImages.join(' | '),
    ]
      .map(csvEscape)
      .join(',')
  ),
];

await fs.writeFile(
  path.join(outDir, 'inventario-195.csv'),
  '\uFEFF' + csvLines.join('\r\n')
);

// 4. README de la carpeta db/
const dbReadme = `# Base de datos completa — Multideportes Internacional (${products.length} productos)

Esta carpeta contiene el inventario completo descargado de \`multideportes-internacional-sac.tiendaes.com\` ya adaptado al esquema de la nueva tienda, con las **${initialCatalog.categories.length} categorías** creadas y los **${products.length} productos** listos para actualizar y publicar progresivamente.

## Archivos incluidos

- \`catalogo-completo-195.sql\`: Script SQL idempotente para Supabase. Carga o actualiza las ${initialCatalog.categories.length} categorías y los ${products.length} productos. Los **20 productos iniciales** quedan publicados (\`visible = true\`) y los **175 restantes** quedan guardados como ocultos (\`visible = false\`) para ir activándolos cuando el cliente confirme precios, stock e imágenes.
- \`catalogo-completo-195.json\`: Respaldo estructurado completo con los ${products.length} productos en formato compatible con el catálogo.
- \`inventario-195.csv\`: Planilla compatible con Excel / Google Sheets para que el cliente revise y actualice precios, stock y qué productos publicar.

## Cómo publicar los productos restantes

1. **Desde el panel \`/admin\`**: Ingresa al administrador, busca el producto oculto, actualiza su precio/stock/foto si hace falta y marca **Mostrar en catálogo**.
2. **Imágenes**: Las fotos de los 20 productos iniciales ya están en \`public/images/\`. Las fotos de los 175 productos restantes se encuentran respaldadas en \`../../extracciones/multideportes-2026-12-15/recursos/productos/\` (y pueden subirse directamente desde \`/admin\` o copiarse a \`public/images/\`).
3. **Regenerar archivos**: Si se actualiza la extracción, ejecuta \`node scripts/generar-db-completa.mjs\`.
`;

await fs.writeFile(path.join(outDir, 'README.md'), dbReadme);

console.log({
  categories: initialCatalog.categories.length,
  totalProducts: products.length,
  visibleInitially: products.filter((p) => p.visible).length,
  hiddenForLater: products.filter((p) => !p.visible).length,
});
