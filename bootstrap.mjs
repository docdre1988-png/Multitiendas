import fs from 'node:fs/promises';
import path from 'node:path';
const base=process.cwd(),root=path.join(base,'multideportes');
for(const dir of ['src','server','api','tests'])await fs.cp(path.join(base,dir),path.join(root,dir),{recursive:true});
for(const f of ['package.json','package-lock.json','tsconfig.json','vite.config.ts','vercel.json','.gitignore','.vercelignore','.env.example'])await fs.copyFile(path.join(base,f),path.join(root,f));
async function rename(dir){for(const ent of await fs.readdir(dir,{withFileTypes:true})){const p=path.join(dir,ent.name);if(ent.isDirectory())await rename(p);else{let s=await fs.readFile(p,'utf8');s=s.replaceAll('FIORE','MULTIDEPORTES').replaceAll('fiore','multideportes').replaceAll('Fiore’s Store','Multideportes Internacional').replaceAll('Fiore','Multideportes').replaceAll('Tus vestidos, en orden.','Tu equipo, en orden.').replaceAll('tu colección','tu catálogo');await fs.writeFile(p,s)}}}
for(const dir of ['src','server','tests'])await rename(path.join(root,dir));
await fs.writeFile(path.join(root,'.env.example'),'# Proyecto Supabase exclusivo de Multideportes. Solo servidor.\nMULTIDEPORTES_ADMIN_USER=\nMULTIDEPORTES_ADMIN_PASSWORD=\nMULTIDEPORTES_SUPABASE_URL=\nMULTIDEPORTES_SUPABASE_SERVICE_ROLE_KEY=\nMULTIDEPORTES_SESSION_SECRET=\n');
const pkg=JSON.parse(await fs.readFile(path.join(root,'package.json'),'utf8'));pkg.name='multideportes-catalogo';await fs.writeFile(path.join(root,'package.json'),JSON.stringify(pkg,null,2));
await fs.mkdir(path.join(root,'public/images'),{recursive:true});
await fs.copyFile('C:/Users/USUARIO/Downloads/WhatsApp Image 2026-12-14 at 3.35.56 PM.jpeg',path.join(root,'public/logo-multideportes.jpeg'));
await fs.copyFile(path.join(base,'public/images/placeholder.svg'),path.join(root,'public/images/placeholder.svg'));
const extraction=path.join(base,'extracciones/multideportes-2026-12-15');
const source=JSON.parse(await fs.readFile(path.join(extraction,'catalogo.json'),'utf8'));
const selected=['30','80','142','10','24','26','199','114','105','85','131','148','159','158','171','176','188','183','2','17'];
const catNames=['Natación y buceo','Fitness y entrenamiento','Fútbol y entrenamiento','Deporte infantil','Boxeo y combate','Vóley','Pelotas, raquetas y béisbol','Pilates, yoga y fajas','Accesorios de natación y buceo'];
const subtitles=['Domina el agua','Tu próxima repetición','Todo empieza en la cancha','Pequeños grandes deportistas','Entrena con determinación','Eleva tu juego','Encuentra tu deporte','Fuerza en equilibrio','Explora bajo el agua'];
const categories=[...source.categorias,{id:'9',nombre_categoria:'Accesorios de natación y buceo'}].map((c,i)=>({id:`de202026-1215-4000-8000-${String(i+1).padStart(12,'0')}`,name:catNames[i],subtitle:subtitles[i],sourceName:c.nombre_categoria}));
const products=[];
for(const id of selected){const p=source.productos.find(p=>p.id===id);const images=[];for(const r of p.recursos.filter(r=>r.tipo==='imagen'&&r.archivo_local)){const dest='images/'+path.basename(r.archivo_local);await fs.copyFile(path.join(extraction,r.archivo_local),path.join(root,'public',dest));images.push('/'+dest)}
const discount=Number(p.precio_descuento);products.push({id:`de202026-1215-4001-8000-${id.padStart(12,'0')}`,name:p.nombre.trim().toLocaleLowerCase('es').replace(/^./,c=>c.toUpperCase()),categoryId:categories.find(c=>c.sourceName===p.categoria).id,price:discount>0?discount:Number(p.precio),originalPrice:discount>0?Number(p.precio):undefined,description:p.descripcion,image:images[0],images,color:p.colores.trim(),sizes:p.tallas.trim()?p.tallas.split(',').map(s=>s.trim()).filter(Boolean):['Estándar'],stock:p.stock_publicado,available:p.stock_publicado>0,visible:true,demo:false,badge:discount>0?'Oferta':p.mas_pedido==='1'?'Destacado':'',sourceId:id,sourceUrl:p.url_origen});}
await fs.writeFile(path.join(root,'public/catalog.json'),JSON.stringify({categories,products},null,2));
await fs.writeFile(path.join(root,'seleccion-productos.json'),JSON.stringify({archivoCompleto:'../extracciones/multideportes-2026-12-15/catalogo.json',fecha:'2026-12-15',ids:selected,total:20,criterio:'Representación de las nueve categorías, productos disponibles y galerías descargadas. Precios y cantidades del origen; confirmar vigencia antes de publicar.'},null,2));
let sql=await fs.readFile(path.join(base,'setup.sql'),'utf8');sql=sql.slice(0,sql.indexOf('-- Categorías iniciales')).replaceAll('FIORE’S STORE','MULTIDEPORTES INTERNACIONAL');sql=sql.replace("badge text not null default '', created_at", "badge text not null default '', images jsonb not null default '[]', stock integer check(stock >= 0), \"originalPrice\" numeric(10,2), \"sourceId\" text, \"sourceUrl\" text, created_at");
const quote=x=>x===null||x===undefined?'null':typeof x==='boolean'||typeof x==='number'?String(x):"'"+String(typeof x==='object'?JSON.stringify(x):x).replaceAll("'","''")+"'";
sql+='\ninsert into public.categories(id,name,subtitle) values\n'+categories.map(c=>'('+[c.id,c.name,c.subtitle].map(quote).join(',')+')').join(',\n')+';\n';
const keys=['id','name','categoryId','price','description','image','images','color','sizes','stock','available','visible','demo','badge','originalPrice','sourceId','sourceUrl'];sql+='insert into public.products('+keys.map(k=>'"'+k+'"').join(',')+') values\n'+products.map(p=>'('+keys.map(k=>quote(p[k])).join(',')+')').join(',\n')+';\ncommit;\n';await fs.writeFile(path.join(root,'setup.sql'),sql);
console.log({root,products:products.length,categories:categories.length});
