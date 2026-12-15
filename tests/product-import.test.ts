import { test } from 'node:test';
import assert from 'node:assert/strict';
import { sameProduct } from '../src/product-match.ts';

test('no confunde imágenes vacías, variantes de color ni SKU distintos', () => {
  const p = { name: 'Taza floral', color: 'Blanco', description: '', image: '' };
  assert.equal(sameProduct(p, { ...p, name: 'Caja de regalo' }), false);
  assert.equal(sameProduct(p, { ...p, color: 'Gris' }), false);
  assert.equal(sameProduct(p, { ...p, name: ' TAZA FLORAL ' }), true);
  assert.equal(sameProduct({ ...p, description: 'SKU: DORY-001.' }, { ...p, description: 'SKU: DORY-002.' }), false);
});
