import { test } from 'node:test';
import assert from 'node:assert/strict';
// @ts-ignore servidor compartido con Vercel
import handler from '../server/handler.mjs';

const first = '00000000-0000-4000-8000-000000000001';
const second = '00000000-0000-4000-8000-000000000002';
const categories = [{ id: first, name: 'Lazos' }, { id: second, name: 'Regalos' }];
const products = [{ id: 'a', categoryId: first, visible: true }, { id: 'b', categoryId: second, visible: true }, { id: 'hidden', categoryId: first, visible: false }];

test('la API pública filtra en la base y no devuelve otras categorías', async () => {
  process.env.MULTIDEPORTES_SUPABASE_URL = 'https://catalog-test.invalid';
  process.env.MULTIDEPORTES_SUPABASE_SERVICE_ROLE_KEY = 'test-key';
  const realFetch = globalThis.fetch;
  const queries: URL[] = [];
  globalThis.fetch = async (input) => {
    const url = new URL(String(input)); queries.push(url);
    let rows = url.pathname.endsWith('/products') ? products : categories;
    for (const [key, filter] of url.searchParams) {
      if (filter.startsWith('eq.')) rows = rows.filter(row => String((row as Record<string, unknown>)[key]) === filter.slice(3));
    }
    return new Response(JSON.stringify(rows), { status: 200, headers: { 'Content-Type': 'application/json' } });
  };
  async function request(suffix: string) {
    let result: any;
    const res = { statusCode: 0, setHeader() {}, end(value: string) { result = JSON.parse(value); } };
    await handler({ url: '/api/admin?action=public' + suffix, method: 'GET', headers: {} }, res);
    assert.equal(res.statusCode, 200); return result;
  }
  try {
    const scoped = await request('&categoria=' + first);
    assert.deepEqual(scoped.products.map((p: any) => p.id), ['a']);
    assert.deepEqual(scoped.categories.map((c: any) => c.id), [first]);
    assert.ok(queries.some(url => url.searchParams.get('categoryId') === 'eq.' + first));
    assert.ok(queries.some(url => url.searchParams.get('id') === 'eq.' + first));
    assert.equal((await request('')).products.length, 2);
    const empty = { products: [], categories: [] };
    assert.deepEqual(await request('&categoria=00000000-0000-4000-8000-000000000099'), empty);
    const count = queries.length;
    for (const suffix of ['&categoria=', '&categoria=all', '&categoria=%27or%201=1']) assert.deepEqual(await request(suffix), empty);
    assert.equal(queries.length, count);
  } finally { globalThis.fetch = realFetch; }
});
