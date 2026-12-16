import {test} from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {normalizeCart} from '../src/cart.ts';
test('195 productos, todas las categorías representadas y recursos locales existentes',()=>{
 const data=JSON.parse(fs.readFileSync('public/catalog.json','utf8'));
 assert.equal(data.products.length,195);assert.equal(data.categories.length,9);
 assert.equal(new Set(data.products.map((p:any)=>p.id)).size,195);
 for(const c of data.categories)assert.ok(data.products.some((p:any)=>p.categoryId===c.id));
 for(const p of data.products){assert.ok(p.price>=0);for(const image of p.images)assert.ok(fs.existsSync('public'+image));}
});
test('el stock total limita las opciones del mismo producto',()=>{
 const p=JSON.parse(fs.readFileSync('public/catalog.json','utf8')).products[0];p.stock=3;p.sizes=['A','B'];
 const cart=normalizeCart([{productId:p.id,size:'A',quantity:2},{productId:p.id,size:'B',quantity:2}],[p]);
 assert.equal(cart.reduce((s,i)=>s+i.quantity,0),3);
});
