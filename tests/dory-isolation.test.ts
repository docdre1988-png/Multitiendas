import { test } from 'node:test';
import assert from 'node:assert/strict';
// @ts-ignore servidor JavaScript
import handler from '../server/handler.mjs';
// @ts-ignore servidor JavaScript
import { authenticated, cookie, token } from '../server/auth.mjs';

test('Multideportes ignora credenciales de la tienda original', async () => {
  delete process.env.MULTIDEPORTES_SUPABASE_URL;
  delete process.env.MULTIDEPORTES_SUPABASE_SERVICE_ROLE_KEY;
  delete process.env.MULTIDEPORTES_ADMIN_USER;
  delete process.env.MULTIDEPORTES_ADMIN_PASSWORD;
  process.env.DORY_SUPABASE_URL = 'https://previous-store.invalid';
  process.env.DORY_SUPABASE_SERVICE_ROLE_KEY = 'previous-store-key';
  process.env.DORY_ADMIN_USER = 'previous-store-user';
  process.env.DORY_ADMIN_PASSWORD = 'previous-store-password';
  process.env.FIORE_SUPABASE_URL = 'https://fiore.invalid';
  process.env.FIORE_SUPABASE_SERVICE_ROLE_KEY = 'fiore-only-test-key';
  process.env.FIORE_ADMIN_USER = 'fiore-only-user';
  process.env.FIORE_ADMIN_PASSWORD = 'fiore-only-password';
  process.env.SUPABASE_URL = 'https://original.invalid';
  process.env.SUPABASE_SERVICE_ROLE_KEY = 'original-key';
  process.env.ADMIN_USER = 'original-user';
  process.env.ADMIN_PASSWORD = 'original-password';
  let result: any;
  const res = { statusCode: 0, setHeader() {}, end(body: string) { result = JSON.parse(body); } };
  await handler({ url: '/api/admin?action=public', method: 'GET', headers: {} }, res);
  assert.deepEqual(result, { demo: true });
  await handler({ url: '/api/admin?action=session', method: 'GET', headers: {} }, res);
  assert.deepEqual(result, { authenticated: false, configured: false, database: false });
});
test('la cookie de otra tienda no autentica en Multideportes', () => {
  process.env.MULTIDEPORTES_SESSION_SECRET = 'test-only-dory-secret-with-more-than-32-characters';
  const value = token();
  assert.equal(authenticated('nido_session=' + value), false);
  assert.equal(authenticated('dory_session=' + value), false);
  assert.equal(authenticated('fiore_session=' + value), false);
  assert.equal(authenticated(cookie(value)), true);
});
