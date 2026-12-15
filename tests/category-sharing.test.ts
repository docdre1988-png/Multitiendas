import { test } from 'node:test';
import assert from 'node:assert/strict';
import { categoryShareUrl, catalogCartKey, scopeCatalog, sharedCategoryFromSearch } from '../src/category-sharing.ts';
import type { Catalog, Product } from '../src/types.ts';

const product = (id: string, categoryId: string, visible = true): Product => ({
  id, categoryId, visible, name: id, price: 10, description: '', image: '', color: '', sizes: ['Única'], available: true, demo: false,
});
const catalog: Catalog = {
  categories: [{ id: 'lazos-id', name: 'Lazos', subtitle: '' }, { id: 'regalos-id', name: 'Regalos', subtitle: '' }],
  products: [product('lazo', 'lazos-id'), product('regalo', 'regalos-id'), product('oculto', 'lazos-id', false)],
};

test('el enlace de categoría elimina filtros y parámetros ajenos, y conserva el ID al recargar', () => {
  const url = categoryShareUrl('https://dory.example/?utm_source=test&categoria=old#nosotros', 'lazos-id');
  assert.equal(url, 'https://dory.example/?categoria=lazos-id');
  assert.equal(sharedCategoryFromSearch(new URL(url).search), 'lazos-id');
  assert.throws(() => categoryShareUrl('https://dory.example', ''));
});
test('la vista compartida excluye otras categorías y productos ocultos, también al usar el catálogo de respaldo', () => {
  const scoped = scopeCatalog(catalog, 'lazos-id');
  assert.deepEqual(scoped.categories.map(c => c.name), ['Lazos']);
  assert.deepEqual(scoped.products.map(p => p.id), ['lazo']);
  assert.equal(scopeCatalog(catalog, null), catalog);
  const renamed = { ...catalog, categories: catalog.categories.map(c => ({ ...c, name: 'Nuevo nombre' })) };
  assert.equal(scopeCatalog(renamed, 'lazos-id').products[0].id, 'lazo');
});
test('categorías desconocidas, eliminadas o vacías nunca abren el catálogo completo', () => {
  assert.equal(sharedCategoryFromSearch(''), null);
  assert.equal(sharedCategoryFromSearch('?categoria='), '');
  for (const id of ['', 'all', 'desconocida']) assert.deepEqual(scopeCatalog(catalog, id), { categories: [], products: [] });
});
test('cada categoría compartida usa una bolsa diferente de la general y de otras categorías', () => {
  assert.equal(catalogCartKey('dory', null), 'dory:cart:v1');
  assert.equal(new Set([null, '', 'lazos-id', 'regalos-id'].map(id => catalogCartKey('dory', id))).size, 4);
});
