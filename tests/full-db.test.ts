import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import path from 'node:path';

test('la base completa conserva 195 productos, 9 categorías y todos publicados', async () => {
  const full = JSON.parse(await fs.readFile(path.join(process.cwd(), 'db/catalogo-completo-195.json'), 'utf8'));
  const published = JSON.parse(await fs.readFile(path.join(process.cwd(), 'public/catalog.json'), 'utf8'));

  assert.equal(full.categories.length, 9);
  assert.equal(full.products.length, 195);

  const visible = full.products.filter((p: { visible: boolean }) => p.visible);
  assert.equal(visible.length, 195);

  const categoryIds = new Set(full.categories.map((c: { id: string }) => c.id));
  for (const product of full.products) {
    assert.ok(categoryIds.has(product.categoryId), `Categoría inválida en producto ${product.sourceId}`);
    assert.ok(product.name.length > 0);
  }

  assert.equal(published.products.length, 195);

  const sql = await fs.readFile(path.join(process.cwd(), 'db/catalogo-completo-195.sql'), 'utf8');
  assert.ok(sql.includes('create table if not exists public.categories'));
  assert.ok(sql.includes('create table if not exists public.products'));
  assert.ok(sql.includes('insert into storage.buckets'));
  assert.ok(sql.includes('insert into public.categories'));
  assert.ok(sql.includes('insert into public.products'));
  assert.ok(sql.includes('on conflict (id) do update'));

  const csv = await fs.readFile(path.join(process.cwd(), 'db/inventario-195.csv'), 'utf8');
  const lines = csv.trim().split(/\r?\n/);
  assert.equal(lines.length, 196);
});
