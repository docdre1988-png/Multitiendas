-- MULTIDEPORTES INTERNACIONAL: Base de datos completa y autocontenida (9 categorías, 195 productos)
-- Puede ejecutarse directamente en un proyecto Supabase vacío o ya existente (100% idempotente).
-- Los 20 productos iniciales quedan publicados (visible = true) y los 175 restantes quedan guardados
-- como ocultos (visible = false) con su stock, precios y descripciones completas para publicarlos luego.
begin;

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null check(length(name) between 1 and 200),
  subtitle text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  "categoryId" uuid not null references public.categories(id) on delete restrict,
  price numeric(10,2) not null check(price >= 0),
  description text not null default '',
  image text not null default '',
  color text not null default '',
  sizes jsonb not null default '["Única"]',
  available boolean not null default true,
  visible boolean not null default true,
  demo boolean not null default false,
  badge text not null default '',
  images jsonb not null default '[]',
  stock integer check(stock >= 0),
  "originalPrice" numeric(10,2),
  "sourceId" text,
  "sourceUrl" text,
  created_at timestamptz not null default now()
);

alter table public.products enable row level security;
alter table public.categories enable row level security;
revoke all on public.products, public.categories from anon, authenticated;
grant select on public.products, public.categories to anon, authenticated;
grant all on public.products, public.categories to service_role;

drop policy if exists "public categories" on public.categories;
create policy "public categories" on public.categories for select to anon, authenticated using (true);

drop policy if exists "visible products" on public.products;
create policy "visible products" on public.products for select to anon, authenticated using (visible = true);

insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values('products', 'products', true, 2000000, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

insert into public.categories (id, name, subtitle) values
('de202026-1215-4000-8000-000000000001','Natación y buceo','Domina el agua'),
('de202026-1215-4000-8000-000000000002','Fitness y entrenamiento','Tu próxima repetición'),
('de202026-1215-4000-8000-000000000003','Fútbol y entrenamiento','Todo empieza en la cancha'),
('de202026-1215-4000-8000-000000000004','Deporte infantil','Pequeños grandes deportistas'),
('de202026-1215-4000-8000-000000000005','Boxeo y combate','Entrena con determinación'),
('de202026-1215-4000-8000-000000000006','Vóley','Eleva tu juego'),
('de202026-1215-4000-8000-000000000007','Pelotas, raquetas y béisbol','Encuentra tu deporte'),
('de202026-1215-4000-8000-000000000008','Pilates, yoga y fajas','Fuerza en equilibrio'),
('de202026-1215-4000-8000-000000000009','Accesorios de natación y buceo','Explora bajo el agua')
on conflict (id) do update set
  name = excluded.name,
  subtitle = excluded.subtitle;

insert into public.products ("id", "name", "categoryId", "price", "description", "image", "images", "color", "sizes", "stock", "available", "visible", "demo", "badge", "originalPrice", "sourceId", "sourceUrl") values
('de202026-1215-4001-8000-000000000001','Churros flotadores más conector de natación','de202026-1215-4000-8000-000000000001',20,'Se utilizan para la flotación y apoyo mientras se nada o se relaja en el agua.
Podrás conectar los churros de piscina a tu antojo para crear multitud de figuras y abrir la posibilidad de los juegos a realizar.
viene el churro mas el seguro o adaptador que une las puntas','/images/693b0c405aba4_FQXyNbXQRuFUsH8NV8ck-83d880fc.webp','["/images/693b0c405aba4_FQXyNbXQRuFUsH8NV8ck-83d880fc.webp"]','','["Estándar"]',100,true,false,false,'',null,'1','https://multideportes-internacional-sac.tiendaes.com/?id=1'),
('de202026-1215-4001-8000-000000000002','Manoplas palas ergonómicas de natación','de202026-1215-4000-8000-000000000001',25,'Las palas manoplas de natación ergonómicas son accesorios diseñados para mejorar la técnica y fuerza durante el nado. Su forma se adapta a la mano, permitiendo un agarre más natural y cómodo. Estas palas aumentan la resistencia del agua, lo que ayuda a fortalecer los músculos del tren superior. Además, son ideales para entrenar la posición de la mano y la coordinación en el estilo de nado. Su diseño ergonómico reduce el riesgo de lesiones y mejora el rendimiento en la natación.','/images/693b4e3ad38a5_9d976d61-c5ea-4f80-b680-6736166731cf-98937009.webp','["/images/693b4e3ad38a5_9d976d61-c5ea-4f80-b680-6736166731cf-98937009.webp","/images/693b0c57540cd_GuSQBUXcuiabU4T7x6za-4c6106f4.jpg","/images/693b0c5754309_KXspOv05g927LgsFVmdm-8ea58334.jpg","/images/693b4e3ad3bd1_44761dab-1896-4788-8a27-84211b236200-c5a03f46.jpg"]','azul, rosado, amarillo','["niños","adultos"]',100,true,true,false,'',null,'2','https://multideportes-internacional-sac.tiendaes.com/?id=2'),
('de202026-1215-4001-8000-000000000003','Set de buceo intex','de202026-1215-4000-8000-000000000001',65,'Set de máscara y tubo de buceo Aquaflow sport Intex, practica tu deporte acuático favorito con los mejores accesorios
Incluye máscara de buceo que cubre desde los ojos hasta la nariz con goma ajustable en la parte trasera, lente de policarbonato resistente
El tubo tiene boquilla extra suave y sistema en el extremo que evita filtraciones de agua, clip de sujeción para unirlo a las gafas
Ambos accesorios están fabricados con materiales hipoalergénicos que no contienen látex
Este modelo está recomendado para mayores de 14 años, su uso está recomendado tanto para la playa como para la piscina','/images/693b4e8601f1c_693b0c7a3c8e5_3ws61ROQ5I9116HwVgYh-15c967d6.jpg','["/images/693b4e8601f1c_693b0c7a3c8e5_3ws61ROQ5I9116HwVgYh-15c967d6.jpg","/images/693b0c7a3c62a_S7Hy9hlz28a9XUf6aNn5-efcffa37.png","/images/693b4e860233d_WhatsApp-Image-2025-12-05-at-10-14-08-PM-1--cdb6d34d.jpeg","/images/693b4e86024dd_693b0c7a3c1c5_TW4E8lPf6gsV1aG9B9UX-813ae1ed.png","/images/693b4e86027b9_WhatsApp-Image-2025-12-05-at-10-14-29-PM-1--69608d4e.jpeg"]','','["Standar"]',100,true,false,false,'',null,'3','https://multideportes-internacional-sac.tiendaes.com/?id=3'),
('de202026-1215-4001-8000-000000000005','Pak de natación','de202026-1215-4000-8000-000000000001',80,'Shor de licra talla s,m,L,xL
Lentes de silicona antiniebla para adulto 
Gorra de natación de silicona ','/images/693b0ccdaf0c1_ccb51de5-65c6-4ba7-af64-0650d8787148-d4f2ba49.webp','["/images/693b0ccdaf0c1_ccb51de5-65c6-4ba7-af64-0650d8787148-d4f2ba49.webp","/images/693b0ccdaf2f0_7b4fdcdf-cad1-4ba8-859f-ccd22c2b7944-84f876a5.webp","/images/693b0ccdaf469_d6e4e5ed-36e8-41cd-9075-8453394dbc75-fce80c9c.webp"]','Negro','["s","m","L","xL"]',99,true,false,false,'',null,'5','https://multideportes-internacional-sac.tiendaes.com/?id=5'),
('de202026-1215-4001-8000-000000000006','Lentes más gorro niños','de202026-1215-4000-8000-000000000001',30,'Lentes de natación con correa ajustable antiempaño y protector uv. Gorro de silicona talla standar .tapon de oido de obsequio','/images/693b0d2bec5b0_upCkzHRIn6szGfrtHrQq-1f2be03e.jpg','["/images/693b0d2bec5b0_upCkzHRIn6szGfrtHrQq-1f2be03e.jpg","/images/693b0d2bec81d_b388d1dc-269e-4483-8496-94fe43ba6ede-6b1cb5a5.webp","/images/693b0d2becf9e_0ec8fedb-1340-433c-bf2d-3b1c4929562c-61c2390e.webp","/images/693b0d2bed175_2323df5a-c9d1-42cd-b3fd-4f4610d5d59d-b856bd40.webp","/images/693b0d2bed341_c8e0b212-ff7d-46ee-a3b7-f6fc0aae9a5f-e2f25bf2.webp","/images/693b0d2bed896_893a0337-0f41-4025-af3d-1f29b5255f55-238060a5.webp","/images/693b0d2bedaaf_46873e63-15f5-41f5-8a4b-f115a6f0f938-f9b9b7be.webp","/images/693b4fc67db4f_WhatsApp-Image-2025-09-26-at-7-15-03-PM-1--108e07d5.jpeg"]','Rosado ,azul, negro ,celeste','["Estándar"]',98,true,false,false,'',null,'6','https://multideportes-internacional-sac.tiendaes.com/?id=6'),
('de202026-1215-4001-8000-000000000007','Gorro con orejera','de202026-1215-4000-8000-000000000001',20,'Gorra para natación  con orejeras de silicona ,especialmente  para cabellos largos ,se adapta a cualquier edad niño, joven o adulto','/images/693b1668ae3e4_ff07a74c-3e4a-4eb5-b6f9-1957ac55b277-221119ad.webp','["/images/693b1668ae3e4_ff07a74c-3e4a-4eb5-b6f9-1957ac55b277-221119ad.webp","/images/693b1668ae66a_56eccbd4-c31d-4340-99c2-078d30b0df1b-b1ab3c2f.webp"]','','["Estándar"]',100,true,false,false,'',null,'7','https://multideportes-internacional-sac.tiendaes.com/?id=7'),
('de202026-1215-4001-8000-000000000008','Lentes más gorro adultos+tapon de oido de obsequio','de202026-1215-4000-8000-000000000001',35,'-Lentes de silicona antiniebla con correa gruesa ajustable. 
-Gorro de silicona se amoldan a cualquier tamaño ','/images/693b512fc4a9e_693b16a5cd570_68247a72-2efb-4f70-ad75-c00959b8c249-e99c7164.webp','["/images/693b512fc4a9e_693b16a5cd570_68247a72-2efb-4f70-ad75-c00959b8c249-e99c7164.webp","/images/693b512fc4cc2_WhatsApp-Image-2025-05-29-at-8-01-46-PM-3--3246aea8.jpeg","/images/693b512fc4e38_WhatsApp-Image-2025-09-26-at-7-15-05-PM-2--3b83c14f.jpeg","/images/693b512fc4ff0_WhatsApp-Image-2025-05-29-at-8-01-46-PM-4--acb56ebb.jpeg","/images/693b512fc57a1_WhatsApp-Image-2025-05-29-at-8-01-46-PM-96c076c3.jpeg","/images/693b512fc5a40_WhatsApp-Image-2025-05-29-at-8-02-52-PM-fdf10249.jpeg"]','','["standar"]',100,true,false,false,'',null,'8','https://multideportes-internacional-sac.tiendaes.com/?id=8'),
('de202026-1215-4001-8000-000000000009','Lentes visor más gorro','de202026-1215-4000-8000-000000000001',50,'Lente espejado con protección UV y antifog (antiempañantes).

• Ofrece un mayor campo de visión a través de su lente único curvado.

• Lentes con Tecnología de Ajuste Avanzado (AFT), el faldón de silicona ofrece el mejor ajuste y comodidad para una amplia gama de rostros.

• El nuevo sistema de hebillas integra una nueva tecnología de pivote que proporciona dos importantes ventajas: estabilidad estructural y ajuste.
.Más gorro de silicona.','/images/693b16d5dc9c7_8c349d7a-680e-4881-a762-6588763c506c-37402eab.webp','["/images/693b16d5dc9c7_8c349d7a-680e-4881-a762-6588763c506c-37402eab.webp","/images/693b16d5dd40f_bc8ac858-def0-4e6a-babf-2155ffe541cf-df20d61d.webp","/images/693b16d5dd5fe_35f0101a-146e-4002-ba0f-3a377dbb91e3-57d967c5.webp","/images/693b523d20213_WhatsApp-Image-2025-12-11-at-6-22-13-PM-cfe6b99b.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'9','https://multideportes-internacional-sac.tiendaes.com/?id=9'),
('de202026-1215-4001-8000-000000000010','Máscara de buceo vidrio -más snorkel','de202026-1215-4000-8000-000000000001',80,'Snorkel de silicona con borde pvc resistente 
Visor de vidrio Templado con correa ajustable para cualquier talla.','/images/6a07cb32eb11f_WhatsApp-Image-2026-05-15-at-8-37-34-PM_opt-0e556019.webp','["/images/6a07cb32eb11f_WhatsApp-Image-2026-05-15-at-8-37-34-PM_opt-0e556019.webp","/images/6a07cb32eb342_ed8f84fd-3457-4da1-a887-eeb6aa181e47-93f77c52.jpg","/images/693b1708f3c7c_934fb411-653e-4934-8b35-10fd3d3055b8-79ad78d1.webp"]','','["marillo","naranja"]',100,true,true,false,'',null,'10','https://multideportes-internacional-sac.tiendaes.com/?id=10'),
('de202026-1215-4001-8000-000000000011','Lentes de natación espejado más gorro','de202026-1215-4000-8000-000000000001',50,'✅Lente espejado con tecnología antiempaño (antifog) y protección UV.

*✔️ El color ahumado reduce la transmisión de la luz al ojo minimizando el brillo sin distorsionar mucho el color.
*✔️ Ideal en piscinas abiertas
*✔️ Mayor ajuste y comodidad
* ✔️Uso Profesional
* ✔️Incluye protector de oídos
* ✔️Recomendado por Academias Peruanas
✅Gorro de silicona talla standar ','/images/693b17c1d94fc_33aefa2d-b802-4506-b67c-b1cb35b6844c-23aad17e.webp','["/images/693b17c1d94fc_33aefa2d-b802-4506-b67c-b1cb35b6844c-23aad17e.webp","/images/693b17c1d97a3_96ae1eb4-2ee7-4fd6-8c7b-7bdc26f79265-3631283d.webp","/images/693b54730be89_WhatsApp-Image-2025-12-05-at-10-40-18-PM-0055a48f.jpeg","/images/693b54730c183_WhatsApp-Image-2025-12-05-at-10-39-59-PM-74afcd09.jpeg","/images/693b54730c563_WhatsApp-Image-2025-12-05-at-10-41-07-PM-17003a25.jpeg","/images/693b55296fdee_img20231009211510131mfnr2-36216654.webp"]','Negro, azul, plomo, rosado','["Estándar"]',98,true,false,false,'',null,'11','https://multideportes-internacional-sac.tiendaes.com/?id=11'),
('de202026-1215-4001-8000-000000000012','Manopla antideslizante natación','de202026-1215-4000-8000-000000000001',35,'Descubre una experiencia de natación superior con la manopla de  natación . Diseñada para mejorar tu técnica y aumentar la resistencia, esta manopla es perfecta tanto para nadadores principiantes como avanzados. Utilízala en la piscina para fortalecer tus brazos y optimizar cada brazada. Su diseño ergonómico y cómodo asegura un ajuste seguro, permitiéndote enfocarte en tu entrenamiento sin distracciones.

','/images/693b185470c92_dc99f76b-a6c1-43c1-b1fe-f39a33cdb7b2-08c519a5.webp','["/images/693b185470c92_dc99f76b-a6c1-43c1-b1fe-f39a33cdb7b2-08c519a5.webp","/images/693b185470fbd_470503ce-145e-474b-80ed-5e8bcffe95f6-43c60f0e.webp"]','','["Niños","adultos"]',100,true,false,false,'',null,'12','https://multideportes-internacional-sac.tiendaes.com/?id=12'),
('de202026-1215-4001-8000-000000000013','Tabla de natación','de202026-1215-4000-8000-000000000001',25,'*Material: Goma (Microporoso), calidad premium 
*Seguro y duradero
*Producto de Exportación: Troquelado sin rebabas
*Ligero, flotable e impermeable 
*Diseñado para ayudar a su niño(a) a aprender a nadar
*Genero: Unisex
*Construido con orificios para facilitar su agarre
*No se rompe y no causa heridas durante las prácticas','/images/693b187d93869_f9214873-dc2a-42d5-bdeb-68e1da7140b5-cbf79bfa.webp','["/images/693b187d93869_f9214873-dc2a-42d5-bdeb-68e1da7140b5-cbf79bfa.webp","/images/693b187d93b35_f2ccf0dc-1160-413e-9536-0f170468e800-69ff4fa7.webp","/images/693b187d93cea_6cb1a310-802c-4f02-ad3e-00a64797bf48-ccbc9b2a.webp","/images/6a07dfc7135bc_WhatsApp-Image-2026-02-18-at-2-28-28-PM-2--b1bc324c.jpeg"]','','["Estándar"]',100,true,false,false,'Destacado',null,'13','https://multideportes-internacional-sac.tiendaes.com/?id=13'),
('de202026-1215-4001-8000-000000000014','Pull boy natación','de202026-1215-4000-8000-000000000001',25,'Esta diseñado para aislar piernas, de forma que se centre en el trabajo de entrenamiento en la zona superior del cuerpo del nadador. Aumenta el trabajo muscular y la sensación de deslizamiento.','/images/693b569143a6c_693b18b1b2ebe_0cf4570f-24d9-4fe9-a91c-c594b8a79d21-bfc93c53.webp','["/images/693b569143a6c_693b18b1b2ebe_0cf4570f-24d9-4fe9-a91c-c594b8a79d21-bfc93c53.webp","/images/693b569143cb3_WhatsApp-Image-2025-12-11-at-6-40-18-PM-7c806bbb.jpeg","/images/693b569143eec_693b18b1b2c79_ba0ffa6b-d3b0-47e6-b2fa-c6ca46c3edcf-02d7ed2a.webp","/images/693b18b1b3b74_7cb6d0e5-24e4-4fea-a6d5-2bd2e680048f-6a760a30.webp"]','','["Estándar"]',98,true,false,false,'',null,'14','https://multideportes-internacional-sac.tiendaes.com/?id=14'),
('de202026-1215-4001-8000-000000000015','Aletas cortas','de202026-1215-4000-8000-000000000001',70,'Diseño ergonómico para comodidad y mejor agarre a los pies
Incrementa la velocidad de nado o buceo
Reduce la fatiga de las piernas y aumenta el desarrollo muscular
Incluye bolsa para facilitar el traslado','/images/693b56f6bdbc0_693b18f53abb3_a513fd2b-92a5-4995-95bd-40c17dacdaaa-41520587.webp','["/images/693b56f6bdbc0_693b18f53abb3_a513fd2b-92a5-4995-95bd-40c17dacdaaa-41520587.webp","/images/693b56f6bdf17_WhatsApp-Image-2024-02-22-at-12-34-27-PM-28b45c54.jpeg","/images/693b18f53ad55_a3f9c6ff-ab3c-4e0f-8ad5-1d0cc29d7a91-c4e8e849.webp","/images/693b18f53b2f6_62e7d91a-d7bc-45f8-a7b4-656c1ca6bfdc-6e7285f1.webp","/images/693b18f53b45e_691dcdd0-a124-42aa-ac9d-9c68935606ba-38ca8525.webp"]','','["28_43"]',100,true,false,false,'',null,'15','https://multideportes-internacional-sac.tiendaes.com/?id=15'),
('de202026-1215-4001-8000-000000000016','Aletas largas','de202026-1215-4000-8000-000000000001',90,'Diseñadas para un mejor agarre en la piscina o en buceo.
Material: Silicona.
Diseño ergonómico para comodidad y ajuste óptimo en los pies.
Aumentan la velocidad al nadar o bucear.
Reducen la fatiga de las piernas.
Favorecen el desarrollo muscular en las extremidades inferiores
','/images/693b57a75de23_WhatsApp-Image-2025-12-11-at-6-45-24-PM-a44f0330.jpeg','["/images/693b57a75de23_WhatsApp-Image-2025-12-11-at-6-45-24-PM-a44f0330.jpeg","/images/693b1994a3b0d_1d616dfa-bacf-4b20-887b-e246d3ed8af2-89c55a5a.webp","/images/693b1994a3c9f_037bf890-8c7e-4df8-8971-32ece42150e6-d0566773.webp","/images/693b57a75e184_fc02ac0c-9c86-49ee-9a5a-f76ab68cc491-67026a21.jpg"]','','["36_45"]',100,true,false,false,'',null,'16','https://multideportes-internacional-sac.tiendaes.com/?id=16'),
('de202026-1215-4001-8000-000000000017','Set de buceo para niños','de202026-1215-4000-8000-000000000009',45,'☺️¡Aventuras acuáticas garantizadas! Compra nuestra máscara de buceo y snorkel para niños, diseñados para ofrecer comodidad, seguridad y diversión en cada inmersión. ¡Haz que tus pequeños descubran el mundo marino con facilidad y confianza👋

','/images/693b19c2a877a_9ac0be20-5905-42fd-91cc-bfadc42a3510-8e451c58.webp','["/images/693b19c2a877a_9ac0be20-5905-42fd-91cc-bfadc42a3510-8e451c58.webp","/images/693b19c2a89f7_62897586-ff13-4e64-b95d-70575b2b3be0-ef825ad3.webp","/images/693b19c2a8b9e_a7767ed2-6295-4f7e-9fe1-cdeeb6477f9a-ff13d3b3.webp","/images/693b19c2a8da1_5e4ce658-c1e5-45b9-b022-3fb1513883d2-65680b76.webp","/images/693b57e853a90_WhatsApp-Image-2025-12-11-at-6-09-21-PM-5080a33f.jpeg","/images/693b57e853d2c_WhatsApp-Image-2025-12-11-at-6-08-50-PM-dc567f1f.jpeg"]','','["Niños"]',98,true,true,false,'',null,'17','https://multideportes-internacional-sac.tiendaes.com/?id=17'),
('de202026-1215-4001-8000-000000000018','3 bandas abiertas elásticas de resistencia','de202026-1215-4000-8000-000000000002',30,'Material Látex, con textura antideslizante.
Máxima durabilidad
3 bandas abiertas
-suave,mediana y fuerte 
Ideales para rutinas de Yoga, pilates, Aerobics, Crossfit, Terapias.

','/images/693b1a0541121_0d269a41-6b5c-4ff6-b5aa-b357570f2563-9c9a5934.webp','["/images/693b1a0541121_0d269a41-6b5c-4ff6-b5aa-b357570f2563-9c9a5934.webp","/images/693b1a05413cd_41d8f457-1e09-4967-b9e3-46f475709884-72be921c.webp","/images/693b1a0541570_4737fa4c-6c63-45f7-8256-eb56f26aca82-360679f2.webp","/images/693b587bdddc4_WhatsApp-Image-2025-12-05-at-9-23-54-PM-b6624f2e.jpeg","/images/693b587bde0ff_WhatsApp-Image-2025-12-05-at-9-25-47-PM-659f8415.jpeg","/images/693b587bde2ed_WhatsApp-Image-2025-12-05-at-9-26-15-PM-1fe0c32a.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'18','https://multideportes-internacional-sac.tiendaes.com/?id=18'),
('de202026-1215-4001-8000-000000000019','Tobilleras con peso','de202026-1215-4000-8000-000000000002',20,'Tobilleras con peso 1kilo(uno para cada pierna )
Estas pesas están diseñadas para intensificar el entrenamiento a la hora de correr o realizar diversos tipos de ejercicios. Las pesas para los tobillos, no se utilizan simplemente para caminar (o correr). También se utilizan en una variedad de ejercicios de fuerza que impliquen levantar las piernas o incluso el cuerpo completo en ejercicios de elevación, como flexiones y dominadas.
1 kilo -20 soles
2k-30 soles
3k-40 soles ','/images/693b1a2c351f7_faa832ef-b6c3-4f41-ace1-2a68e0b84e0f-bd37fd96.webp','["/images/693b1a2c351f7_faa832ef-b6c3-4f41-ace1-2a68e0b84e0f-bd37fd96.webp","/images/693b1a2c3548a_1da67b58-d0ef-49a5-8d4a-90b0179d5044-fdc565d3.webp","/images/693b58c6d12e2_WhatsApp-Image-2025-09-26-at-7-30-48-PM-1--04abd0b1.jpeg","/images/693b58c6d14d0_WhatsApp-Image-2025-09-26-at-7-30-48-PM-30c0a4ae.jpeg"]','Negro','["Estándar"]',99,true,false,false,'',null,'19','https://multideportes-internacional-sac.tiendaes.com/?id=19'),
('de202026-1215-4001-8000-000000000020','Colchoneta para ejercicios,campamento , rehabilitación','de202026-1215-4000-8000-000000000002',40,'Colchoneta de lona tiene cierre para sacar la espuma y lavar el forro.
1m*50*5=40
1.20=45:soles 
1.50=50 soles','/images/693b1a4f92926_2bdb70d7-733d-4819-808a-83651b3a94fd-01d0a984.webp','["/images/693b1a4f92926_2bdb70d7-733d-4819-808a-83651b3a94fd-01d0a984.webp","/images/693b1a4f92b3c_cd55d01a-9228-4264-b996-ad6ea76a65af-7e8a61fd.webp","/images/693b1a4f92cce_b53be46e-ebb4-4df9-972b-17e0029be10d-f5f4dbcf.webp","/images/693b58f41dfbb_WhatsApp-Image-2025-12-05-at-11-23-50-PM-6--fc82039c.jpeg","/images/693b58f41e235_WhatsApp-Image-2025-12-05-at-11-23-46-PM-1--9f9281c8.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'20','https://multideportes-internacional-sac.tiendaes.com/?id=20'),
('de202026-1215-4001-8000-000000000021','Mitones guantes deportivos','de202026-1215-4000-8000-000000000002',20,'Guantes Para Gym Y Crossfit Ideal Para Ejercicios
- Material resistente💪
- Antideslizante,talla standar
- Hipoalergénico
- Te protege de posibles caidas por resvalos,unisex,talla standar
- Cuida tus manos de callocidades
- Protege tus manos de ser lastimadas mientras haces ejercicio✌️','/images/693b1a7919e88_42f3af7c-0486-4005-a7b1-44dafe6b480c-da456cc6.webp','["/images/693b1a7919e88_42f3af7c-0486-4005-a7b1-44dafe6b480c-da456cc6.webp","/images/693b1a791a121_4abb0bed-3959-4ca6-9c61-1d1a3e606a3b-6d92e2c5.webp","/images/693b1a791a2da_4f62e990-f4a9-499a-90c4-68771f1242ef-674a0895.webp","/images/693b5946a17d9_WhatsApp-Image-2025-03-25-at-6-35-58-PM-61a035e4.jpeg"]','','["S"]',99,true,false,false,'',null,'21','https://multideportes-internacional-sac.tiendaes.com/?id=21'),
('de202026-1215-4001-8000-000000000022','Cinturón de correa de aceleración','de202026-1215-4000-8000-000000000002',100,'INDISPENSABLE EN LA PREPARACIÓN FÍSICA.
DISEÑO EXCLUSIVO PARA TRABAJAR EXPLOSIÓN MUSCULAR E INCREMENTAR VELOCIDAD.COMPUESTO DE UN ELÁSTICO DE LÁTEX RECUBIERTO, SUPER RESISTENTE PARA TUS ENTRENAMIENTOS INTENSIVOS.

• El cinturón tiene una conexión de 360 grados y es ajustable para la mayoría de los tamaños.
• Ideal para trabajos de entrenamiento
• Excelente medida y calidad
• Única en el mercado','/images/693b1a9b2d610_d6c83321-a291-4f5d-96cc-33a4de375d3a-97d4dd68.webp','["/images/693b1a9b2d610_d6c83321-a291-4f5d-96cc-33a4de375d3a-97d4dd68.webp","/images/693b1a9b2d92e_999a0258-9d7d-4f12-8236-3a47ee8bb602-d78bd9b4.webp"]','','["Estándar"]',100,true,false,false,'',null,'22','https://multideportes-internacional-sac.tiendaes.com/?id=22'),
('de202026-1215-4001-8000-000000000023','Chaleco con cierre neopreno','de202026-1215-4000-8000-000000000002',50,'Su Diseño deportivo cómodo le permitirá quemar grasa y reduce tallas fácilmente. Esta ideado para usarlo en casa, en el trabajo, para hacer ejercicios, deporte, caminata, para organizar tus cosas o donde lo prefieras ya que es cómoda y discreta, no se nota debajo de tu ropa.
*Varon y tambien hay para dama 
','/images/693b59bad8d6a_693b1ac610853_7a21026c-343c-4821-929e-d7eeb9679c78-dcf7718a.webp','["/images/693b59bad8d6a_693b1ac610853_7a21026c-343c-4821-929e-d7eeb9679c78-dcf7718a.webp","/images/693b59bad8ffe_WhatsApp-Image-2024-12-02-at-9-21-39-PM-a31c89f9.jpeg","/images/693b1ac6109df_b86330b1-94fa-45f3-bf07-63e4927ba139-5d40f7f8.webp"]','Negro','["S","m","L","xl"]',100,true,false,false,'',null,'23','https://multideportes-internacional-sac.tiendaes.com/?id=23'),
('de202026-1215-4001-8000-000000000024','Mini escaladora mini elíptica','de202026-1215-4000-8000-000000000002',180,'Mini escaladora de paso portátil con bandas de resistencia y pantalla. Equipo de entrenamiento para usar en el hogar para hombres y mujeres.Pueden trabajar todo el cuerpo completo, mediante el ejercicio, escalera y fitness.
Es de alta calidad, perfecto para trabajar más de 20 músculos centrales diferentes mediante el uso de ejercicios aeróbicos para ayudar a tonificar el pecho, la espalda y los hombros, además de ejercitar la parte interna y externa de los muslos, abdominales y oblicuos. Soporta hasta 100 kg. 
Con solo usarlo durante 20 minutos todos los días.','/images/693b59e31f85c_693b1afb1d064_d879983c-a153-4ea8-8381-e026ad60de83-873e3f27.webp','["/images/693b59e31f85c_693b1afb1d064_d879983c-a153-4ea8-8381-e026ad60de83-873e3f27.webp","/images/693b59e31fa7f_267a5c1d-39bf-46fc-8678-62d43c68e84d-40f79a91.webp"]','','["Estándar"]',98,true,true,false,'Destacado',null,'24','https://multideportes-internacional-sac.tiendaes.com/?id=24'),
('de202026-1215-4001-8000-000000000025','Liga de resistencia tubular','de202026-1215-4000-8000-000000000002',30,'Bandas de entrenamiento conjunto se aplica a diferentes tipos de ejercicio. bandas elásticas gruesas de diferentes niveles de peso le da la flexibilidad para personalizar la intensidad de sus entrenamientos. Aumenta la fuerza muscular y la quema de grasa, y también puede ayudarlo a mejorar la coordinación, la resistencia, la flexibilidad, el rango de movimiento y el ejercicio de diferentes grupos musculares.
','/images/693b5aaa8e741_693b1b27435cb_5a75371d-e289-41cd-9714-4a75edc5f84f-1fc0f38a.webp','["/images/693b5aaa8e741_693b1b27435cb_5a75371d-e289-41cd-9714-4a75edc5f84f-1fc0f38a.webp","/images/693b5aaa8e9b2_WhatsApp-Image-2024-04-24-at-9-08-04-PM-2--943327ef.jpeg","/images/693b1b2743701_c7eb5c39-57dc-4b0e-a73c-fd966c7a9317-24da1153.webp","/images/693b5aaa8eb68_693b1b27433f4_0e237c84-c5f7-4bde-a41c-f2136f8fa046-41a69b07.webp"]','','["Estándar"]',100,true,false,false,'',null,'25','https://multideportes-internacional-sac.tiendaes.com/?id=25'),
('de202026-1215-4001-8000-000000000026','5ligas elásticas cerradas largas crossfit','de202026-1215-4000-8000-000000000002',150,'La banda de resistencia se puede combinar con la mayoría de las máquinas del gimnasio para ayudarte a practicar más y mejorar tus resultados.

Material: Látex

Set de 5 bandas (rojo, amarillo,morado ,verde ,azul)
DIFERENTES RESISTENCIAS.','/images/693b1b71a31f0_f13e408b-d452-4ae9-8a0d-0160af01b320-96f99da6.webp','["/images/693b1b71a31f0_f13e408b-d452-4ae9-8a0d-0160af01b320-96f99da6.webp","/images/693b1b71a340f_d011babb-800e-41a0-b3e8-4debe5653212-c16d77c2.webp","/images/693b1b71a35be_3732e426-44e7-454a-94f9-f8de8e4ad073-6b89b16d.webp","/images/693b5b105459a_WhatsApp-Image-2025-09-26-at-7-15-04-PM-2--2e126254.jpeg","/images/693b5b1054927_WhatsApp-Image-2025-09-26-at-7-15-04-PM-1--2250c33c.jpeg"]','','["Estándar"]',100,true,true,false,'Destacado',null,'26','https://multideportes-internacional-sac.tiendaes.com/?id=26'),
('de202026-1215-4001-8000-000000000027','Set de felpa antisudor','de202026-1215-4000-8000-000000000002',25,'*Dos muñequeras (uno para cada mano)
*Una vincha 

✅ Hecho de material de felpa suave, muy cómodo, es adecuado para el tenis, gimnasio, baloncesto y otros deportes.
Puede proporcionar una compresión cómoda y un apoyo firme para tu muñeca.
Material suave que no ocasionan alergias en la piel.
*Tambien hacemos servicio de bordado personalizado a partir de 100 unidades( precio especial)','/images/693b5c664e37d_WhatsApp-Image-2025-12-05-at-8-13-33-PM-1--7902ffdf.jpeg','["/images/693b5c664e37d_WhatsApp-Image-2025-12-05-at-8-13-33-PM-1--7902ffdf.jpeg","/images/693b1bb134d74_c54f54d2-9636-4cc1-85d7-dbdc27e3a267-12f96770.webp","/images/693b1bb1358d3_8ff29f9b-aedc-4147-a563-cfd44ef5d6c1-e2b882ae.webp","/images/693b5c664e5dd_WhatsApp-Image-2025-12-05-at-8-07-11-PM-1--dee0bc11.jpeg","/images/693b5c664e755_693b1bb134ae5_7ad86329-f9e3-4c67-9cb4-21f613fa8b6c-708d6614.webp","/images/693b5c664e8ac_WhatsApp-Image-2025-12-05-at-8-13-33-PM-224852e2.jpeg","/images/693b5c664f31e_WhatsApp-Image-2025-12-05-at-8-13-35-PM-aff3b2e9.jpeg","/images/693b5c664f507_WhatsApp-Image-2025-12-11-at-7-04-56-PM-1--fb17c200.jpeg","/images/693b5c664f65f_WhatsApp-Image-2025-12-11-at-7-04-56-PM-f0641473.jpeg","/images/693b5c664f7f1_WhatsApp-Image-2025-12-11-at-7-04-55-PM-4aef72ba.jpeg"]','Azul ,rojo,negro,blanco','["Estándar"]',98,true,false,false,'Destacado',null,'27','https://multideportes-internacional-sac.tiendaes.com/?id=27'),
('de202026-1215-4001-8000-000000000028','Set 3 bandas cerradas','de202026-1215-4000-8000-000000000002',35,'set de 3 -35 soles
set de 5 -40 soles 

 DIFERENTES NIVELES DE INTENSIDAD Para diferentes entrenamientos de fuerza, estas 5 Ligas elásticas de diferentes colores y resistencia se pueden usar solos o en combinación según su gusto. Adecuados para cualquiera, novatos, fanáticos del fitness, deportistas olímpicos, etc.
5 bandas 
5 niveles de resistencias
Vienen en colores.
Material latex
Alta calidad.','/images/69715d3def387_1b14e0d1-c53b-4522-9af3-ad94a3751ddf-dfaa354c.webp','["/images/69715d3def387_1b14e0d1-c53b-4522-9af3-ad94a3751ddf-dfaa354c.webp","/images/69715d3def600_072ad1ae-cf63-4782-98a3-8ab0131406f4-8e46682a.webp","/images/69715d3def789_3a30a0ee-9dd2-4cb5-86b7-cc15440a5132-8638a650.webp","/images/69715d3df180d_693b5c9e4fe61_ce6ef83a-0012-4d42-95b4-0675d7bb72a0-090905d9.webp","/images/69715d3df1a0d_693b1beb1eb95_49bf85db-8811-4203-91ad-7bce6532a217-4b4c1a8a.webp","/images/69715d3df1bb6_1e545003-bfa6-4845-b488-c1679021aede-a1d79cdd.jpg"]','','["Estándar"]',99,true,false,false,'',null,'28','https://multideportes-internacional-sac.tiendaes.com/?id=28'),
('de202026-1215-4001-8000-000000000029','Revoflex entrenamiento corporal','de202026-1215-4000-8000-000000000002',40,'6 Niveles de entrenamiento
¡Entrenamiento abdominal intenso!
Define abdominales superiores, medios,
inferiores y oblicuos.
Consigue cintura atractiva.
Desarrolla pecho, espalda, brazos, hombros
y abdominales en un movimiento.
Moldea tu cuerpo rápido, fácil y sin esfuerzo.
Tecnología de fuerza bi-direccional asistida.
Tan compacto que lo puedes llevar donde quieras.
Se pueden realizar 44 ejercicios diferentes.
Tonifica los músculos','/images/693b1c608807f_861a1d3d-b2bf-473e-b20c-8a0c27942796-d26a83f0.webp','["/images/693b1c608807f_861a1d3d-b2bf-473e-b20c-8a0c27942796-d26a83f0.webp","/images/693b1c60882a5_16f7dc02-7cf0-4402-ad07-7ad7fbbca9e7-322f9426.webp","/images/693b1c6088403_23bbaccd-13d0-476a-8a41-cde9b163ec2a-bf2f61ef.webp"]','','["Estándar"]',99,true,false,false,'',null,'29','https://multideportes-internacional-sac.tiendaes.com/?id=29'),
('de202026-1215-4001-8000-000000000030','Juego de mancuernas ajustables 20kg','de202026-1215-4000-8000-000000000002',180,'Puedes elegir diferentes pesos de acuerdo a tus propias preferencias para satisfacer las necesidades de intensidad de ti y tu familia en diferentes etapas de ejercicio.
5 modos: juego de mancuernas ajustables XTREME , con 5 modos de uso: como mancuernas,como barra corta y larga, pesa Rusa y push up.
Lleva mancuernas a tu hogar, construye tu gimnasio en casa. Comienza tu viaje de fitness con un entrenamiento de mancuernas','/images/693b1c8fd1647_WR2Z6emPeG1JDO8v0aOj-4e2c80c4.png','["/images/693b1c8fd1647_WR2Z6emPeG1JDO8v0aOj-4e2c80c4.png","/images/693b1c8fd20ac_TdhHcUljbV5W77QrmaI7-9354d061.png"]','','["Estándar"]',98,true,true,false,'Oferta',200,'30','https://multideportes-internacional-sac.tiendaes.com/?id=30'),
('de202026-1215-4001-8000-000000000032','1 banda elastica de estiramiento','de202026-1215-4000-8000-000000000002',20,'La banda elástica tiene buena elasticidad, 
También puede ayudarte a aumentar la resistencia, la flexibilidad, el rango de movimiento y la fuerza muscular o la recuperación.
Consigue tu entrenamiento en cualquier lugar: compacto y ligero hace que sea fácil conseguir la máxima quema de grasa.
Entrenamiento personal o terapia de oficina y viajes: los paquetes son fáciles de llevar e ideales para elegir un equipo de entrenamiento en casa o de entrenamiento para la oficina o en la carretera.','/images/693b5d32c6173_WhatsApp-Image-2025-12-05-at-9-23-54-PM-6236010f.jpeg','["/images/693b5d32c6173_WhatsApp-Image-2025-12-05-at-9-23-54-PM-6236010f.jpeg","/images/693b5d32c64d7_WhatsApp-Image-2025-09-26-at-7-15-12-PM-d5298ec0.jpeg","/images/693b5d32c674c_WhatsApp-Image-2025-09-26-at-7-15-11-PM-3--5f033f48.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'32','https://multideportes-internacional-sac.tiendaes.com/?id=32'),
('de202026-1215-4001-8000-000000000033','Kit grip para manos y antebrazos x5','de202026-1215-4000-8000-000000000002',45,'No hace falta decir que puede fortalecer sus manos. Kit de entrenamiento de agarre para antebrazo no solo beneficioso para la recuperación de la artritis, el túnel carpiano, la tendinitis y la cirugía de tendones, ideal para la rehabilitación de lesiones, sino también para aliviar la mano.
1. Fortalecedor de antebrazo ajustable con contador de representación, (10 a 60 kg)
2. Bola para ejercitadora de manos para aliviar el estrés,
3. Ejercitador y estirador de dedos de silicona,
4. Entrenador de agarre con junta tórica, y
5. Ejercitador de dedos múltiples y fortalecedor de manos (bolsa de almacenamiento e instrucciones incluidas)

','/images/693b5de1c7d8e_WhatsApp-Image-2025-12-11-at-7-11-06-PM-ee4ed3a6.jpeg','["/images/693b5de1c7d8e_WhatsApp-Image-2025-12-11-at-7-11-06-PM-ee4ed3a6.jpeg","/images/693b5de1c7fd3_WhatsApp-Image-2025-12-02-at-7-10-26-PM-802d6b7c.jpeg","/images/693b5de1c814a_421d4228-6a23-492c-b053-55b0b33468cd-3a073dec.jpg"]','','["Estándar"]',100,true,false,false,'',null,'33','https://multideportes-internacional-sac.tiendaes.com/?id=33'),
('de202026-1215-4001-8000-000000000034','Trampolin saltarin con resortes','de202026-1215-4000-8000-000000000002',179.98,'Llévate el " TRAMPOLÍN" Producto importado. Soporta personas de 120 kilos de peso, Diámetro 36pulgadas ( 91.5 cm aprox). Posee 6 patas enroscables y cobertor para los resortes de acero. (viene en su caja)

Saltar en un trampolín es una forma divertida y efectiva de hacer ejercicio. Es una actividad de bajo impacto que puede ser disfrutada por personas de todas las edades y niveles de condición física','/images/693b1d1d7d8e6_BHvy35sXaljpL5k5gvng-78f06b0f.jpg','["/images/693b1d1d7d8e6_BHvy35sXaljpL5k5gvng-78f06b0f.jpg","/images/693b1d1d7daf2_rIn6AYUjYT1ZlLhQ18Uz-42627b3c.jpg","/images/693b1d1d7dc7a_7WZoHSBjst9HzklrmFE3-7ae219a1.jpg"]','azul negro','["Estándar"]',99,true,false,false,'',null,'34','https://multideportes-internacional-sac.tiendaes.com/?id=34'),
('de202026-1215-4001-8000-000000000035','Snorkel frontal','de202026-1215-4000-8000-000000000001',45,'snrorkel frontal de silicona ','/images/693b5e8d8310c_WhatsApp-Image-2024-02-22-at-12-34-28-PM-d577b82a.jpeg','["/images/693b5e8d8310c_WhatsApp-Image-2024-02-22-at-12-34-28-PM-d577b82a.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'35','https://multideportes-internacional-sac.tiendaes.com/?id=35'),
('de202026-1215-4001-8000-000000000036','Faja reductora cinturilla -nacional','de202026-1215-4000-8000-000000000008',40,'Es la prenda de cintura más efectiva que se conozca, para tener una figura esbelta y delgada, en sólo 2 acciones. Comprime y sostiene firmemente el abdomen, afina la cintura de forma increíble. Ayuda a acelerar la pérdida de peso. El que sostiene firmemente el abdomen, la cintura y la espalda. Además mejora la postura, le da soporte a la espalda. Sostiene y fortalece la piel. Con la tecnología de compresión natural..De origen nacional','/images/693b5eba47463_WhatsApp-Image-2025-12-05-at-11-23-48-PM-2--25fd9473.jpeg','["/images/693b5eba47463_WhatsApp-Image-2025-12-05-at-11-23-48-PM-2--25fd9473.jpeg","/images/693b5eba476b9_WhatsApp-Image-2025-12-09-at-2-30-50-PM-2a13a20c.jpeg"]','','["s","m","l","xl"]',100,true,false,false,'',null,'36','https://multideportes-internacional-sac.tiendaes.com/?id=36'),
('de202026-1215-4001-8000-000000000037','Faja velcro doble ajuste-importada','de202026-1215-4000-8000-000000000008',60,'– Aplana el abdomen y los laterales.
– Incrementa la temperatura corporal.
– Reduce depósitos de grasa.
– Es UNISEX.
– Fácil de lavar.
– Ideal para hacer ejercicios con ella
– Cómodo para uso diario, invisible bajo la ropa.
Faja importada 
','/images/693b5faa9adab_WhatsApp-Image-2025-12-05-at-11-35-25-PM-2f12055d.jpeg','["/images/693b5faa9adab_WhatsApp-Image-2025-12-05-at-11-35-25-PM-2f12055d.jpeg","/images/693b5faa9b0e3_WhatsApp-Image-2025-12-09-at-2-30-05-PM-3fe15f11.jpeg","/images/693b5faa9b95c_WhatsApp-Image-2025-12-05-at-11-35-16-PM-fd43df7d.jpeg","/images/693b5faa9bb84_WhatsApp-Image-2025-09-26-at-7-15-11-PM-2--2593fee3.jpeg"]','','["xs","s","m","l","xl"]',99,true,false,false,'',null,'37','https://multideportes-internacional-sac.tiendaes.com/?id=37'),
('de202026-1215-4001-8000-000000000038','Balancin de equilibrio mas inflador','de202026-1215-4000-8000-000000000002',40,'El balancín es una herramienta versátil para mejorar el equilibrio, la fuerza del core y la coordinación, ideal para diversas rutinas de ejercicio.
Mejora el Equilibrio, Incrementa la Coordinación ,Fortalece el Core,etc.','/images/693b605e387c2_WhatsApp-Image-2025-12-05-at-11-32-08-PM-461e2d0b.jpeg','["/images/693b605e387c2_WhatsApp-Image-2025-12-05-at-11-32-08-PM-461e2d0b.jpeg","/images/693b605e38a57_WhatsApp-Image-2025-12-05-at-11-30-48-PM-1--9523d7eb.jpeg","/images/693b605e38c76_WhatsApp-Image-2025-09-26-at-7-15-11-PM-14181b73.jpeg","/images/693b605e38e57_WhatsApp-Image-2025-09-26-at-7-15-11-PM-1--61414f7a.jpeg","/images/693b605e39028_WhatsApp-Image-2025-09-26-at-7-15-10-PM-5--bf0fe06e.jpeg"]','AL ASAR','["Estándar"]',99,true,false,false,'',null,'38','https://multideportes-internacional-sac.tiendaes.com/?id=38'),
('de202026-1215-4001-8000-000000000039','Step de madera mas faja','de202026-1215-4000-8000-000000000002',69.99,'step de madera mas faja ancha con pega velcro 
*COMPLEMENTO PERFECTO PARA EJERCICIOS EN CASA','/images/693b64a7b7e60_WhatsApp-Image-2025-12-05-at-11-23-50-PM-1--45f09cdb.jpeg','["/images/693b64a7b7e60_WhatsApp-Image-2025-12-05-at-11-23-50-PM-1--45f09cdb.jpeg","/images/693b64a7b81c3_WhatsApp-Image-2025-12-05-at-11-31-28-PM-75ec3562.jpeg","/images/693b64a7b837b_WhatsApp-Image-2025-12-05-at-11-23-45-PM-2--591da7bf.jpeg","/images/693b64a7b85cf_WhatsApp-Image-2024-07-12-at-6-23-50-PM-1--8aa46d43.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'39','https://multideportes-internacional-sac.tiendaes.com/?id=39'),
('de202026-1215-4001-8000-000000000040','Tablero para planchas y flexiones','de202026-1215-4000-8000-000000000002',49.99,'Puede ayudar al principiante a realizar un entrenamiento dirigido en el pecho y la mano hacia atrás, y corregir la postura
Agarre antideslizante: El agarre es cómodo y de gran seguridad en los movimientos, debido a la placa más gruesa, es más seguro hacer ejercicio.
Adecuado para la escena: gimnasia, fitness y aparatos de ejercicio. Multifunción: para ejercitar los músculos del tórax y abdomen, los músculos de los brazos y el dorsal ancho.
Forma los músculos de manera efectiva: proporciona múltiples posiciones y posibles ángulos de ejercicio para dar forma a los músculos de la parte superior del cuerpo','/images/693b64e395e0f_8eccc550-9397-4ea2-8d46-a73a8d8f6499-95fee23b.jpg','["/images/693b64e395e0f_8eccc550-9397-4ea2-8d46-a73a8d8f6499-95fee23b.jpg","/images/693b64e396051_4dddae2f-d217-4484-99c3-3325fce807c8-0019c2e2.jpg"]','','["Estándar"]',99,true,false,false,'',null,'40','https://multideportes-internacional-sac.tiendaes.com/?id=40'),
('de202026-1215-4001-8000-000000000041','Balanza digital bluetooth','de202026-1215-4000-8000-000000000002',40,'Balanza Bluetooth Digital de Vidrio Templado Si estás intentando mantener un peso equilibrado, la báscula Balanza Inteligente es confiable y exacta para el pesaje corporal. Además, proporciona las métricas que necesitas para llevar el control de una vida sana y promover un efectivo cuidado de tu salud. ¡Mucho más que un número! Conocerás cómo está compuesto tu cuerpo en su porcentaje de grasa corporal. Al contar con este dato, planificar tu alimentación se convertirá en una actividad sencilla y llevarás un mejor monitoreo. Ser saludable será una cuestión más simple en tu rutina. Características: • Función: Bluetooth • App de funcionamiento: OKOK • Capacidad máxima: 180 kg • Material: Vidrio templado y plástico ABS • Batería incluida • Activación con la pisada y apagado automático Indicadores disponibles: • Peso • Índice de masa corporal • Grasa corporal • Masa muscular • Agua • Grasa visceral • Masa ósea • Metabolismo basal • Nivel de proteina • Índice de obesidad • Edad corporal Incluye: • (1) Balanza Bluetooth • (2) Pilas AAA ¡No esperes más y adquiere el tuyo!','/images/693b650fb7f2c_WhatsApp-Image-2025-12-09-at-3-25-57-PM-01df83ea.jpeg','["/images/693b650fb7f2c_WhatsApp-Image-2025-12-09-at-3-25-57-PM-01df83ea.jpeg","/images/693b650fb88f6_WhatsApp-Image-2025-12-05-at-11-26-06-PM-1def13fc.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'41','https://multideportes-internacional-sac.tiendaes.com/?id=41'),
('de202026-1215-4001-8000-000000000042','Balon medicinal','de202026-1215-4000-8000-000000000002',65,'Excelente para trabajar la musculatura de todo el cuerpo para ganar fuerza, resistencia cardiovascular y perder peso. • Facilitan la técnica en el caso de ejercicios complejos, ya que tienen un campo de aplicación amplio en diferentes sistemas de entrenamiento. • Se pueden utilizar para entrenamientos metabólicos y entrenamientos de potencia, además de ser una herramienta excelente para trabajar la musculatura, además de prevención y readaptación de lesiones. • Mejora el trabajo propioceptivo: corrige la postura, así como el equilibrio. • Ideal para entrenamiento funcional y Crossfit. • Perfecto para que incorpores a tus rutinas de crossfit o ejercicios como: Tiro o azote, Levantamiento alto, giros, pases de espalda, para trabajo individual o en equipo. Características: * Diseñado para un alto rebote y por ende una mayor versatilidad en los ejercicios. * Construido en caucho de alta resistencia. * Diseño superficial con alto agarre.
2KILOS -65 SOLES
3K-75 SOLES
4K-85  SOLES','/images/693b65854e304_WhatsApp-Image-2025-12-05-at-11-23-51-PM-3--38103c39.jpeg','["/images/693b65854e304_WhatsApp-Image-2025-12-05-at-11-23-51-PM-3--38103c39.jpeg","/images/693b65854e62b_WhatsApp-Image-2025-12-05-at-11-23-51-PM-2--8469d337.jpeg","/images/693b65854e865_WhatsApp-Image-2025-12-05-at-11-23-51-PM-4--81538626.jpeg","/images/693b65854ecf4_WhatsApp-Image-2025-12-05-at-11-23-52-PM-51c1ac68.jpeg"]','','["2-3-4-5k"]',100,true,false,false,'',null,'42','https://multideportes-internacional-sac.tiendaes.com/?id=42'),
('de202026-1215-4001-8000-000000000043','Mini trampolin plegable con barra','de202026-1215-4000-8000-000000000002',200,'El MINI TRAMPOLÍN PLEGABLE CON BARRA TORNEO –  es la solución perfecta para integrar un trampolín para ejercicio eficiente y seguro en tu rutina fitness. Diseñado por la marca TORNEO, este modelo combina innovación y resistencia gracias a su estructura fabricada con materiales premium. La cama elástica, elaborada en nylon de alta calidad, garantiza durabilidad y un rebote óptimo, mientras que el sistema de 28 ganchos de alta resistencia asegura estabilidad y reduce el impacto en articulaciones durante entrenamientos intensos como jumping, cardio o ejercicios de fuerza. Con un soporte regulable de hasta 1 metro de altura, este trampolín se adapta a usuarios de diferentes estaturas, brindando soporte ergonómico para movimientos dinámicos y seguros.','/images/6a07b626dcc61_ChatGPT-Image-14-may-2026-20_18_07_opt-1e1cbc7b.webp','["/images/6a07b626dcc61_ChatGPT-Image-14-may-2026-20_18_07_opt-1e1cbc7b.webp","/images/6a07b626dce9a_ChatGPT-Image-14-may-2026-20_19_01_opt-cb5b9d7b.webp","/images/6a07b626dd072_ChatGPT-Image-13-may-2026-12_10_48_opt-de93a755.webp","/images/6a07b626dd28d_WhatsApp-Image-2026-02-27-at-7-09-23-PM-07882f48.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'43','https://multideportes-internacional-sac.tiendaes.com/?id=43'),
('de202026-1215-4001-8000-000000000044','Cuerda de saltar con contador','de202026-1215-4000-8000-000000000002',25,' Te brinda resistencia muscular. Al ser un ejercicio continuo, tu resistencia mejorará considerablemente, mientras ganas fuerza.
Soga para saltar con contador. 
Perfecto para llevar el control sin distracciones. 
Una vez finalizada tu rutina, se puede resetear para el próximo uso. ','/images/693b679af3ffb_WhatsApp-Image-2025-12-09-at-3-42-32-PM-4a94f8d3.jpeg','["/images/693b679af3ffb_WhatsApp-Image-2025-12-09-at-3-42-32-PM-4a94f8d3.jpeg","/images/693b679b000c7_WhatsApp-Image-2025-05-29-at-9-08-13-PM-31a5fbfe.jpeg","/images/693b679b002d8_WhatsApp-Image-2025-12-05-at-11-23-52-PM-1--f1fb352a.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'44','https://multideportes-internacional-sac.tiendaes.com/?id=44'),
('de202026-1215-4001-8000-000000000045','Step aerobico importado','de202026-1215-4000-8000-000000000002',80,'Dimensiones montado: aprox.: 68 x 28 x 15 cm
Construcción estable
Fácil de guardar
Pies antideslizantes para un uso seguro en cualquier superficie
Aparato deportivo para un entrenamiento eficaz en casa
Altura regulable de 10 a 15 cm
Alta calidad y seguridad.
Plástico antialérgico.
2 niveles -80 soles
3 niveles -100 soles','/images/693b67d14ff03_WhatsApp-Image-2025-12-09-at-3-55-14-PM-3e0bfac1.jpeg','["/images/693b67d14ff03_WhatsApp-Image-2025-12-09-at-3-55-14-PM-3e0bfac1.jpeg","/images/693b67d150175_WhatsApp-Image-2025-12-09-at-3-55-36-PM-76d6583f.jpeg","/images/693b67d1502dc_WhatsApp-Image-2025-12-09-at-3-55-57-PM-d56026fd.jpeg","/images/693b67d150418_WhatsApp-Image-2025-12-05-at-11-23-51-PM-1--37fe9cd1.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'45','https://multideportes-internacional-sac.tiendaes.com/?id=45'),
('de202026-1215-4001-8000-000000000046','Set ejercitar  brazos y pecho','de202026-1215-4000-8000-000000000002',60,'SET COMPLETO :PARA EJERCITAR BRAZOS Y PECHO 
EXTENSOR,SOGA,GRIP,BARRA ','/images/693b68228fda1_WhatsApp-Image-2025-12-05-at-11-23-50-PM-2--eb7efc55.jpeg','["/images/693b68228fda1_WhatsApp-Image-2025-12-05-at-11-23-50-PM-2--eb7efc55.jpeg","/images/693b682290047_WhatsApp-Image-2025-12-05-at-11-23-50-PM-4--c55eb23e.jpeg","/images/693b682290226_WhatsApp-Image-2025-12-05-at-11-23-50-PM-3--34d78000.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'46','https://multideportes-internacional-sac.tiendaes.com/?id=46'),
('de202026-1215-4001-8000-000000000047','Body trimer metal, completo','de202026-1215-4000-8000-000000000002',59.99,'BODY TRIMER METALICO
GRIP
SALTA SOGA
','/images/693b6866bf247_692ddf8a-aa78-4f64-bd2b-1ef543214df2-1a2fbc8c.jpg','["/images/693b6866bf247_692ddf8a-aa78-4f64-bd2b-1ef543214df2-1a2fbc8c.jpg","/images/693b6866bf4e7_71cce294-2434-47a2-83a3-fb3e67ee3a3e-55f04539.jpg","/images/693b6866bfe96_d9d43695-6d6a-4250-80ff-5aacc8c823ea-0fcb75e7.jpg"]','','["Estándar"]',99,true,false,false,'',null,'47','https://multideportes-internacional-sac.tiendaes.com/?id=47'),
('de202026-1215-4001-8000-000000000048','Disco twister con ligas - cintura de avispa','de202026-1215-4000-8000-000000000002',40,'Material: Plástico
Capacidad de Carga: 85 kilos.
Saca Cintura de Avispa.
Ayudara a mejorar tu coordinación
Forma eficaz para fortalecer los músculos
Estimulación de la circulación sanguínea en los pies a través de protuberancias de masaje.','/images/693b68a713ab1_WhatsApp-Image-2025-12-09-at-9-53-44-PM-accf6c1b.jpeg','["/images/693b68a713ab1_WhatsApp-Image-2025-12-09-at-9-53-44-PM-accf6c1b.jpeg","/images/693b68a713cea_WhatsApp-Image-2025-12-05-at-11-23-49-PM-5--333c0c86.jpeg","/images/693b68a713e84_WhatsApp-Image-2025-12-05-at-11-23-49-PM-3--c58220eb.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'48','https://multideportes-internacional-sac.tiendaes.com/?id=48'),
('de202026-1215-4001-8000-000000000049','Buzo termico sauna','de202026-1215-4000-8000-000000000002',44.99,'BUZO COMPLETO SAUNA Color :Plomo- negro 
- Material :Tela plastificada de PVC Unisex: Para hombres y mujeres. -El Buzo Térmico Sauna, te ayudará a reducir
fácilmente medidas, peso y grasa por medio
del calor y el sudor
- El buzo está compuesto de dos piezas de
vinil muy cómodas: chaqueta y pantalón.
-Aumenta y potencia los ejercicios que hagas,
incrementando el calor y quemando así más
calorías. Es ideal para bajar de peso y eliminar
la retención de líquidos.','/images/693b6a16619da_WhatsApp-Image-2025-12-05-at-11-23-49-PM-6--14821aaf.jpeg','["/images/693b6a16619da_WhatsApp-Image-2025-12-05-at-11-23-49-PM-6--14821aaf.jpeg","/images/693b6a1661d16_WhatsApp-Image-2025-12-09-at-10-00-46-PM-a99e3908.jpeg","/images/693b6a1661ece_WhatsApp-Image-2025-12-05-at-11-23-49-PM-4--174bdc6f.jpeg","/images/693b6a1662949_WhatsApp-Image-2025-12-05-at-11-23-46-PM-04559585.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'49','https://multideportes-internacional-sac.tiendaes.com/?id=49'),
('de202026-1215-4001-8000-000000000050','Rodillera de compresión con varillas y gel','de202026-1215-4000-8000-000000000002',34.99,'Ayuda a alivia el dolor e hinchazón.
Protege las rodillas de las lesiones.
Proporciona soporte extra a la rodilla y los músculos.
Mejora la estabilidad de la rótula y relaja los tendones con una compresión de 360° alrededor de la rodilla.  
Evita tirones y evita la tensión muscular.
VIENE UNA PIEZA EN LA CAJA','/images/693b6a4f54bbc_WhatsApp-Image-2025-12-09-at-10-09-35-PM-92a15d7b.jpeg','["/images/693b6a4f54bbc_WhatsApp-Image-2025-12-09-at-10-09-35-PM-92a15d7b.jpeg","/images/693b6a4f54f18_WhatsApp-Image-2025-12-09-at-10-09-20-PM-1b923e94.jpeg","/images/693b6a4f5517c_WhatsApp-Image-2025-12-05-at-11-23-49-PM-1--4d787e58.jpeg"]','','["S","M","L","XL"]',100,true,false,false,'',null,'50','https://multideportes-internacional-sac.tiendaes.com/?id=50'),
('de202026-1215-4001-8000-000000000051','Pelota pilates gimnasia','de202026-1215-4000-8000-000000000002',40,'Perfecto para gimnasio y en casa
Durable y resistente
Incluye inflador
Presentación en caja','/images/697160eee6d74_693b6afee9c06_WhatsApp-Image-2025-09-26-at-7-15-10-PM-5a08dc72.jpg','["/images/697160eee6d74_693b6afee9c06_WhatsApp-Image-2025-09-26-at-7-15-10-PM-5a08dc72.jpg","/images/697160eee6f7e_38f2f820-07a0-4a01-8c10-26654b16ade8-8ed2ebab.jpg","/images/693b6afee9d6e_WhatsApp-Image-2025-09-26-at-7-15-09-PM-4--303c1038.jpeg","/images/693b6afee9ec9_WhatsApp-Image-2025-09-26-at-7-15-09-PM-5--8a9e8466.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'51','https://multideportes-internacional-sac.tiendaes.com/?id=51'),
('de202026-1215-4001-8000-000000000052','Vendas deportivas adhesiva','de202026-1215-4000-8000-000000000002',14.99,'Soporte no tejido (non-woven) de poliéster con fibras elásticas de poliuretano distribuidas longitudinalmente para otorgar elasticidad
El vendaje contiene un material cohesivo que permite que se adhiera a si mismo, por lo que no requiere el uso de cintas, ganchos o alfileres para su ajuste
Ideal para uso en cualquier Deporte
Impermeable e Transpirable
Mantiene una compresión uniforme, no se desliza o afloja
Evita la maceración y el compromiso de la integridad de la piel','/images/693b6b356a272_WhatsApp-Image-2025-12-09-at-10-25-45-PM-c6fb2195.jpeg','["/images/693b6b356a272_WhatsApp-Image-2025-12-09-at-10-25-45-PM-c6fb2195.jpeg","/images/693b6b356a5aa_WhatsApp-Image-2025-12-09-at-10-25-23-PM-59f6b893.jpeg","/images/693b6b356a7ee_WhatsApp-Image-2025-12-05-at-11-23-48-PM-5--29731b5f.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'52','https://multideportes-internacional-sac.tiendaes.com/?id=52'),
('de202026-1215-4001-8000-000000000054','Bosu ball: equilibrio y entrenamiento','de202026-1215-4000-8000-000000000002',179.99,'Es un medio balón con una base de plástico resistente que se puede utilizar en ambos lados: la parte cóncava y la plana antideslizante. Al realizar ejercicios sobre esta base inestable, fortalecemos nuestra musculatura, especialmente la zona abdominal. Ya sea en entrenamientos cardiovasculares, ejercicios de musculación, pilates, crossfit, o para rehabilitación de lesiones, el Bozu Ball es perfecto.','/images/693b6b9fe494f_image-f5c767bc.png','["/images/693b6b9fe494f_image-f5c767bc.png","/images/693b6b9fe4c59_WhatsApp-Image-2025-12-09-at-10-35-57-PM-79f8fd87.jpeg","/images/693b6b9fe4dbb_WhatsApp-Image-2025-12-09-at-10-35-38-PM-836daa17.jpeg","/images/693b6b9fe5855_WhatsApp-Image-2025-12-05-at-11-23-48-PM-3--46fcf3dd.jpeg"]','','["Estándar"]',97,true,false,false,'',null,'54','https://multideportes-internacional-sac.tiendaes.com/?id=54'),
('de202026-1215-4001-8000-000000000055','Straps para gym','de202026-1215-4000-8000-000000000002',25,'Si alguna vez te has encontrado limitado en tus levantamientos de peso muerto porque tus manos no pueden sostener más la barra, entonces es hora de que consideres usar straps en tus entrenamientos. Los straps para gimnasio son accesorios simples pero altamente efectivos, diseñados para mejorar el agarre en ejercicios pesados, especialmente aquellos donde el fallo muscular en las manos ocurre antes que en los músculos principales que estás entrenando.
viene un par en la caja','/images/693b6bd282b72_WhatsApp-Image-2025-12-09-at-10-40-10-PM-b8d786f9.jpeg','["/images/693b6bd282b72_WhatsApp-Image-2025-12-09-at-10-40-10-PM-b8d786f9.jpeg","/images/693b6bd282e2e_WhatsApp-Image-2025-12-09-at-10-40-29-PM-78cb1a0f.jpeg","/images/693b6bd282feb_WhatsApp-Image-2025-12-09-at-10-41-08-PM-1f912078.jpeg","/images/693b6bd28323b_WhatsApp-Image-2025-12-05-at-11-23-48-PM-648a48ca.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'55','https://multideportes-internacional-sac.tiendaes.com/?id=55'),
('de202026-1215-4001-8000-000000000056','Pelota antiestres - terapia','de202026-1215-4000-8000-000000000002',14.99,'Pelotas de ejercicio para manos, pelota de silicona para fuerza de manos, entrenamiento de terapia con dedos para adultos y niños,  pelotas antiestrés 
3*30soles
unidad 15 soles ','/images/693b6c091890a_WhatsApp-Image-2025-12-09-at-10-46-15-PM-208f83fa.jpeg','["/images/693b6c091890a_WhatsApp-Image-2025-12-09-at-10-46-15-PM-208f83fa.jpeg","/images/693b6c0918b26_WhatsApp-Image-2025-12-09-at-10-46-51-PM-51619dd7.jpeg","/images/693b6c0918cb0_WhatsApp-Image-2025-12-05-at-11-23-47-PM-1--07444a84.jpeg","/images/693b6c09195e6_WhatsApp-Image-2025-12-05-at-11-23-47-PM-af0a4bba.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'56','https://multideportes-internacional-sac.tiendaes.com/?id=56'),
('de202026-1215-4001-8000-000000000057','Ventosa ejercicios abdominales portátil','de202026-1215-4000-8000-000000000002',35,'Altura ajustable
Equipo simple
Ejercicios cuerpo cintura vientre
El equipo de fitness para el hogar utiliza un espacio pequeño y es fácil de utilizar
La ventosa de succión ampliada y engrosada goza de una succión más fuerte y es resistente al uso
Se puede utilizar para el abdomen cintura
Y reduce grasa abdominal cuando tienes entrenamiento abdominal','/images/693b6d9fa9805_WhatsApp-Image-2025-09-26-at-7-15-09-PM-3--d6bc33ab.jpeg','["/images/693b6d9fa9805_WhatsApp-Image-2025-09-26-at-7-15-09-PM-3--d6bc33ab.jpeg","/images/693b6d9fa9a17_WhatsApp-Image-2025-09-26-at-7-15-09-PM-2--78541e3c.jpeg","/images/693b6d9fa9b71_WhatsApp-Image-2025-09-26-at-7-15-08-PM-5--687803bb.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'57','https://multideportes-internacional-sac.tiendaes.com/?id=57'),
('de202026-1215-4001-8000-000000000058','Faja lumbar','de202026-1215-4000-8000-000000000008',40,'Faja ortopédica diseñada para brindar soporte y estabilidad en la zona dorsal y lumbar. Fabricada con tela resistente y material elástico que ofrece una sujeción firme y cómoda, ayudando a corregir la postura y reducir tensiones musculares. Ideal para uso ortopédico, contribuye a aliviar molestias y prevenir lesiones en la espalda.','/images/693b6e97b874c_WhatsApp-Image-2025-12-09-at-10-53-19-PM-b84ee2bd.jpeg','["/images/693b6e97b874c_WhatsApp-Image-2025-12-09-at-10-53-19-PM-b84ee2bd.jpeg","/images/693b6e97b8990_WhatsApp-Image-2025-12-09-at-10-55-19-PM-5e6bc7dd.jpeg","/images/693b6e97b8ade_WhatsApp-Image-2024-03-05-at-7-53-34-PM-eb7cccf6.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'58','https://multideportes-internacional-sac.tiendaes.com/?id=58'),
('de202026-1215-4001-8000-000000000059','5 ligas de resistencia','de202026-1215-4000-8000-000000000002',45,'El Set 5 Ligas De Resistencia sirve para diferentes entrenamientos de fuerza, estas 5 bandas elásticas de resistencia se pueden usar solo o en combinación según su gusto. Adecuados para cualquiera, novatos, fanáticos del fitness, deportistas olímpicos, etc.','/images/693b6f77e0f84_WhatsApp-Image-2025-12-11-at-8-25-38-PM-134967a8.jpeg','["/images/693b6f77e0f84_WhatsApp-Image-2025-12-11-at-8-25-38-PM-134967a8.jpeg","/images/693b6f77e1884_WhatsApp-Image-2025-12-05-at-9-24-58-PM-7938af6c.jpeg","/images/693b6f77e1a11_WhatsApp-Image-2025-12-05-at-9-25-25-PM-da382c72.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'59','https://multideportes-internacional-sac.tiendaes.com/?id=59'),
('de202026-1215-4001-8000-000000000060','Ejercitador de brazos y piernas','de202026-1215-4000-8000-000000000002',29.99,'El ejercitador de piernas y brazos es un producto diseñado para brindar a sus usuarios una forma conveniente y sencilla de hacer ejercicio desde la comodidad de su hogar. Este dispositivo cuenta con características que lo hacen muy útil para aquellos que buscan mantenerse en forma y activos.

Una de las principales características del ejercitador de piernas y brazos es su diseño compacto y portátil, lo que lo hace fácil de guardar y transportar. Este dispositivo también cuenta con pedales antideslizantes y manijas ergonómicas, lo que garantiza una experiencia cómoda y segura.','/images/693b7038b55be_WhatsApp-Image-2025-12-09-at-11-03-33-PM-5e530192.jpeg','["/images/693b7038b55be_WhatsApp-Image-2025-12-09-at-11-03-33-PM-5e530192.jpeg","/images/693b7038b5871_WhatsApp-Image-2025-09-26-at-7-15-06-PM-2044f9eb.jpeg","/images/693b7038b59d8_WhatsApp-Image-2025-09-26-at-7-15-05-PM-4--43762997.jpeg","/images/693b7038b610a_WhatsApp-Image-2025-09-26-at-7-15-05-PM-3--898317bb.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'60','https://multideportes-internacional-sac.tiendaes.com/?id=60'),
('de202026-1215-4001-8000-000000000061','Balanza digital de baño','de202026-1215-4000-8000-000000000002',40,'Esta balanza es ideal para controlar tu peso corporal y es fácil de guardar en el baño o debajo de la cama. • Capacidad máxima: Puede soportar hasta 180 kg. • Display digital: Cuenta con una pantalla LCD de 4 dígitos para mostrar el peso. • Plataforma de vidrio templado: La superficie de pesaje está fabricada en vidrio de alta calidad. • A pilas • Dimensiones: Tiene 29 cm de ancho, 2 cm de alto y 33 cm de largo • Activar automático • Apagado automático en 10 segundos','/images/693b7147d3b67_WhatsApp-Image-2025-12-10-at-3-32-38-PM-3e28b602.jpeg','["/images/693b7147d3b67_WhatsApp-Image-2025-12-10-at-3-32-38-PM-3e28b602.jpeg","/images/693b7147d41c1_WhatsApp-Image-2025-12-10-at-3-32-27-PM-299f759f.jpeg","/images/693b7147d432d_WhatsApp-Image-2025-12-10-at-3-32-11-PM-41385c7a.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'61','https://multideportes-internacional-sac.tiendaes.com/?id=61'),
('de202026-1215-4001-8000-000000000062','Chaleco con peso 10 kl','de202026-1215-4000-8000-000000000002',70,'Chaleco lastrado de 10kg peso -70SOLES
, chalecos con peso para entrenamiento: Calistenia, Cardio, Crossfit, Equipo de entrenamiento de chaleco ajustable con peso
Nuestro chaleco de pesas se distribuye por toda la superficie de contacto el cuerpo evitando desbalanceo y su correa ajustable 
permite entrenar con total seguridad.
20kl -100 soles','/images/693b71a67d574_WhatsApp-Image-2025-12-10-at-3-41-33-PM-d0aec2ab.jpeg','["/images/693b71a67d574_WhatsApp-Image-2025-12-10-at-3-41-33-PM-d0aec2ab.jpeg","/images/693b71a67d83e_WhatsApp-Image-2025-12-10-at-3-40-15-PM-78865358.jpeg","/images/693b71a67d9c1_WhatsApp-Image-2025-12-10-at-3-42-08-PM-526798b0.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'62','https://multideportes-internacional-sac.tiendaes.com/?id=62'),
('de202026-1215-4001-8000-000000000063','Faja laboral','de202026-1215-4000-8000-000000000008',35,'Ayuda a prevenir el dolor , daño muscular y lumbar ante el esfuerzo de levantar o dezplazar objetos
– Minimiza las probabilidades de lesiones que suelen ocasionar el deporte y trabajo diario .
– Brinda soporte y ajuste perfecto
– Limita la funciòn pèlvica contribuyendo al correcto alineamiento de la columna
– Corrige las posiciones incorrectas del trabajo .
– Mejora la postura y disminuye el stress muscular ','/images/693b7258a8871_a148be27-dd38-4446-8019-3a71c85540ad-aee6ed8d.jpg','["/images/693b7258a8871_a148be27-dd38-4446-8019-3a71c85540ad-aee6ed8d.jpg","/images/693b7258a8b02_08e14ae8-e936-48ee-a59c-1ec908128c4e-252a0490.jpg","/images/693b7258a8cee_WhatsApp-Image-2023-06-23-at-5-34-54-PM-e0d7ecd3.jpeg","/images/693b7258a9450_WhatsApp-Image-2023-06-23-at-5-37-38-PM-87dc115b.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'63','https://multideportes-internacional-sac.tiendaes.com/?id=63'),
('de202026-1215-4001-8000-000000000064','Ab tomic evolution','de202026-1215-4000-8000-000000000002',200,'Maquina de abdominales 4 niveles
AB TOMIC

Maquina ideal para fortalezer abdominales, brazos, piernas, es multiejercicios, sin electricidad y muy adaptable al espacio, fácil de usar y transportar, obtén los resultados deseados en poco tiempo, tiene varios niveles de resistencia para que te adaptes y alcances tu meta.
Capacidad máxima del usuario: 80kg.
Es plegable.
Incluye manual de rutinas.','/images/693b727758dc3_WhatsApp-Image-2025-12-11-at-12-05-40-PM-a623250a.jpeg','["/images/693b727758dc3_WhatsApp-Image-2025-12-11-at-12-05-40-PM-a623250a.jpeg","/images/693b72775911e_WhatsApp-Image-2025-12-11-at-12-05-55-PM-01811603.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'64','https://multideportes-internacional-sac.tiendaes.com/?id=64'),
('de202026-1215-4001-8000-000000000065','Pesas rusas','de202026-1215-4000-8000-000000000002',34.99,'La Pesa rusa de 2kg, está pensada para entregar la mayor comodidad y resistencia, pues está fabricada en cemento recubierto en PVC. Además, su diseño es ergonómico, facilitando los emblemáticos ejercicios balísticos tan característicos de este tipo de pesa.

No sólo están enfocadas en la parte superior del cuerpo ya que permiten entrenamientos de alta intensidad tienen efectos similares a subirse a una máquina aeróbica, pues queman una cantidad importante de calorías en poco tiempo.

Las pesas rusas son ideales para entrenamiento funcional, crossfit, tonificación, fortalecimiento de brazos y más.

Características:

• Pesa rusa de
  2k-50soles
 4 kilos -60soles
 5k-70soles  
 6k-80soles
• Producto nacional
• Material: PVC
• No maltrata el piso
• Ideales para entrenamiento funcional, crossfit, tonificación, fortalecimiento de brazos y más
• Color se envía al azar
','/images/693b72980d886_WhatsApp-Image-2025-12-10-at-3-55-40-PM-69172ad4.jpeg','["/images/693b72980d886_WhatsApp-Image-2025-12-10-at-3-55-40-PM-69172ad4.jpeg","/images/693b72980dbed_WhatsApp-Image-2025-12-10-at-3-56-12-PM-48d0261f.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'65','https://multideportes-internacional-sac.tiendaes.com/?id=65'),
('de202026-1215-4001-8000-000000000066','Banda elastica body trimer','de202026-1215-4000-8000-000000000002',35,'Las ligas de resistencia son un dispositivo compacto y sencillo que te permitirá entrenar y trabajar diferentes grupos de músculos del cuerpo. Con estas ligas, podrás realizar una amplia variedad de ejercicios para desarrollar tu torso, brazos, hombros, entre otros, todo desde la comodidad de tu hogar.
Se pueden fijar a una o ambas piernas
• Fabricadas de material elástico','/images/693b72b95c500_WhatsApp-Image-2025-12-10-at-4-11-08-PM-05d35d37.jpeg','["/images/693b72b95c500_WhatsApp-Image-2025-12-10-at-4-11-08-PM-05d35d37.jpeg","/images/693b72b95d667_WhatsApp-Image-2025-12-10-at-4-10-48-PM-891d6ef6.jpeg","/images/693b72b95d8f4_WhatsApp-Image-2025-12-10-at-4-10-35-PM-502082f6.jpeg"]','','["Estándar"]',96,true,false,false,'',null,'66','https://multideportes-internacional-sac.tiendaes.com/?id=66'),
('de202026-1215-4001-8000-000000000068','Medias invisibles','de202026-1215-4000-8000-000000000008',40,'VIENE UNA DOCENA EN EL PAQUETE COLORES SURTIDOS ,O BLANCO ENTERO 
DE NAYLON ,POLIESTER CON ALGODON ,LLEVA GOMA TIPO SILICONA EN LA PARTE DE ATRAS PARA QUE NO SE DESLIZE','/images/693b73b6adbf5_WhatsApp-Image-2024-07-03-at-8-40-48-PM-af797dac.jpeg','["/images/693b73b6adbf5_WhatsApp-Image-2024-07-03-at-8-40-48-PM-af797dac.jpeg","/images/693b73b6ade7e_WhatsApp-Image-2024-07-03-at-8-44-10-PM-dced7223.jpeg","/images/693b73b6ae12f_WhatsApp-Image-2024-07-03-at-8-46-09-PM-036186bb.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'68','https://multideportes-internacional-sac.tiendaes.com/?id=68'),
('de202026-1215-4001-8000-000000000069','Licra polo y pantalon','de202026-1215-4000-8000-000000000002',100,'PANTALON DE LICRA POR TALLAS.
CAMISETA LICRADA SUPLEX ','/images/693b753d23950_ad46d048-139f-4513-995a-4bec8da740db-bdea2630.webp','["/images/693b753d23950_ad46d048-139f-4513-995a-4bec8da740db-bdea2630.webp","/images/693b753d23c32_WhatsApp-Image-2024-06-07-at-6-17-44-PM-dc36f3eb.jpeg","/images/693b753d24c1b_440721d6-6de3-4011-832d-cf50fcb747ca-a81ff95d.jpg","/images/693b753d24df0_WhatsApp-Image-2025-07-17-at-4-54-31-PM-7b599511.jpeg"]','','["S","M","L","XL"]',99,true,false,false,'',null,'69','https://multideportes-internacional-sac.tiendaes.com/?id=69'),
('de202026-1215-4001-8000-000000000070','Suspensor truza','de202026-1215-4000-8000-000000000008',40,'Suspensor de material algodón licrado. Ideal para después de cesárea, cirugías o hernias (Inguinal y umbilical)
Brinda sujeción y control de la zona abdominal baja.
Ideal para utilizar después de cirugías o hernias.','/images/693b75f76bf0a_WhatsApp-Image-2025-02-20-at-6-29-03-PM-59930526.jpeg','["/images/693b75f76bf0a_WhatsApp-Image-2025-02-20-at-6-29-03-PM-59930526.jpeg","/images/693b75f76c197_WhatsApp-Image-2025-02-20-at-6-29-02-PM-02b83262.jpeg","/images/693b75f76c325_WhatsApp-Image-2025-12-11-at-8-53-51-PM-3cf96faf.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'70','https://multideportes-internacional-sac.tiendaes.com/?id=70'),
('de202026-1215-4001-8000-000000000071','Codera - rodillera elastica','de202026-1215-4000-8000-000000000002',20,'La compresión alivia el dolor y ayuda reducir las tensiones.
Protección para actividades deportivas y laborales.
Fabricado con material transpirable elástico y ligero.
Indicada para lesiones de codo (tendinitis, epicondilitis, bursitis).
Codo de tenista y golfista.
Artritis.
Esguince de ligamentos.
Formato de venta: Unidad
Talla Única.Viene un par 
Unisex.
rodillera-20soles el par
codera-20soles el par','/images/693b76e727472_WhatsApp-Image-2025-12-11-at-8-55-57-PM-3dd551d3.jpeg','["/images/693b76e727472_WhatsApp-Image-2025-12-11-at-8-55-57-PM-3dd551d3.jpeg","/images/693b76e72778d_WhatsApp-Image-2025-12-11-at-8-56-17-PM-207c86b7.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'71','https://multideportes-internacional-sac.tiendaes.com/?id=71'),
('de202026-1215-4001-8000-000000000072','Rodillera protectora futbol','de202026-1215-4000-8000-000000000003',49.99,'Rodilleras unisex
Espuma de refuerzo de alta densidad buena elasticidad, tejido transpirable que mantiene la piel seca y mas comoda.
Diseño ergonomico super ligero que proporciona libertad de movimiento un protector de rodilla ideal para deportes al aire libre.
Protege y previene lesiones de rodilla durante el ejercicio ya que la mantiene caliente, ademas previene y reduce la rigidez de musculos y articulaciones es efectiva a prueba de impactos y aumenta la circulacion sanguinea.
Ofrece un gran agarre debido a su superficie antideslizante
Talla: " Standar Unica "','/images/693b78176e6cb_WhatsApp-Image-2025-12-04-at-10-05-52-PM-c8907e79.jpeg','["/images/693b78176e6cb_WhatsApp-Image-2025-12-04-at-10-05-52-PM-c8907e79.jpeg","/images/693b81c21e9bb_WhatsApp-Image-2025-12-04-at-10-03-20-PM-ea34d16c.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'72','https://multideportes-internacional-sac.tiendaes.com/?id=72'),
('de202026-1215-4001-8000-000000000073','Rollo de cinta reflectiva de tela','de202026-1215-4000-8000-000000000003',80,'Marcador de cancha Rollo ,48m cinta reflejante textil, buena calidad, no termoadherible, no se deshila facilmente.
CINTA REFLEJANTE TEXTIL Y PLASTIFICADA

Colores: Naranja y verde neón

La mayor visibilidad de día y de noche

Medida 5 cm ancho','/images/693b79179c186_WhatsApp-Image-2025-12-11-at-9-05-19-PM-bb747e12.jpeg','["/images/693b79179c186_WhatsApp-Image-2025-12-11-at-9-05-19-PM-bb747e12.jpeg","/images/693b79179c398_WhatsApp-Image-2025-12-05-at-8-13-34-PM-1--d909106a.jpeg","/images/693b79179c5c3_8ccc6cf5-2fff-4606-bd15-c5afd02db370-7315b740.jpg"]','','["Estándar"]',100,true,false,false,'',null,'73','https://multideportes-internacional-sac.tiendaes.com/?id=73'),
('de202026-1215-4001-8000-000000000074','Elastico de marcar cancha','de202026-1215-4000-8000-000000000003',60,'ELASTICO PARA MARCAR CANCHA NEGRO ,BLANCO,FOSFORECENTE .
5M DE ANCHO *48 METROS DE LARGO ','/images/693b79f1f2375_WhatsApp-Image-2025-12-02-at-7-15-15-PM-21be2758.jpeg','["/images/693b79f1f2375_WhatsApp-Image-2025-12-02-at-7-15-15-PM-21be2758.jpeg","/images/693b79f1f266f_WhatsApp-Image-2025-12-02-at-7-20-34-PM-1--ac946d6f.jpeg","/images/693b79f1f302d_WhatsApp-Image-2025-03-12-at-3-23-53-PM-1--6dfb00a2.jpeg","/images/693b79f1f31e6_WhatsApp-Image-2025-03-12-at-3-23-53-PM-acb33828.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'74','https://multideportes-internacional-sac.tiendaes.com/?id=74'),
('de202026-1215-4001-8000-000000000075','Medidor de presion de aire-barometro','de202026-1215-4000-8000-000000000003',50,' medidor de presión de aire, barómetro, herramienta para baloncesto, fútbol, voleibol,ETC','/images/693b7b1960811_WhatsApp-Image-2025-09-26-at-7-48-03-PM-2--832b8038.jpeg','["/images/693b7b1960811_WhatsApp-Image-2025-09-26-at-7-48-03-PM-2--832b8038.jpeg","/images/693b7b1960afe_WhatsApp-Image-2025-12-02-at-6-58-24-PM-71c6267a.jpeg","/images/693b7b1960d1f_WhatsApp-Image-2025-09-26-at-7-48-03-PM-1--fd76a8a5.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'75','https://multideportes-internacional-sac.tiendaes.com/?id=75'),
('de202026-1215-4001-8000-000000000076','Pizarra cartuchera  tactica de futbol','de202026-1215-4000-8000-000000000003',50,'100% nuevo y de alta calidad!
Material superior: funda de piel sintética, escalón magnético, escritura y borrado, rotulador 2 en 1, que proporciona una impresión clara y vívida para el portapapeles de entrenamiento.
Plegable y fácil de usar: el portapapeles de entrenamiento viene con 2 juegos completos de marcadores magnéticos para que puedas marcar fácilmente la formación y la posición de tu equipo. También se puede plegar cuando estás fuera.','/images/693b7d563f267_0c6fa9c4-aabd-48e3-a8b8-b51ddd52dbb5-489bfea6.jpg','["/images/693b7d563f267_0c6fa9c4-aabd-48e3-a8b8-b51ddd52dbb5-489bfea6.jpg","/images/693b7d563fb0b_WhatsApp-Image-2025-07-09-at-2-51-58-PM-1--faa19491.jpeg","/images/693b7d563fd71_7bf46c11-c3ea-41e3-9863-ad39fddc30c0-1b8d8d43.jpg"]','','["Estándar"]',98,true,false,false,'',null,'76','https://multideportes-internacional-sac.tiendaes.com/?id=76'),
('de202026-1215-4001-8000-000000000077','Set futbolero','de202026-1215-4000-8000-000000000003',60,'-par de canilleras
-par de medias antideslizantes
-par de medias crotadas','/images/693b7de04302a_WhatsApp-Image-2025-09-26-at-7-30-10-PM-1--64344a7f.jpeg','["/images/693b7de04302a_WhatsApp-Image-2025-09-26-at-7-30-10-PM-1--64344a7f.jpeg","/images/693b7de043290_WhatsApp-Image-2025-09-26-at-7-30-10-PM-a4c1c7b6.jpeg","/images/693b7de043d84_WhatsApp-Image-2025-09-26-at-7-30-11-PM-460ef89a.jpeg"]','','["Estándar"]',101,true,false,false,'',null,'77','https://multideportes-internacional-sac.tiendaes.com/?id=77'),
('de202026-1215-4001-8000-000000000078','Pizarra táctica para entrenador de futbol c/tripode','de202026-1215-4000-8000-000000000003',150,'Material:  PVC + Metal
Material duradero
Fichas: 26 piezas magneticas
Incluye 2 Plumónes delgados
Incluye 2 Funda
Facil de almacenar
Patas de soporte plegables
Patas de soporte giratorios 360 grados.','/images/693b7ea54592a_5174c084-2d0b-4a35-ba6e-476af955bc77-4f04ad5a.jpg','["/images/693b7ea54592a_5174c084-2d0b-4a35-ba6e-476af955bc77-4f04ad5a.jpg","/images/693b7ea545bfb_WhatsApp-Image-2025-12-11-at-9-19-34-PM-1--94880ba2.jpeg","/images/693b7ea545dc7_WhatsApp-Image-2025-12-11-at-9-20-13-PM-d69c76c0.jpeg","/images/693b7ea546656_4287b8ea-270e-4f6c-a3b1-565d4d001dd2-82ea64df.jpg"]','','["Estándar"]',96,true,false,false,'',null,'78','https://multideportes-internacional-sac.tiendaes.com/?id=78'),
('de202026-1215-4001-8000-000000000079','Valla deportiva de agilidad','de202026-1215-4000-8000-000000000003',20,'Estas vallas ayudan mejorar tu técnica y velocidad al superar obstáculos

Mejoras la agilidad, el equilibrio y la coordinación en entrenamientos deportivos

Fabricadas en plástico pvc.
','/images/693b7fc9c8fd2_WhatsApp-Image-2025-09-26-at-7-15-08-PM-3--3ffa0232.jpeg','["/images/693b7fc9c8fd2_WhatsApp-Image-2025-09-26-at-7-15-08-PM-3--3ffa0232.jpeg","/images/693b7fc9c93cc_WhatsApp-Image-2025-09-26-at-7-15-08-PM-4--301816dc.jpeg","/images/693b7fc9c9958_WhatsApp-Image-2025-12-11-at-9-34-11-PM-55fbcf28.jpeg","/images/6942043229cad_WhatsApp-Image-2025-12-16-at-1-52-17-PM-1--fd3a5247.jpeg","/images/6942043229fc2_WhatsApp-Image-2025-12-16-at-1-52-17-PM-9de17b1b.jpeg"]','','["Estándar"]',88,true,false,false,'',null,'79','https://multideportes-internacional-sac.tiendaes.com/?id=79'),
('de202026-1215-4001-8000-000000000080','Pelota futbol','de202026-1215-4000-8000-000000000003',35,'PELOTA  MATERIAL PVC VULCANIZADO DE 3 CAPAS , PARA TODO TERRENO

NUMERO : 3-4-5

Material PVC Vulcanizado
De 3 capas vulcanizado
Peso y medida oficial','/images/693b815f56ada_WhatsApp-Image-2025-09-26-at-7-15-06-PM-3--224aa81f.jpeg','["/images/693b815f56ada_WhatsApp-Image-2025-09-26-at-7-15-06-PM-3--224aa81f.jpeg","/images/693b815f56e10_chatgpt-image-5-ago-2025-224257-046633ab.png","/images/693b815f57194_WhatsApp-Image-2025-07-02-at-8-59-03-PM-f9303b9d.jpeg","/images/693b815f57d3d_WhatsApp-Image-2025-07-02-at-8-49-11-PM-16e4c24b.jpeg"]','','["Estándar"]',100,true,true,false,'',null,'80','https://multideportes-internacional-sac.tiendaes.com/?id=80'),
('de202026-1215-4001-8000-000000000081','Red de futbol','de202026-1215-4000-8000-000000000003',150,'Par de redes de fútbol tamaño oficial.

Medidas: 7.32x2.44x2.20 metros (techo 1.60 mt).

Con protección UV.

Material: Poliester trenzado.

n: 60-(grosor)

Color: Blanco.','/images/693b835e13005_WhatsApp-Image-2025-09-20-at-8-28-42-PM-5cb34d44.jpeg','["/images/693b835e13005_WhatsApp-Image-2025-09-20-at-8-28-42-PM-5cb34d44.jpeg","/images/693b835e132ed_WhatsApp-Image-2025-09-20-at-8-01-40-PM-e31ecd88.jpeg","/images/693b835e13f3e_WhatsApp-Image-2025-09-20-at-8-28-42-PM-1--bb1b710a.jpeg","/images/693b835e141bc_WhatsApp-Image-2025-12-11-at-9-49-40-PM-e964edfb.jpeg"]','','["Estándar"]',102,true,false,false,'',null,'81','https://multideportes-internacional-sac.tiendaes.com/?id=81'),
('de202026-1215-4001-8000-000000000082','Red de fulbito','de202026-1215-4000-8000-000000000003',80,'Medida: 3.25 m de largo y 2.25m de alto.
Grosor de hilo de Red: #60
Resistencia UV.
Paquete: 2 Redes
color blanco','/images/693b841619cda_WhatsApp-Image-2025-09-20-at-6-45-13-PM-fe0f0ae4.jpeg','["/images/693b841619cda_WhatsApp-Image-2025-09-20-at-6-45-13-PM-fe0f0ae4.jpeg","/images/693b84161a027_WhatsApp-Image-2025-12-11-at-9-54-13-PM-384853ea.jpeg"]','','["Estándar"]',101,true,false,false,'',null,'82','https://multideportes-internacional-sac.tiendaes.com/?id=82'),
('de202026-1215-4001-8000-000000000083','Inflador multifuncional','de202026-1215-4000-8000-000000000003',30,'Esta herramienta esta diseñada para realizar trabajos de inflado de cualquier tipo de ruedas o válvulas de bicicletas
Como también el inflado de cualquier tipo de balones deportivos, globos de cumpleaños, rellenar y darle consistencia a un colchón inflable, entre otras opciones.','/images/693b84f759d73_WhatsApp-Image-2025-12-11-at-9-57-34-PM-129277aa.jpeg','["/images/693b84f759d73_WhatsApp-Image-2025-12-11-at-9-57-34-PM-129277aa.jpeg","/images/693b84f75a050_whatsapp-image-2025-09-20-at-73636-pm-6b48e078.webp","/images/693b84f75a27d_WhatsApp-Image-2025-09-20-at-7-07-26-PM-2--57ebc94e.jpeg","/images/693b84f75ac0e_a8e48a0e-7510-4a07-86d4-0346995f3bc6-cf32205c.jpg","/images/6941f822400c6_WhatsApp-Image-2025-12-16-at-6-28-34-PM-e982a48f.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'83','https://multideportes-internacional-sac.tiendaes.com/?id=83'),
('de202026-1215-4001-8000-000000000084','Set deportivo pack -1','de202026-1215-4000-8000-000000000003',0.99,'sets deportivos puedes elegir el que mas te acomode ,diferentes precios y accesorios.','/images/694200261a0e0_a2f0f85c-efd4-4205-9d92-78740dcb5c6e-e7ecbce6.jpg','["/images/694200261a0e0_a2f0f85c-efd4-4205-9d92-78740dcb5c6e-e7ecbce6.jpg","/images/693b86277f52f_WhatsApp-Image-2025-07-24-at-9-52-59-PM-1--9f7d5f1e.jpeg","/images/693b86277f7a1_WhatsApp-Image-2025-07-24-at-9-52-59-PM-f426a23f.jpeg","/images/693b86277fa35_WhatsApp-Image-2025-07-24-at-9-52-58-PM-7--91e2174d.jpeg","/images/694200261a3fe_WhatsApp-Image-2025-07-24-at-9-52-59-PM-2--e0751e69.jpeg","/images/694200261a64e_693b86278037d_WhatsApp-Image-2025-07-24-at-9-52-58-PM-5--51da06eb.jpg","/images/693b8627805d9_WhatsApp-Image-2025-07-24-at-9-52-58-PM-4--7b7f43ee.jpeg","/images/693b8627809b8_WhatsApp-Image-2025-07-24-at-9-52-58-PM-3--36294e13.jpeg","/images/693b862780c67_WhatsApp-Image-2025-07-24-at-9-52-58-PM-1--493b9e10.jpeg","/images/693b862780f03_WhatsApp-Image-2025-07-24-at-9-52-58-PM-c9ecb58c.jpeg"]','','["Estándar"]',102,true,false,false,'',null,'84','https://multideportes-internacional-sac.tiendaes.com/?id=84'),
('de202026-1215-4001-8000-000000000085','Par de arcos 1.20*80 plegables','de202026-1215-4000-8000-000000000004',130,'Par de Arcos de Fútbol para Entrenamientos Plegables

Estos arcos son perfectos para entrenamientos y partidos informales, ya que son fáciles de trasportar y montar en cualquier lugar, ya sea en el patio trasero o en el campo

Fácil de usar: configuración instantánea y fácil de plegar, simplemente gira para abrir en la dirección de la propagación de la portería.
Seguro para jugadores y equipos de todas las edades.
La portería de entrenamiento plegable se pliega rápida y fácilmente para una instalación instantánea y fácil portabilidad, se guarda en una bolsa de transporte para un fácil almacenamiento a largo plazo y portabilidad.
Medidas: 120x80x80CM
Incluye estacas.viene con su funda


precio es de los dos arcos no incluye los accesorios ','/images/693b8849c9ba7_WhatsApp-Image-2025-12-11-at-10-11-54-PM-effe0ffa.jpeg','["/images/693b8849c9ba7_WhatsApp-Image-2025-12-11-at-10-11-54-PM-effe0ffa.jpeg","/images/693b8849c9e12_chatgpt-image-24-jul-2025-204748-c15dbf5b.webp","/images/693b8849c9fac_c74387bd-33d5-4d86-bb47-8e56a5f43054-62a8ee66.webp"]','','["Estándar"]',100,true,true,false,'',null,'85','https://multideportes-internacional-sac.tiendaes.com/?id=85'),
('de202026-1215-4001-8000-000000000086','Malla porta balon','de202026-1215-4000-8000-000000000003',40,'Malla red porta pelotas hecha de materiales de alta calidad y resistente al desgarro, gran capacidad de 12-15 balones. Perfecto para balones de fútbol, voleibol, baloncesto, etc. Ideal para guardar y mantener tu espacio ordenado.

Diseño ligero y portátil, fácil de transportar con dos asas para arrastrarla o llevarla en la espalda.

Material: Polipropileno
Color: AL AZAR)
Capacidad Apróx. : 12-15 balones','/images/693b894b0c7d0_WhatsApp-Image-2025-07-10-at-7-25-51-PM-4--ccb3da84.jpeg','["/images/693b894b0c7d0_WhatsApp-Image-2025-07-10-at-7-25-51-PM-4--ccb3da84.jpeg","/images/693b894b0ca93_chatgpt-image-10-jul-2025-210623-c5c5120c.webp","/images/693b894b0cc86_WhatsApp-Image-2025-12-11-at-10-16-03-PM-245c5bac.jpeg"]','','["Estándar"]',102,true,false,false,'',null,'86','https://multideportes-internacional-sac.tiendaes.com/?id=86'),
('de202026-1215-4001-8000-000000000087','Medias deportivas largas','de202026-1215-4000-8000-000000000003',60,'solo vendemos por docena para adelante 
material poliester con pie de algodon.
talla niños juvenil y adulto ','/images/693b8a35e118a_chatgpt-image-25-jul-2025-221323-7eff4df7.webp','["/images/693b8a35e118a_chatgpt-image-25-jul-2025-221323-7eff4df7.webp","/images/693b8a35e13f5_WhatsApp-Image-2025-12-11-at-10-20-09-PM-ac6519c1.jpeg","/images/6942009e48529_WhatsApp-Image-2025-12-16-at-6-28-33-PM-aa671fdd.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'87','https://multideportes-internacional-sac.tiendaes.com/?id=87'),
('de202026-1215-4001-8000-000000000088','1 arco futbol para niños','de202026-1215-4000-8000-000000000003',40,'Arco de fútbol infantil de plástico resistente.
Medidas: 89 cm x 58,5 cm x 58,5 cm.
Tubos tubulares de plástico de 2,5 cm de diámetro.
Fácil ensamblaje con 6 piezas de encastre.
Incluye red lista para usar.','/images/693b8b4883ed2_WhatsApp-Image-2025-12-11-at-10-23-08-PM-37009c69.jpeg','["/images/693b8b4883ed2_WhatsApp-Image-2025-12-11-at-10-23-08-PM-37009c69.jpeg","/images/693b8b48841d7_WhatsApp-Image-2025-12-11-at-10-22-52-PM-1f2294d2.jpeg","/images/693b8b48848f5_WhatsApp-Image-2025-12-11-at-10-11-23-PM-6c36332b.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'88','https://multideportes-internacional-sac.tiendaes.com/?id=88'),
('de202026-1215-4001-8000-000000000089','Bolso porta balon','de202026-1215-4000-8000-000000000003',70,'Color: lona negra
Capacidad: 18 pelotas aprox.
Fondo de lona
Fácil de transportar: incluye 2 correas (para llevarlo tipo mochila)','/images/6940503bbe7ef_693c76d007a43_c44b6e66-3248-48b8-b061-d565f82bdfac-7f88d11f.jpg','["/images/6940503bbe7ef_693c76d007a43_c44b6e66-3248-48b8-b061-d565f82bdfac-7f88d11f.jpg","/images/693c76d00789f_WhatsApp-Image-2025-12-12-at-3-08-08-PM-d1e9fbf8.jpeg","/images/6940503bbeb5c_93c826ca-496a-478c-8cb1-73bc2cee67e0-7971ca37.webp","/images/6940503bbf48a_chatgpt-image-10-jul-2025-202306-ea0c2937.webp"]','','["Estándar"]',102,true,false,false,'',null,'89','https://multideportes-internacional-sac.tiendaes.com/?id=89'),
('de202026-1215-4001-8000-000000000090','Banderin de juez de linea','de202026-1215-4000-8000-000000000003',35,'PAR DE BANDERINES PARA JUEZ DE LINEA
Diseño clásico colores anaranjado y amarillo flúor
Incluye funda para su cuidado y traslado
Mástiles de aluminio con puños de goma espuma
Incluye 1 banderin y la funda (35 soles)
el par 70 soles 
Tambien tenemos:
- Banderin de esquina con punta de metal  ,s/50 cada uno
-Banderin con la base de pvc esfera s/35 cada uno 
','/images/693da7078e7ec_WhatsApp-Image-2025-12-12-at-3-16-37-PM-3--8a43e87f.jpeg','["/images/693da7078e7ec_WhatsApp-Image-2025-12-12-at-3-16-37-PM-3--8a43e87f.jpeg","/images/693da7078eb88_WhatsApp-Image-2025-06-05-at-5-49-14-PM-e8e50836.jpeg","/images/693da7078ede2_WhatsApp-Image-2025-04-16-at-5-35-49-PM-cefeaea3.jpeg","/images/693da7078f452_WhatsApp-Image-2025-04-16-at-8-36-03-PM-4f6d618e.jpeg","/images/693da7078f5d1_WhatsApp-Image-2024-05-16-at-10-41-34-PM-1--fb0863ac.jpeg","/images/693da7078f772_WhatsApp-Image-2025-04-16-at-8-11-04-PM-37f14aa8.jpeg","/images/6941f7bd2f88b_WhatsApp-Image-2025-12-16-at-1-52-16-PM-4--41aa122d.jpeg","/images/6a05376005f45_WhatsApp-Image-2026-05-13-at-9-45-35-PM-12219fdc.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'90','https://multideportes-internacional-sac.tiendaes.com/?id=90'),
('de202026-1215-4001-8000-000000000091','Sets de entrenar pack 2','de202026-1215-4000-8000-000000000003',1,'Elige el que mas te guste cada uno en su imagen tiene su precio y que contiene','/images/6941f9d504e9b_WhatsApp-Image-2025-12-16-at-6-28-31-PM-b8789201.jpeg','["/images/6941f9d504e9b_WhatsApp-Image-2025-12-16-at-6-28-31-PM-b8789201.jpeg","/images/6941f9d505495_WhatsApp-Image-2025-12-16-at-6-28-32-PM-da5b1d17.jpeg","/images/6941f9d50567d_WhatsApp-Image-2025-12-16-at-6-28-32-PM-1--4a0a5bf3.jpeg","/images/6941f9d505905_05676b83-2fed-42f3-b290-bc8b8f8ec6f3-38807821.jpg","/images/6941f9d505d8d_WhatsApp-Image-2025-12-12-at-3-16-37-PM-2238a85c.jpeg","/images/6941f9d505ffc_WhatsApp-Image-2025-12-16-at-7-30-09-PM-3e4353c0.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'91','https://multideportes-internacional-sac.tiendaes.com/?id=91'),
('de202026-1215-4001-8000-000000000092','Soga crossfit','de202026-1215-4000-8000-000000000002',169.99,'6.8 KG -9 METROS*1.80 PULGADAS -S/170
8.30 KG -9 METROS *1.80 PULGADAS S/180
15.2KG -12 METROS *2 PULGADAS S/250','/images/694205756d825_a1afabfa-f74d-46ae-bf56-12c96e3b21b9-4b85271f.jpg','["/images/694205756d825_a1afabfa-f74d-46ae-bf56-12c96e3b21b9-4b85271f.jpg","/images/694205756daf6_WhatsApp-Image-2025-12-16-at-8-16-30-PM-4acbf897.jpeg","/images/694205756dc45_a009a547-d785-40dd-a74f-42e01015101d-3a22c813.jpg","/images/694205756eb82_WhatsApp-Image-2025-12-16-at-1-52-17-PM-2--78679e60.jpeg","/images/694205756ed4d_66d4a205-43f6-47eb-8738-ef5d5bcb29ee-3f00ced6.jpg"]','','["Estándar"]',100,true,false,false,'',null,'92','https://multideportes-internacional-sac.tiendaes.com/?id=92'),
('de202026-1215-4001-8000-000000000093','Silbato electronico','de202026-1215-4000-8000-000000000003',45,'Adecuados para todos los eventos deportivos y alarma en caso de una emergencia que amenace al personal,
Silbato electrónico de tres tonos con silbato de supervivencia de mano ,para entrenar palomas mascotas, acampar al aire libre, caminar en bote,etc.','/images/69420af2f1c62_WhatsApp-Image-2025-12-16-at-8-37-20-PM-2--4ed8b85a.jpeg','["/images/69420af2f1c62_WhatsApp-Image-2025-12-16-at-8-37-20-PM-2--4ed8b85a.jpeg","/images/69420af2f1f43_whatsapp-image-2025-12-16-at-83720-pm-1-5945ad7d.webp","/images/69420af2f2144_WhatsApp-Image-2025-12-16-at-8-37-20-PM-51b4dc6b.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'93','https://multideportes-internacional-sac.tiendaes.com/?id=93'),
('de202026-1215-4001-8000-000000000094','Cronometro digital','de202026-1215-4000-8000-000000000003',25,'Precisión: Los cronómetros digitales pueden medir intervalos de tiempo con una exactitud de milisegundos, lo que los hace ideales para actividades que requieren mediciones precisas.
Facil uso ,durabilidad y portabilidad ','/images/69420da6b4511_WhatsApp-Image-2025-12-16-at-8-36-39-PM-89aa1690.jpeg','["/images/69420da6b4511_WhatsApp-Image-2025-12-16-at-8-36-39-PM-89aa1690.jpeg","/images/69420da6b47c2_WhatsApp-Image-2025-12-16-at-8-36-39-PM-1--017c041e.jpeg","/images/69420da6b48eb_WhatsApp-Image-2025-12-16-at-8-49-01-PM-d17e7f7d.jpeg","/images/69420da6b4a0c_WhatsApp-Image-2025-12-16-at-8-49-15-PM-dda4c1f1.jpeg"]','','["Estándar"]',102,true,false,false,'',null,'94','https://multideportes-internacional-sac.tiendaes.com/?id=94'),
('de202026-1215-4001-8000-000000000095','Silbato fox 40 shark','de202026-1215-4000-8000-000000000003',25,'El primer silbato Fox 40 sin bola diseñado específicamente para el exterior.
Sonido excepcional! Extremadamente fácil de pitar! Funciona en condiciones húmedas y secas! Un rendimiento impecable y consistente hace que el silbato preferido, más fiable y de confianza para las emergencias, el rescate, el aire libre y la seguridad personal. Emite una potencia de sonido dde 120 dB sin esfuerzo y se puede escuchar a kilómetros y en entornos de intenso ruido ambiental. Específicamente diseñado para funcionar en condiciones metereologicas extremas!','/images/694210e1979e0_c7de48b7-f8c4-4d9c-b215-2e828616046e-13022a5e.jpg','["/images/694210e1979e0_c7de48b7-f8c4-4d9c-b215-2e828616046e-13022a5e.jpg","/images/69420ee24fbae_WhatsApp-Image-2025-12-16-at-8-34-57-PM-4--a4487ecd.jpeg","/images/69420ee24fd54_WhatsApp-Image-2025-12-16-at-8-34-57-PM-3--b6592713.jpeg","/images/69420ee250a6a_WhatsApp-Image-2025-12-16-at-8-57-18-PM-ac8275fa.jpeg","/images/694210e197bd7_69420ee24f92a_WhatsApp-Image-2025-12-16-at-8-34-57-PM-1--b8fc79ca.jpg"]','','["Estándar"]',100,true,false,false,'',null,'95','https://multideportes-internacional-sac.tiendaes.com/?id=95'),
('de202026-1215-4001-8000-000000000096','Silbato de metal','de202026-1215-4000-8000-000000000003',10,'SILBATO 10 SOLES 
MAS TARJETAS S/25 "TODO" 
Amplias aplicaciones: adecuado para árbitros, entrenadores, entrenadores, instructores, deportes, salvavidas, profesores, autodefensa, supervivencia, emergencia, pastoreo, entrenamiento de aves o perros, etc.
Calidad premium: 100% acero inoxidable de alta calidad y apto para uso alimentario, seguro, duradero y resistente de usar, mucho mejor que el plástico.
Sonido nítido y ruidoso: el sonido es alto y nítido, puedes llamar rápidamente la atención de la multitud en cualquier momento que desees','/images/69420fbbd5dcd_WhatsApp-Image-2025-12-16-at-9-01-54-PM-e1bb2aff.jpeg','["/images/69420fbbd5dcd_WhatsApp-Image-2025-12-16-at-9-01-54-PM-e1bb2aff.jpeg","/images/69420fbbd60bb_WhatsApp-Image-2025-12-16-at-8-27-51-PM-1--24878ab9.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'96','https://multideportes-internacional-sac.tiendaes.com/?id=96'),
('de202026-1215-4001-8000-000000000097','Silbato de plastico pvc','de202026-1215-4000-8000-000000000003',10,'Silbatos de emergencia  con cordón y empuñadura bucal, sonido fuerte y nítido, silbato de plástico ideal para salvavidas, autodefensa ,emergencia,deportes,etc.

SILBATO SOLO 10 SOLES CON TARJETAS 25 SOLES TODO.
','/images/694210915b52e_WhatsApp-Image-2025-12-16-at-8-32-58-PM-2--834598e9.jpeg','["/images/694210915b52e_WhatsApp-Image-2025-12-16-at-8-32-58-PM-2--834598e9.jpeg","/images/694210915b733_WhatsApp-Image-2025-12-16-at-8-27-51-PM-2--b5e4380d.jpeg","/images/694210915b9da_WhatsApp-Image-2025-12-16-at-6-28-33-PM-4--f6d03543.jpeg","/images/694210915bbc4_WhatsApp-Image-2025-12-16-at-6-28-32-PM-5--bd59bd09.jpeg"]','','["Estándar"]',97,true,false,false,'',null,'97','https://multideportes-internacional-sac.tiendaes.com/?id=97'),
('de202026-1215-4001-8000-000000000098','Silbato fox 40','de202026-1215-4000-8000-000000000003',20,'Sonido potente y claro: Su potencia de sonido de hasta 115 dB garantiza que tu mensaje se escuche en todo momento, incluso en entornos ruidosos. Diseño sin bola, durabilidad, versatilidad, comodidad.
silbato fox 40 clasic -20 soles 
con tarjeta 35 soles" todo "
','/images/694212de755ed_WhatsApp-Image-2025-12-16-at-8-31-38-PM-2--c7899ab8.jpeg','["/images/694212de755ed_WhatsApp-Image-2025-12-16-at-8-31-38-PM-2--c7899ab8.jpeg","/images/694212de758ed_WhatsApp-Image-2025-12-16-at-8-31-38-PM-1--2e372bf5.jpeg","/images/694212de75afa_WhatsApp-Image-2025-12-16-at-8-27-51-PM-c4d88411.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'98','https://multideportes-internacional-sac.tiendaes.com/?id=98'),
('de202026-1215-4001-8000-000000000099','Chalecos deportivos','de202026-1215-4000-8000-000000000003',10,'Solo por docena chaleco deportivo cerrado o con elastico a los lados tallas standar  s/120 la docena.
Estampado es aparte numero logo nombres etc .','/images/6942137b125fa_WhatsApp-Image-2025-12-16-at-1-58-12-PM-1--f92d1664.jpeg','["/images/6942137b125fa_WhatsApp-Image-2025-12-16-at-1-58-12-PM-1--f92d1664.jpeg","/images/6942137b12983_WhatsApp-Image-2025-12-16-at-1-58-12-PM-2--805ff965.jpeg"]','','["Estándar"]',96,true,false,false,'',null,'99','https://multideportes-internacional-sac.tiendaes.com/?id=99'),
('de202026-1215-4001-8000-000000000100','Ladrillos multifuncionales','de202026-1215-4000-8000-000000000004',10,'Bloques gigantes,los ladrillos de psicomotricidad son ideales para el desarrollo motor, la creatividad y la coordinación.

Material: Plástico. Colores variados .No toxico

*120 soles la docena* ','/images/694216067788a_WhatsApp-Image-2025-12-16-at-9-26-00-PM-5660fb40.jpeg','["/images/694216067788a_WhatsApp-Image-2025-12-16-at-9-26-00-PM-5660fb40.jpeg","/images/6942160677a76_WhatsApp-Image-2025-12-16-at-1-58-08-PM-61770c9f.jpeg","/images/6942160677ce5_70818af1-610b-4030-8850-5b1e2c18191b-9223d085.jpg"]','','["Estándar"]',102,true,false,false,'',null,'100','https://multideportes-internacional-sac.tiendaes.com/?id=100'),
('de202026-1215-4001-8000-000000000101','Platillo plano','de202026-1215-4000-8000-000000000003',41.99,'ACCESORIO DEPORTIVO PARA ENTRENAMIENTO DE FUTBOL
CIRCUNFERENCIA DE 20cm
ARTICULO FABRICADO CON PVC (Policloruro de Vinilo)
*s/42 la docena','/images/694217498ffed_WhatsApp-Image-2025-12-16-at-1-52-16-PM-3--61b46a21.jpeg','["/images/694217498ffed_WhatsApp-Image-2025-12-16-at-1-52-16-PM-3--61b46a21.jpeg","/images/6942174990246_WhatsApp-Image-2025-12-16-at-9-33-45-PM-51c19b41.jpeg"]','','["Estándar"]',97,true,false,false,'',null,'101','https://multideportes-internacional-sac.tiendaes.com/?id=101'),
('de202026-1215-4001-8000-000000000102','Maquina giratoria','de202026-1215-4000-8000-000000000003',280,'Perfecto para entrenamiento de patadas','/images/6942187165090_WhatsApp-Image-2025-12-16-at-1-58-09-PM-3--d3539ba5.jpeg','["/images/6942187165090_WhatsApp-Image-2025-12-16-at-1-58-09-PM-3--d3539ba5.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'102','https://multideportes-internacional-sac.tiendaes.com/?id=102'),
('de202026-1215-4001-8000-000000000103','Platillos','de202026-1215-4000-8000-000000000003',30,'DOCENA DE PLATILLOS S/30 -20CM','/images/69421b096ba30_694219769649c_2975f5fa-210c-45ee-8187-796830c21b3a-9118bac3.jpg','["/images/69421b096ba30_694219769649c_2975f5fa-210c-45ee-8187-796830c21b3a-9118bac3.jpg","/images/69421b096bca1_6942197695bb2_87179a6f-e858-41a7-8ae2-bd8a9b2e9632-512b46e4.jpg","/images/6942197696283_WhatsApp-Image-2025-07-10-at-5-36-33-PM-7705acec.jpeg","/images/694219769649c_2975f5fa-210c-45ee-8187-796830c21b3a-7f167c64.jpg"]','','["Estándar"]',100,true,false,false,'',null,'103','https://multideportes-internacional-sac.tiendaes.com/?id=103'),
('de202026-1215-4001-8000-000000000104','12conos con hueco mas 6 varillas','de202026-1215-4000-8000-000000000003',95,'12 CONOS MAS 6 VARILLAS S/95 ','/images/69421bc45f021_WhatsApp-Image-2025-12-16-at-9-47-06-PM-d07732e8.jpeg','["/images/69421bc45f021_WhatsApp-Image-2025-12-16-at-9-47-06-PM-d07732e8.jpeg","/images/69421bc45f371_WhatsApp-Image-2025-12-16-at-9-49-31-PM-5abaab35.jpeg","/images/69421bc45f525_WhatsApp-Image-2024-12-05-at-7-59-07-PM-fd5f0031.jpeg","/images/69421bdfb53e4_WhatsApp-Image-2025-12-16-at-6-28-33-PM-2--85cbc488.jpeg"]','','["Estándar"]',97,true,false,false,'',null,'104','https://multideportes-internacional-sac.tiendaes.com/?id=104'),
('de202026-1215-4001-8000-000000000105','Conos de entrenamiento','de202026-1215-4000-8000-000000000003',34,'DOCENA 34 SOLES- COLORES VARIADOS SEGUN EL STOK
25CM DE ALTO ','/images/69421c794e37e_WhatsApp-Image-2025-12-12-at-3-13-39-PM-6411b813.jpeg','["/images/69421c794e37e_WhatsApp-Image-2025-12-12-at-3-13-39-PM-6411b813.jpeg","/images/69421c794e580_WhatsApp-Image-2025-02-03-at-6-07-32-PM-ac5f8377.jpeg","/images/69421c794e6b9_WhatsApp-Image-2025-02-03-at-6-07-32-PM-1--4a839ecf.jpeg"]','','["Estándar"]',100,true,true,false,'',null,'105','https://multideportes-internacional-sac.tiendaes.com/?id=105'),
('de202026-1215-4001-8000-000000000106','2 arcos 1.20*80','de202026-1215-4000-8000-000000000003',170,'CARACTERÍSTICAS
Tipo: mini arco de fútbol plegable

Material: varas de fibra y tela Oxford resistente

Color: naranja

Tamaño: largo 1.20 m x alto 80 cm x profundidad 80 cm

Incluye: 2 arcos 4 anclajes, manual y funda

Uso recomendado: entrenamientos y juegos recreativos para niños y jóvenes','/images/6942961cb2d85_WhatsApp-Image-2025-12-16-at-1-58-11-PM-1--f76ae8b5.jpeg','["/images/6942961cb2d85_WhatsApp-Image-2025-12-16-at-1-58-11-PM-1--f76ae8b5.jpeg"]','','["Estándar"]',96,true,false,false,'',null,'106','https://multideportes-internacional-sac.tiendaes.com/?id=106'),
('de202026-1215-4001-8000-000000000107','1 arco para entrenamiento','de202026-1215-4000-8000-000000000003',120,'RACTERÍSTICAS
Tipo: mini arco de fútbol plegable

Material: varas de fibra y tela Oxford resistente

Color: naranja

Tamaño: largo 1.20 m x alto 80 cm x profundidad 80 cm

Incluye: 1 arco, 4 anclajes, manual, funda y portabilizador

Uso recomendado: entrenamientos y juegos recreativos para niños y jóvenes','/images/694296ee0fa46_whatsapp-image-2025-07-24-at-80841-pm-3-8f32ad26.webp','["/images/694296ee0fa46_whatsapp-image-2025-07-24-at-80841-pm-3-8f32ad26.webp","/images/694296ee0fc7d_6942967a1f9b3_WhatsApp-Image-2025-12-16-at-1-58-11-PM-313b623f.jpg"]','','["Estándar"]',99,true,false,false,'',null,'107','https://multideportes-internacional-sac.tiendaes.com/?id=107'),
('de202026-1215-4001-8000-000000000108','Base con huecos multipropósito','de202026-1215-4000-8000-000000000003',19.99,'Material: ABS
Medida: 19.5cm diámetro
Base con múltiples huecos
Doble función para aro plano y aro circular
Llenado de agua en base
Precio por unidad S/20','/images/6942babfa5d9e_WhatsApp-Image-2025-12-16-at-1-52-16-PM-2--f2322b11.jpeg','["/images/6942babfa5d9e_WhatsApp-Image-2025-12-16-at-1-52-16-PM-2--f2322b11.jpeg","/images/6942babfa6141_WhatsApp-Image-2025-12-17-at-9-13-13-AM-7b074eed.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'108','https://multideportes-internacional-sac.tiendaes.com/?id=108'),
('de202026-1215-4001-8000-000000000109','Jugador barrera','de202026-1215-4000-8000-000000000003',230,'Para entrenamientos más eficaces, estas barreras defensivas son el equipamiento indispensable para simular las situaciones reales. Crean una barrera defensiva para la práctica de tiros libres y de jugadas a balón parado.

Peso 3kg.

Medidas: 173x50x3cm.

color :verde y amarillos','/images/69474a0947c23_WhatsApp-Image-2025-12-16-at-1-58-09-PM-2--915e1fd6.jpeg','["/images/69474a0947c23_WhatsApp-Image-2025-12-16-at-1-58-09-PM-2--915e1fd6.jpeg","/images/69474a0947ec8_WhatsApp-Image-2025-12-20-at-8-11-41-PM-f62af660.jpeg","/images/69474a0948216_WhatsApp-Image-2025-12-20-at-8-11-58-PM-fc600a9f.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'109','https://multideportes-internacional-sac.tiendaes.com/?id=109'),
('de202026-1215-4001-8000-000000000110','Carrito porta balon','de202026-1215-4000-8000-000000000003',250,'Material: aluminio + lona
Capacidad: 30 balones N4/5 y 18 balones N7
incluye :Bolso de transporte','/images/69474c142388c_WhatsApp-Image-2025-12-16-at-1-58-09-PM-1--51116a71.jpeg','["/images/69474c142388c_WhatsApp-Image-2025-12-16-at-1-58-09-PM-1--51116a71.jpeg","/images/69474c1423af4_WhatsApp-Image-2025-12-20-at-8-17-51-PM-143e22fa.jpeg"]','','["Estándar"]',102,true,false,false,'',null,'110','https://multideportes-internacional-sac.tiendaes.com/?id=110'),
('de202026-1215-4001-8000-000000000111','Paracaidas de entrenamiento','de202026-1215-4000-8000-000000000003',45,'El paracaídas de resistencia es un artículo especial para mejorar la velocidad y la fuerza de carrera, especialmente utilizado entrenamiento de alto rendimiento y se puede utilizar ampliamente en muchos deportes: atletismo, ciclismo, futbol, patinaje y otros.

Podrás mejorar el efecto del entrenamiento deportivo, aumentar el entrenamiento de resistencia y aumentar la potencia explosiva.','/images/69474deb1aa4b_WhatsApp-Image-2025-12-20-at-8-25-27-PM-b5d6f7d9.jpeg','["/images/69474deb1aa4b_WhatsApp-Image-2025-12-20-at-8-25-27-PM-b5d6f7d9.jpeg","/images/69474deb1ae86_WhatsApp-Image-2025-12-20-at-8-25-14-PM-45bf5bc6.jpeg","/images/69474deb1b053_WhatsApp-Image-2025-12-20-at-8-24-55-PM-ee961b6d.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'111','https://multideportes-internacional-sac.tiendaes.com/?id=111'),
('de202026-1215-4001-8000-000000000112','Aro poligonal','de202026-1215-4000-8000-000000000003',12.5,'cualquiera 15 soles cada uno
dos por 25 soles ','/images/69474fd478b0c_WhatsApp-Image-2025-07-10-at-5-23-45-PM-ed59e16e.jpeg','["/images/69474fd478b0c_WhatsApp-Image-2025-07-10-at-5-23-45-PM-ed59e16e.jpeg","/images/69474fd478ea6_WhatsApp-Image-2025-07-10-at-5-23-44-PM-3--4cc3234a.jpeg","/images/69474fd4790db_WhatsApp-Image-2025-07-10-at-5-23-44-PM-1--0117f00b.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'112','https://multideportes-internacional-sac.tiendaes.com/?id=112'),
('de202026-1215-4001-8000-000000000113','Sujetador de balon','de202026-1215-4000-8000-000000000003',40,'Ayuda a desarrollar un mejor control del balón y la capacidad de respuesta de este. Además de mejorar la coordinación y concentración.
Ideal para quienes buscan continuar sus entrenamientos desde casa. Apto para niños y adultos, cuenta con un cinturón ajustable para regular los tamaños de la cintura y tiene buena elastisidad.','/images/694753d6ce057_WhatsApp-Image-2025-12-20-at-8-48-53-PM-5bcea981.jpeg','["/images/694753d6ce057_WhatsApp-Image-2025-12-20-at-8-48-53-PM-5bcea981.jpeg","/images/694753d6ce249_WhatsApp-Image-2025-12-20-at-8-49-41-PM-0538267e.jpeg","/images/694753d6ce389_WhatsApp-Image-2025-12-20-at-8-47-30-PM-eeaaf493.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'113','https://multideportes-internacional-sac.tiendaes.com/?id=113'),
('de202026-1215-4001-8000-000000000114','Guantes de arquero con varilla','de202026-1215-4000-8000-000000000003',55,'Estos guantes se amoldan perfectamente a la mano gracias a la palma pre-formada combinada con un puño elástico. Sus ventajas adherencia Palma pre-formada de látex para ofrecer un mejor agarre del balon.

Excelente resistencia perfecto para los entrenamientos y partidos fulbito. (Grass  sintético ó Losa) 
Estos guantes se amoldan perfectamente a la mano gracias a la palma pre-formada.
Palma de látex de espesor mayor 3mm, absorbe con eficacia el impacto y antideslizante.

– Látex sintético pakistan
– CORTE FLAT.','/images/694759a8904f9_WhatsApp-Image-2025-12-20-at-9-20-29-PM-3--4dbb664e.jpeg','["/images/694759a8904f9_WhatsApp-Image-2025-12-20-at-9-20-29-PM-3--4dbb664e.jpeg","/images/694754afb2c69_WhatsApp-Image-2025-03-26-at-8-08-16-PM-3ac92c53.jpeg","/images/694754afb2dd8_WhatsApp-Image-2025-03-26-at-8-08-16-PM-1--4967d178.jpeg","/images/694754afb3882_WhatsApp-Image-2025-03-26-at-8-08-16-PM-2--80dc3f95.jpeg","/images/694754afb39e7_WhatsApp-Image-2025-03-26-at-8-08-15-PM-5a8a8139.jpeg","/images/694759a890883_694754afb2a2f_WhatsApp-Image-2025-03-26-at-8-08-16-PM-3--cb8b1e56.jpg"]','','["Estándar"]',100,true,true,false,'',null,'114','https://multideportes-internacional-sac.tiendaes.com/?id=114'),
('de202026-1215-4001-8000-000000000115','Aguja para inflar pelota','de202026-1215-4000-8000-000000000003',5,'3 por 12 soles ','/images/694755560c1b6_WhatsApp-Image-2023-06-27-at-10-34-35-PM-2--70648343.jpeg','["/images/694755560c1b6_WhatsApp-Image-2023-06-27-at-10-34-35-PM-2--70648343.jpeg","/images/694755560c3e4_WhatsApp-Image-2023-06-27-at-10-34-35-PM-bd54dd20.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'115','https://multideportes-internacional-sac.tiendaes.com/?id=115'),
('de202026-1215-4001-8000-000000000116','Medias antideslizantes','de202026-1215-4000-8000-000000000003',10,'cada par medias antideslizantes 15 soles
docena 120 soles talla standar adulto','/images/69475a207e90c_WhatsApp-Image-2025-12-20-at-9-20-30-PM-8c820a2b.jpeg','["/images/69475a207e90c_WhatsApp-Image-2025-12-20-at-9-20-30-PM-8c820a2b.jpeg","/images/69475a207ec61_WhatsApp-Image-2025-12-20-at-9-20-29-PM-2--a18a0a7b.jpeg","/images/69475a207f29f_WhatsApp-Image-2025-12-20-at-9-15-24-PM-2--96cdb932.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'116','https://multideportes-internacional-sac.tiendaes.com/?id=116'),
('de202026-1215-4001-8000-000000000117','Canilleras economicas','de202026-1215-4000-8000-000000000003',15,'cada par 15 soles 
por mayor 120 soles 
son nacionales diferentes colores talla standar adulto
tambien hay para los mas pequeños ','/images/69475a910b705_WhatsApp-Image-2025-12-20-at-9-15-23-PM-1--a7bdba09.jpeg','["/images/69475a910b705_WhatsApp-Image-2025-12-20-at-9-15-23-PM-1--a7bdba09.jpeg","/images/69475a910bd88_WhatsApp-Image-2025-12-20-at-9-20-29-PM-a9cbfc22.jpeg","/images/69475a910c383_WhatsApp-Image-2025-12-20-at-9-06-19-PM-1--dfea67e8.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'117','https://multideportes-internacional-sac.tiendaes.com/?id=117'),
('de202026-1215-4001-8000-000000000118','Rebotador de balon','de202026-1215-4000-8000-000000000003',199.99,' Ideal para escuelas y clubes.
– Pared de rebote para actividades en solitario que permite mejorar el rendimiento futbolístico.
– Montaje sencillo y rápido.
– Permite trabajar la reacción y la memoria muscular repetitiva.
– Puede utilizarse como reboteador de portero para fútbol, baloncesto, muro de rebote o entrenamiento de porteros.
– Marco pintado en polvo y red de alta resistencia (tubo con diámetro de 25 mm).
– La dificultad se puede ajustar aumentando la distancia al rebotador.
– Red sostenida por tensor de bolas elásticas.
– La inclinación de la pared/marco es ajustable.
– Mejora la precisión de los pases.
 Materiales de fabricación: metal (estructura) / poliéster (red).
– Diámetro del tubo: 25 mm.
– Dimensiones: 100 x 100 cm.
– Peso neto: 3.2 kg.','/images/69475b3a15f01_WhatsApp-Image-2025-12-20-at-9-15-24-PM-3--8be2eba8.jpeg','["/images/69475b3a15f01_WhatsApp-Image-2025-12-20-at-9-15-24-PM-3--8be2eba8.jpeg","/images/69475b3a160f8_WhatsApp-Image-2025-12-20-at-9-26-15-PM-baf7c2e8.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'118','https://multideportes-internacional-sac.tiendaes.com/?id=118'),
('de202026-1215-4001-8000-000000000119','Escalera de tela 10 pasos','de202026-1215-4000-8000-000000000003',30,'escalera de tela 10 pasos económica 
vienen colores surtidos ','/images/69475bd49bdaa_WhatsApp-Image-2025-12-20-at-9-15-24-PM-1--414ba293.jpeg','["/images/69475bd49bdaa_WhatsApp-Image-2025-12-20-at-9-15-24-PM-1--414ba293.jpeg","/images/69475bd49c118_WhatsApp-Image-2025-12-20-at-9-30-22-PM-0a0b50be.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'119','https://multideportes-internacional-sac.tiendaes.com/?id=119'),
('de202026-1215-4001-8000-000000000120','Escalera de agilidad pvc','de202026-1215-4000-8000-000000000003',45,' Escalera para ejercicios de coordinación y aeróbicos para complementar tu rutina de ejercicios, ideal para dar mayor intensidad a los trabajos que te ponen en forma, y está hecha para deportes como crossfit, fútbol, béisbol, por solo mencionar algunos.4 metros de largo regletas de pvc .','/images/6947686c90897_WhatsApp-Image-2025-12-20-at-9-15-24-PM-91d3af0b.jpeg','["/images/6947686c90897_WhatsApp-Image-2025-12-20-at-9-15-24-PM-91d3af0b.jpeg","/images/6947686c90d51_WhatsApp-Image-2025-12-20-at-9-32-20-PM-9a9659f6.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'120','https://multideportes-internacional-sac.tiendaes.com/?id=120'),
('de202026-1215-4001-8000-000000000121','Dos conos mas 3 varillas con hueco','de202026-1215-4000-8000-000000000003',50,'set conos multinivel dos conos +3 regletas con hueco','/images/694768fbdc630_WhatsApp-Image-2025-12-20-at-9-15-23-PM-2--528dc2f2.jpeg','["/images/694768fbdc630_WhatsApp-Image-2025-12-20-at-9-15-23-PM-2--528dc2f2.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'121','https://multideportes-internacional-sac.tiendaes.com/?id=121'),
('de202026-1215-4001-8000-000000000122','Cinta de capitan','de202026-1215-4000-8000-000000000003',10,'BRAZALETE DOS MODELOS :
CAPITAN -10 soles con elastico atras
CON LETRA C -15 soles con pega velcro','/images/6a0527ebb5114_WhatsApp-Image-2026-05-13-at-8-38-53-PM-c4ed8ac2.jpeg','["/images/6a0527ebb5114_WhatsApp-Image-2026-05-13-at-8-38-53-PM-c4ed8ac2.jpeg","/images/6947698907c82_WhatsApp-Image-2025-12-20-at-9-15-22-PM-2--c0bb4013.jpeg","/images/6a0527ebb5356_6947698907926_WhatsApp-Image-2025-12-20-at-9-15-22-PM-1--11cac7cb.jpg","/images/6a0527ebb55ce_WhatsApp-Image-2026-05-13-at-8-39-14-PM-1dcf27d2.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'122','https://multideportes-internacional-sac.tiendaes.com/?id=122'),
('de202026-1215-4001-8000-000000000123','Pelotas economicas','de202026-1215-4000-8000-000000000003',30,'Mayor control en cada toque, durabilidad para sesiones intensas y una forma que se mantiene estable durante el juego. Con la Pelota De Fútbol Cuero Pvc Foam vulcanizado Showgol, mejorarás tu habilidad y disfrutarás cada partido.SOLO los modelos de las imagenes','/images/69476b049b96d_7e8d05cc-bd0a-499f-8136-0e0346d4baec-d3154e9d.jpg','["/images/69476b049b96d_7e8d05cc-bd0a-499f-8136-0e0346d4baec-d3154e9d.jpg","/images/69476b049bb54_WhatsApp-Image-2025-12-20-at-9-15-21-PM-3--7d6069ab.jpeg","/images/69476b049c82a_WhatsApp-Image-2025-12-20-at-9-15-21-PM-2--984422e5.jpeg","/images/69476b049caaa_WhatsApp-Image-2025-12-20-at-9-15-21-PM-1--d63c9df1.jpeg","/images/69476b049cc9a_WhatsApp-Image-2025-12-20-at-9-15-21-PM-63777f1b.jpeg","/images/69476b049d267_afe140fe-1761-4d21-9548-5c30db2c3bde-e9752290.jpg"]','','["Estándar"]',99,true,false,false,'',null,'123','https://multideportes-internacional-sac.tiendaes.com/?id=123'),
('de202026-1215-4001-8000-000000000124','Tablero para cambios manual','de202026-1215-4000-8000-000000000003',120,'TABLERO MANUAL DE SUSTITUCIÓN DE JUGADORES – 4 DÍGITOS
El tablero manual de sustitución de jugadores es rápido, fácil y cómodo de usar. permite la creación rápida de números de formato digital girando las piezas numéricas que están bien unidas por un fuerte cordón elástico. Puede crear cualquier número de 00 a 99 en cuestión de segundos

Medidas: 84 cm. x 38 cm.','/images/69476cae48bff_WhatsApp-Image-2025-12-20-at-10-38-37-PM-786353e2.jpeg','["/images/69476cae48bff_WhatsApp-Image-2025-12-20-at-10-38-37-PM-786353e2.jpeg","/images/69476cae48ded_WhatsApp-Image-2025-12-20-at-9-10-47-PM-2--7393871d.jpeg","/images/69476cae49f8c_5280f60c-0264-44af-a589-aa41cd953707-8bf22fad.jpg"]','','["Estándar"]',97,true,false,false,'',null,'124','https://multideportes-internacional-sac.tiendaes.com/?id=124'),
('de202026-1215-4001-8000-000000000125','Aros planos','de202026-1215-4000-8000-000000000003',2.5,'AROS DEPORTIVOS : 
de 20 cm-30 docena 
30cm-40docena
40cm-50 docena
50cm-60docena
60cm-70 docena  ','/images/69476e786d800_WhatsApp-Image-2025-07-02-at-8-36-50-PM-b24a8719.jpeg','["/images/69476e786d800_WhatsApp-Image-2025-07-02-at-8-36-50-PM-b24a8719.jpeg","/images/69476e786da20_WhatsApp-Image-2025-12-20-at-10-45-33-PM-e30e4d40.jpeg","/images/69476e786ead7_WhatsApp-Image-2025-12-20-at-10-46-36-PM-b2a8520c.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'125','https://multideportes-internacional-sac.tiendaes.com/?id=125'),
('de202026-1215-4001-8000-000000000126','Canilleras importadas','de202026-1215-4000-8000-000000000003',20,'canilleras importadas de pvc colores variados talla standar 
','/images/69476ecabd0e8_WhatsApp-Image-2025-12-20-at-9-10-47-PM-404fc659.jpeg','["/images/69476ecabd0e8_WhatsApp-Image-2025-12-20-at-9-10-47-PM-404fc659.jpeg","/images/69476ecabd326_WhatsApp-Image-2025-12-20-at-9-10-46-PM-3--b056e857.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'126','https://multideportes-internacional-sac.tiendaes.com/?id=126'),
('de202026-1215-4001-8000-000000000127','Porteria de futbol para punteria','de202026-1215-4000-8000-000000000003',85,'Diseño plegable y peso ligero, se puede llevar fácilmente a cualquier lugar, te ayuda a tener un agradable fin de semana con tus hijos en cualquier momento y en cualquier lugar.
Desarrollar habilidades de coordinación de manos y pies de los niños, propicias para interesarse en el deporte del fútbol, mientras promueve la relación entre e hijos.
Con cinturón tela humanizado, envuelve íntimamente el borde, proporcionando una gran protección mientras juegas.
Hecho de tela Oxford de y rejilla grande, red resistente al desgaste, resistente, duradero para uso a largo plazo, fácil de limpiar.','/images/6a0526eda9c7b_244de758-486a-4059-bb36-ac8ae5ffe46f-73c6eb96.jpg','["/images/6a0526eda9c7b_244de758-486a-4059-bb36-ac8ae5ffe46f-73c6eb96.jpg","/images/69477003c2d24_WhatsApp-Image-2025-12-20-at-9-10-46-PM-1--f96f07b3.jpeg","/images/69477003c3094_WhatsApp-Image-2025-12-20-at-10-52-58-PM-9cc67d9c.jpeg","/images/6a0526eda9fe8_ec3274ef-def2-43dc-819a-e49e709bd9c9-2b75ce27.jpg","/images/6a0526edaa158_WhatsApp-Image-2026-05-13-at-8-34-39-PM-1--73fde288.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'127','https://multideportes-internacional-sac.tiendaes.com/?id=127'),
('de202026-1215-4001-8000-000000000128','Tarjeta de arbitro mas silbato','de202026-1215-4000-8000-000000000003',25,'SILBATO DE METAL MAS DOS TARJETAS 25 SOLES
SILBATO PVC MAS TRARJETAS -30 SOLES 
SILBATO FOX 40 MAS TARJETAS -35 SOLES
SILBATO DE METAL MAS DOS TARJETAS CON ESTUCHE Y LAPIZ -40 SOLES','/images/695332701594d_ee577168-7a8e-4768-93ae-caeb112c84ee-84abe662.jpg','["/images/695332701594d_ee577168-7a8e-4768-93ae-caeb112c84ee-84abe662.jpg","/images/6953327015c55_bc5ef035-5c4e-4c1b-b390-2ac76a913eed-74f3cefc.jpg","/images/6953327015f46_WhatsApp-Image-2025-12-16-at-8-27-51-PM-7bd6ea40.jpeg","/images/6953327016199_WhatsApp-Image-2025-06-05-at-5-49-13-PM-aea68ecc.jpeg","/images/6953327016b5b_WhatsApp-Image-2025-06-05-at-5-49-13-PM-1--f0a6f763.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'128','https://multideportes-internacional-sac.tiendaes.com/?id=128'),
('de202026-1215-4001-8000-000000000129','1 base +1 varilla','de202026-1215-4000-8000-000000000003',25,'SON DE PVC EL JUEGO UN PALO MAS LA ESFERA DE BASE','/images/6953332945eec_WhatsApp-Image-2025-06-17-at-10-17-34-PM-d0fbe307.jpeg','["/images/6953332945eec_WhatsApp-Image-2025-06-17-at-10-17-34-PM-d0fbe307.jpeg","/images/69533329461c2_WhatsApp-Image-2025-06-17-at-10-18-09-PM-d468cda5.jpeg"]','','["Estándar"]',95,true,false,false,'',null,'129','https://multideportes-internacional-sac.tiendaes.com/?id=129'),
('de202026-1215-4001-8000-000000000130','Saco de box mas guantes','de202026-1215-4000-8000-000000000004',60,'SACO DE 55 CM DE ALTO MAS DOS GUANTES -PARA NIÑOS DE HASTA 10 AÑOS ','/images/695337612afd1_WhatsApp-Image-2025-12-29-at-9-18-12-PM-3e9d4fb4.jpeg','["/images/695337612afd1_WhatsApp-Image-2025-12-29-at-9-18-12-PM-3e9d4fb4.jpeg","/images/695337612b1fd_WhatsApp-Image-2025-12-29-at-9-18-31-PM-109e6c6e.jpeg","/images/695337612b350_WhatsApp-Image-2025-12-29-at-9-19-13-PM-103f2373.jpeg","/images/695337612b470_WhatsApp-Image-2025-12-29-at-9-13-37-PM-2--95b50069.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'130','https://multideportes-internacional-sac.tiendaes.com/?id=130'),
('de202026-1215-4001-8000-000000000131','Tablero canasta de basket mas pelota','de202026-1215-4000-8000-000000000004',100,'tablero 60 *43 cm mas pelota de goma ','/images/695338318fc95_WhatsApp-Image-2025-12-29-at-9-13-37-PM-1--b941c07e.jpeg','["/images/695338318fc95_WhatsApp-Image-2025-12-29-at-9-13-37-PM-1--b941c07e.jpeg","/images/69533831900b9_WhatsApp-Image-2025-12-29-at-9-13-34-PM-2--ab78220d.jpeg","/images/695338319049a_WhatsApp-Image-2025-12-29-at-9-13-33-PM-1--1a3e7285.jpeg"]','','["Estándar"]',100,true,true,false,'',null,'131','https://multideportes-internacional-sac.tiendaes.com/?id=131'),
('de202026-1215-4001-8000-000000000132','Set de beisbol niños','de202026-1215-4000-8000-000000000004',70,'bate 64cm madera+pelota+ guante para niños -70soles
bate aluminio64cm+pelots+guante para niños-80 soles

','/images/69533928a0754_WhatsApp-Image-2025-12-29-at-9-13-34-PM-1--38dc787f.jpeg','["/images/69533928a0754_WhatsApp-Image-2025-12-29-at-9-13-34-PM-1--38dc787f.jpeg","/images/69533928a09cf_WhatsApp-Image-2025-12-29-at-9-13-37-PM-7e079e69.jpeg","/images/69533928a12ea_WhatsApp-Image-2025-12-29-at-9-13-37-PM-3--6d85db5f.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'132','https://multideportes-internacional-sac.tiendaes.com/?id=132'),
('de202026-1215-4001-8000-000000000133','Guantes de arquero importado','de202026-1215-4000-8000-000000000004',40,'guantes para niños ','/images/695339577418d_WhatsApp-Image-2025-12-29-at-9-13-36-PM-7--ae41ceb9.jpeg','["/images/695339577418d_WhatsApp-Image-2025-12-29-at-9-13-36-PM-7--ae41ceb9.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'133','https://multideportes-internacional-sac.tiendaes.com/?id=133'),
('de202026-1215-4001-8000-000000000134','Jugetes por ciento','de202026-1215-4000-8000-000000000004',3,'ciento 300 soles 
docena 60 soles no vendo por unidad solo por mayor.
 son juguetes economicos pequeños para donaciones ,piñatas, sorpresas, etc.','/images/69533a01a07cb_WhatsApp-Image-2025-12-29-at-9-13-36-PM-6--496cadcd.jpeg','["/images/69533a01a07cb_WhatsApp-Image-2025-12-29-at-9-13-36-PM-6--496cadcd.jpeg","/images/69533a01a0b54_WhatsApp-Image-2025-12-29-at-9-13-36-PM-1--150eef29.jpeg","/images/69533a01a0d78_WhatsApp-Image-2025-12-29-at-9-13-36-PM-e05ff872.jpeg","/images/69533a01a0fb4_WhatsApp-Image-2025-12-29-at-9-13-35-PM-1--e49252eb.jpeg","/images/69533a01a177e_WhatsApp-Image-2025-12-29-at-9-13-35-PM-3--2fe96009.jpeg"]','','["Estándar"]',101,true,false,false,'',null,'134','https://multideportes-internacional-sac.tiendaes.com/?id=134'),
('de202026-1215-4001-8000-000000000135','Bodyboard tabla playera','de202026-1215-4000-8000-000000000001',60,'tabla playera con diseño ','/images/69533bfb6e36b_WhatsApp-Image-2025-12-29-at-9-36-50-PM-e33fd224.jpeg','["/images/69533bfb6e36b_WhatsApp-Image-2025-12-29-at-9-36-50-PM-e33fd224.jpeg","/images/69533bfb6e577_WhatsApp-Image-2025-12-29-at-9-38-45-PM-fc63f65c.jpeg","/images/69533bfb6eef8_WhatsApp-Image-2025-12-29-at-9-13-36-PM-4--8efd4c44.jpeg","/images/69533bfb6f0a4_WhatsApp-Image-2025-12-29-at-9-13-36-PM-5--bb280098.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'135','https://multideportes-internacional-sac.tiendaes.com/?id=135'),
('de202026-1215-4001-8000-000000000136','Juegos de ajedrez','de202026-1215-4000-8000-000000000004',70,'diferentes modelos ','/images/69533c9348242_WhatsApp-Image-2025-12-29-at-9-13-36-PM-3--38664733.jpeg','["/images/69533c9348242_WhatsApp-Image-2025-12-29-at-9-13-36-PM-3--38664733.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'136','https://multideportes-internacional-sac.tiendaes.com/?id=136'),
('de202026-1215-4001-8000-000000000137','Set de tenis niños','de202026-1215-4000-8000-000000000004',40,'dos raquetas una pelota una funda raqueta mide 53 cm de largo','/images/6a07db0b99c9a_WhatsApp-Image-2026-05-15-at-9-48-11-PM_opt-238dec30.webp','["/images/6a07db0b99c9a_WhatsApp-Image-2026-05-15-at-9-48-11-PM_opt-238dec30.webp","/images/69533d1c44e91_WhatsApp-Image-2025-12-29-at-9-13-34-PM-b686d293.jpeg","/images/69533d1c45045_WhatsApp-Image-2025-12-29-at-9-13-33-PM-2--0d2ad81b.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'137','https://multideportes-internacional-sac.tiendaes.com/?id=137'),
('de202026-1215-4001-8000-000000000138','Hula hula','de202026-1215-4000-8000-000000000004',20,'Se trata de un juego con un aro que gira alrededor de la cintura y otros habilidades, que puede ser divertido y beneficioso para la salud. En este artículo profundizaremos en la historia del hula hoop, sus beneficios físicos y emocionales, el juego tradicional del ula ula y otros juegos similares, juegos de hula hoop para niños(as)','/images/69533e102526a_WhatsApp-Image-2025-12-29-at-9-47-18-PM-29f5e130.jpeg','["/images/69533e102526a_WhatsApp-Image-2025-12-29-at-9-47-18-PM-29f5e130.jpeg","/images/69533e1025454_WhatsApp-Image-2025-12-29-at-9-13-36-PM-2--575a0c5c.jpeg"]','','["Estándar"]',102,true,false,false,'',null,'138','https://multideportes-internacional-sac.tiendaes.com/?id=138'),
('de202026-1215-4001-8000-000000000139','Bloques psicomotrocidad','de202026-1215-4000-8000-000000000004',10,'Estimula la creatividad y la imaginación.   Fomenta la observación y la concentración.   Desarrolla la motricidad y la coordinación.   Favorece la percepción sensorial.   Permite a los más pequeños explorar y manipular las piezas para crear estructuras.
Desarrolla la paciencia, la precisión y las habilidades de resolución de problemas.
120soles la docena','/images/69533f98d99ed_WhatsApp-Image-2025-12-16-at-9-26-00-PM-c023195d.jpeg','["/images/69533f98d99ed_WhatsApp-Image-2025-12-16-at-9-26-00-PM-c023195d.jpeg","/images/69533f98d9bdf_WhatsApp-Image-2025-12-16-at-1-58-07-PM-c61f8a83.jpeg","/images/69533f98d9efa_WhatsApp-Image-2025-12-11-at-5-42-08-PM-e6cd32c5.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'139','https://multideportes-internacional-sac.tiendaes.com/?id=139'),
('de202026-1215-4001-8000-000000000140','Pelotas pequeñas n3','de202026-1215-4000-8000-000000000004',35,'pelotas para los mas pequeños basket y futbol numero 3','/images/695340b2d56ea_WhatsApp-Image-2025-12-29-at-9-59-14-PM-b4da1875.jpeg','["/images/695340b2d56ea_WhatsApp-Image-2025-12-29-at-9-59-14-PM-b4da1875.jpeg","/images/695340b2d5a21_WhatsApp-Image-2025-12-29-at-10-01-12-PM-db0539c5.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'140','https://multideportes-internacional-sac.tiendaes.com/?id=140'),
('de202026-1215-4001-8000-000000000141','Protector bucal mas venda','de202026-1215-4000-8000-000000000005',35,'-protector bucal 20 soles
-venda de 3 metros 20 soles
*los dos por 35 soles ','/images/695341e10ea72_WhatsApp-Image-2025-02-02-at-4-10-48-PM-4--edb34558.jpeg','["/images/695341e10ea72_WhatsApp-Image-2025-02-02-at-4-10-48-PM-4--edb34558.jpeg","/images/695341e10ee09_WhatsApp-Image-2024-07-16-at-4-52-19-PM-1--c7e997ec.jpeg","/images/695341e10f021_WhatsApp-Image-2025-02-02-at-4-10-48-PM-5--a10c4895.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'141','https://multideportes-internacional-sac.tiendaes.com/?id=141'),
('de202026-1215-4001-8000-000000000142','Guantes de boxeo nacional','de202026-1215-4000-8000-000000000005',35,'PAR DE GUANTES CUERINA  ECONOMICOS (UNO PARA CADA MANO) PREGUNTAR POR COLORES DISPONIBLES .
-TAMAÑO STANDAR ADULTO
-TAMBIEN TENEMOS PARA NIÑOS ','/images/6966e83da3610_WhatsApp-Image-2026-01-13-at-6-59-43-PM-5--c38e28cb.jpeg','["/images/6966e83da3610_WhatsApp-Image-2026-01-13-at-6-59-43-PM-5--c38e28cb.jpeg","/images/6966e83da38cf_WhatsApp-Image-2026-01-13-at-6-59-41-PM-3--27f5714c.jpeg","/images/6966e83da3b73_WhatsApp-Image-2026-01-13-at-7-13-05-PM-9759186e.jpeg","/images/6966e83da4475_7fee3080-edc8-4835-ae6d-f57a87e1af44-76edc54f.jpg"]','','["ADULTOS Y NIÑOS"]',100,true,true,false,'',null,'142','https://multideportes-internacional-sac.tiendaes.com/?id=142'),
('de202026-1215-4001-8000-000000000143','Paleta objetivo patadas','de202026-1215-4000-8000-000000000005',55,'El objetivo de las patadas en el taekwondo es no solo atacar al oponente, sino también canalizar la energía del practicante para causar un impacto potente y rápido. Estas patadas son fundamentales para la defensa y el ataque, y requieren una combinación de fuerza, flexibilidad y habilidad. La correcta ejecución de las patadas es esencial para su efectividad y seguridad, y se debe practicar constantemente para mejorar la potencia y precisión de estas habilidades.
','/images/6966ea1fdd618_2d0d00d3-ebcb-4754-8a91-6a9a13414af9-ee20d994.webp','["/images/6966ea1fdd618_2d0d00d3-ebcb-4754-8a91-6a9a13414af9-ee20d994.webp","/images/6966ea1fdd832_3ded9ece-9bdf-4699-b8e4-4f9788bae930-284e1f3312451059d589b45052f91-e51ec090.webp","/images/6966ea1fdddba_06f6d8bc-e689-4656-aa69-75770fcba399-7808d840.jpg"]','','["Estándar"]',100,true,false,false,'',null,'143','https://multideportes-internacional-sac.tiendaes.com/?id=143'),
('de202026-1215-4001-8000-000000000144','Cabezal de proteccion','de202026-1215-4000-8000-000000000005',65,'CASCO PROTECTOR PARA KARATE,TAEKWONDO ,ETC.','/images/6966eb4d95b03_WhatsApp-Image-2025-12-29-at-10-09-44-PM-32cb3d31.jpeg','["/images/6966eb4d95b03_WhatsApp-Image-2025-12-29-at-10-09-44-PM-32cb3d31.jpeg","/images/6966eb4d95d80_OIP-dde19d07.webp"]','','["STANDAR"]',99,true,false,false,'',null,'144','https://multideportes-internacional-sac.tiendaes.com/?id=144'),
('de202026-1215-4001-8000-000000000145','El par de objetivo curvo patadas','de202026-1215-4000-8000-000000000005',120,'PARA ENTRENAMIENTO KARATE,MUAY THAI ,ETC','/images/6966ec81d56aa_85421e22-0617-4e9b-9bd8-6ebdc5103449-9829fd55.jpg','["/images/6966ec81d56aa_85421e22-0617-4e9b-9bd8-6ebdc5103449-9829fd55.jpg"]','','["Estándar"]',100,true,false,false,'',null,'145','https://multideportes-internacional-sac.tiendaes.com/?id=145'),
('de202026-1215-4001-8000-000000000146','Saco de box con parante','de202026-1215-4000-8000-000000000005',300,'Nuestro saco de boxeo importado con base cuenta con diseño profesional y es fácil de desarmar y guardar.
Con 180cm de altura lo hace ideal para varios deportes, adultos y niños que deseen mejorar : fuerza, velocidad, coordinación y sobretodo una mejor calidad de vida.
Ideal para varios deportes de combate como boxeo inglés, MMA, kick boxing y otros. La base se puede rellenar con agua o arena para gran estabilidad y es apta para cualquier tipo de piso.

Entrenar a nivel profesional es posible, sube el nivel a tus rutinas en casa o gimnasio con este gran producto disponible en la mejor calidad','/images/6966ed4f6a3af_WhatsApp-Image-2025-12-29-at-10-13-54-PM-2--91f28dc3.jpeg','["/images/6966ed4f6a3af_WhatsApp-Image-2025-12-29-at-10-13-54-PM-2--91f28dc3.jpeg","/images/6966ed4f6a7e1_WhatsApp-Image-2026-01-13-at-6-59-42-PM-1--05dc1d48.jpeg","/images/6966ed4f6aa5c_WhatsApp-Image-2026-01-13-at-6-59-42-PM-4--9c3fc4a4.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'146','https://multideportes-internacional-sac.tiendaes.com/?id=146'),
('de202026-1215-4001-8000-000000000147','Saco de box mas cadena guantes y rak','de202026-1215-4000-8000-000000000005',200,'*SACO BOXEO CUERO CALCIO 1.20-90SOLES 
*CADENA -30SOLES
*RAK DE PARED-50 SOLES 
*GUANTES -40 SOLES 
TODO POR 200 SOLES ','/images/6966ee811b67f_OIP-4cab85ba.webp','["/images/6966ee811b67f_OIP-4cab85ba.webp","/images/6966ee811b8c7_WhatsApp-Image-2025-12-29-at-10-13-54-PM-d1e295b4.jpeg","/images/6966ee811bb51_WhatsApp-Image-2026-01-13-at-6-59-41-PM-1--0bb52c92.jpeg","/images/6966ee811bcea_WhatsApp-Image-2025-12-29-at-10-13-54-PM-1--fddb0e74.jpeg","/images/6966ee811c039_WhatsApp-Image-2026-01-13-at-6-59-40-PM-3--a83e7d53.jpeg","/images/6966ee811c213_WhatsApp-Image-2026-01-13-at-6-59-43-PM-5--3598c8a4.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'147','https://multideportes-internacional-sac.tiendaes.com/?id=147'),
('de202026-1215-4001-8000-000000000148','Guantes importados','de202026-1215-4000-8000-000000000005',65,'GUANTES DE PU CUERO IMPORTADOS 8-10-12-14 ONZAS
PREGUNTAR POR COLORES DISPONIBLES','/images/6966f1c7df65b_WhatsApp-Image-2026-01-13-at-6-59-43-PM-1--d4642388.jpeg','["/images/6966f1c7df65b_WhatsApp-Image-2026-01-13-at-6-59-43-PM-1--d4642388.jpeg","/images/6966f1c7dfa8f_WhatsApp-Image-2026-01-13-at-6-59-40-PM-1--e942a4e3.jpeg","/images/6966f20282a8c_WhatsApp-Image-2026-01-13-at-6-59-42-PM-2--8b7c13a1.jpeg","/images/6966f20282cc8_WhatsApp-Image-2026-01-13-at-6-59-41-PM-6--9f9390b3.jpeg"]','','["Estándar"]',98,true,true,false,'',null,'148','https://multideportes-internacional-sac.tiendaes.com/?id=148'),
('de202026-1215-4001-8000-000000000149','Rak multifuncional para saco y ejercicios','de202026-1215-4000-8000-000000000005',120,'Máquina de fitness multifuncional: la barra de dominadas y inmersión de montaje en pared puede soportar muchos tipos de ejercicios deportivos como dominadas, barbillas, estación de inmersión, levantamientos de piernas y boxeo. Perfecto para ejercitar tus espaldas, hombros, pecho, brazos, tríceps, bíceps, lats, y la parte delantera de tus abdominales.','/images/6966fb4eb6a12_867124b2-1613-4093-b8bd-098efe31422f-cd035809.webp','["/images/6966fb4eb6a12_867124b2-1613-4093-b8bd-098efe31422f-cd035809.webp","/images/6966fb4eb6ca3_6966f5374f531_WhatsApp-Image-2026-01-13-at-6-59-41-PM-2--93737776.jpg","/images/6966f5374f89e_632e392fc0baf_d_nq_np_700328-mlm50947419636_072022-ojpg-cf7db85e.jpg","/images/6966f53750386_632e3927bfb76_d_nq_np_600553-mlm50947374868_072022-ojpg-f77f8a32.jpg"]','','["Estándar"]',99,true,false,false,'',null,'149','https://multideportes-internacional-sac.tiendaes.com/?id=149'),
('de202026-1215-4001-8000-000000000150','Estacion multifuncional de boxeo','de202026-1215-4000-8000-000000000005',350,'Con esta espectacular estación Estacion de boxeo Multifuncional podrás mejorar tu velocidad de golpes y agilizar tus reacciones y bloqueos. Es un elemento Ideal para entrenamientos de Box, MMA, UFC y artes marciales en general. Con esta estacion podrás entrenar de la mejor forma tus reflejos, bloqueos, golpes de piernas y puños y mucho más. Su base solida permite una gran estabilidad para soportar todos los golpes y movimientos simultáneos','/images/6966f715de407_9191df3b-b86d-4420-91c0-59b897014d8b-07b38c4d.jpg','["/images/6966f715de407_9191df3b-b86d-4420-91c0-59b897014d8b-07b38c4d.jpg","/images/6966f715de62b_arc-5057_2-ac3da19e-9db5-4106-be31-f19cdd95a2c7_1200x-1b28c093.webp","/images/6966f715de8ed_WhatsApp-Image-2026-01-13-at-8-47-01-PM-d6c804ed.jpeg","/images/6966f715dea95_6a31cb45-1e78-419f-9658-e86a22c09020-fa24fd8e.jpg"]','','["Estándar"]',99,true,false,false,'',null,'150','https://multideportes-internacional-sac.tiendaes.com/?id=150'),
('de202026-1215-4001-8000-000000000151','Set de equipamiento taekondo','de202026-1215-4000-8000-000000000005',320,'SET COMPLETO PARA NIÑOS Y TAMBIEN JUVENIL','/images/6966f98934e7c_WhatsApp-Image-2026-01-13-at-6-59-42-PM-5--9db9325b.jpeg','["/images/6966f98934e7c_WhatsApp-Image-2026-01-13-at-6-59-42-PM-5--9db9325b.jpeg","/images/6966f989350d3_WhatsApp-Image-2026-01-13-at-6-59-43-PM-22ddf264.jpeg","/images/6966f989352a4_OIP-165ce2f1.webp","/images/6966f989353c3_OIP-ef8d1724.webp"]','','["Estándar"]',100,true,false,false,'',null,'151','https://multideportes-internacional-sac.tiendaes.com/?id=151'),
('de202026-1215-4001-8000-000000000152','Peras locas','de202026-1215-4000-8000-000000000005',30,'PERA LOCA NACIONAL CON GANCHO ARRIBA -30SOLES 
PERA LOCA CON CUERDA A LOS LADOS -35 SOLES 
PERA LOCA IMPORTADA CON CUERDAS -50SOLES ','/images/6966fa7f78837_OIP-d50845b1.webp','["/images/6966fa7f78837_OIP-d50845b1.webp","/images/6966fa7f78a0f_download-83a1f923.webp","/images/6966fa7f7947b_86f6a9bb-b48e-4cc0-8867-03e72da0f6b9-5c621a10.webp","/images/6966fa7f795c1_95e86654-62d3-4012-9382-cb61f7373af0-44987433.webp"]','','["Estándar"]',100,true,false,false,'',null,'152','https://multideportes-internacional-sac.tiendaes.com/?id=152'),
('de202026-1215-4001-8000-000000000153','Porfiado para boxeo','de202026-1215-4000-8000-000000000004',35,'Prepárate para la acción con nuestros emocionantes boxeadores y luchadores inflables! Diseñados para ofrecer una experiencia interactiva y vibrante, estos inflables capturan la energía y el dinamismo de los combates deportivos. Especialmente para eventos y actividades al aire libre, proporcionando diversión y entretenimiento a todas las edades. Su fácil inflado y desinflado permite una configuración rápida y un almacenamiento sin complicaciones. Perfectos para fiestas temáticas, competiciones amistosas o actividades recreativas, nuestros boxeadores y luchadores inflables harán que tu evento sea inolvidable.','/images/6966fb0e6cd34_WhatsApp-Image-2026-01-13-at-7-06-48-PM-6ecfb4b4.jpeg','["/images/6966fb0e6cd34_WhatsApp-Image-2026-01-13-at-7-06-48-PM-6ecfb4b4.jpeg","/images/6966fb0e6d22a_download-59caf449.webp"]','','["Estándar"]',101,true,false,false,'',null,'153','https://multideportes-internacional-sac.tiendaes.com/?id=153'),
('de202026-1215-4001-8000-000000000154','Shor licra','de202026-1215-4000-8000-000000000006',40,'SHOR LICRA PRETINA ANCHA ,LICRA COLOR NEGRO TALLAS S,M,L TALLAS EXACTAS','/images/696851b7b8caf_OIP-721492b0.webp','["/images/696851b7b8caf_OIP-721492b0.webp","/images/696851b7b8e68_WhatsApp-Image-2026-01-14-at-9-22-30-PM-8f1bc24e.jpeg","/images/696851b7b8fb7_WhatsApp-Image-2026-01-14-at-9-22-32-PM-3--3b52ba1b.jpeg","/images/696851b7b90f7_991e3b52-c9c1-434e-b784-4f878e7c8987-04050f6f.webp","/images/696851b7b924f_WhatsApp-Image-2026-01-14-at-9-22-35-PM-1--c13241dc.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'154','https://multideportes-internacional-sac.tiendaes.com/?id=154'),
('de202026-1215-4001-8000-000000000155','Rodillera con gel','de202026-1215-4000-8000-000000000006',40,'Las rodilleras de la marca Depormax son la solución ideal para quienes buscan seguridad y comodidad en sus entrenamientos. Gracias a su innovador relleno de silicona, estas rodilleras ofrecen una amortiguación excepcional que se adapta a cada movimiento.


Forma : Anatomica
Marca: Depormax
Material: Algodón / Elástico / Silicona','/images/6968529b8479b_a6897de8-7904-4d4c-a63f-858f4ea0bb48-966526e1.webp','["/images/6968529b8479b_a6897de8-7904-4d4c-a63f-858f4ea0bb48-966526e1.webp","/images/6968529b849a2_download-4ddb910d.webp","/images/6968529b84ada_OIP-09120988.webp"]','','["s m l"]',99,true,false,false,'',null,'155','https://multideportes-internacional-sac.tiendaes.com/?id=155'),
('de202026-1215-4001-8000-000000000156','Protector para dedos','de202026-1215-4000-8000-000000000006',25,'Protección de dedos: El paquete viene con 10 fundas negras para dedos, que son suficientes para satisfacer tus necesidades diarias de reemplazo. Protege tus dedos de la irritación, la presión y la fricción. Material: La férula para el pulgar está hecha de materiales compuestos de alta calidad (nailon, spandex y seda de gelatina), transpirable y extremadamente flexible. Los protectores para dedos son los mejores para proteger los dedos durante el ejercicio físico o el trabajo diario. Alivio del dolor: Se utiliza como soporte elástico para los dedos, puede reducir el dolor de las articulaciones de los dedos y aliviar el dolor de la artritis, la tendinitis, el dedo en gatillo, el dedo hinchado y el dedo en martillo. Estos protectores para dedos son ideales para los dedos en gatillo. Fuerza de compresión.','/images/69685373bef34_WhatsApp-Image-2026-01-14-at-9-22-31-PM-5230e8ee.jpeg','["/images/69685373bef34_WhatsApp-Image-2026-01-14-at-9-22-31-PM-5230e8ee.jpeg","/images/69685373bf1d4_OIP-497bf673.webp","/images/69685373bf300_61OwpIxgwqL-_SL1001_-58238e7f.jpg"]','','["Estándar"]',100,true,false,false,'',null,'156','https://multideportes-internacional-sac.tiendaes.com/?id=156'),
('de202026-1215-4001-8000-000000000157','Mangas deprotivas','de202026-1215-4000-8000-000000000006',20,'Par de manga ,de algodon licrado se amoldan a los brazos talla standar 
uno para cada brazo 
-20 soles tubular
-Con ojal (como la tercera imagen) 25 soles ','/images/69685432b81fd_WhatsApp-Image-2026-01-14-at-9-22-32-PM-1--83325c58.jpeg','["/images/69685432b81fd_WhatsApp-Image-2026-01-14-at-9-22-32-PM-1--83325c58.jpeg","/images/69685432b851b_WhatsApp-Image-2026-01-14-at-9-22-33-PM-3--1aee7fec.jpeg","/images/69685432b8c99_WhatsApp-Image-2026-01-14-at-9-22-35-PM-3--0245932a.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'157','https://multideportes-internacional-sac.tiendaes.com/?id=157'),
('de202026-1215-4001-8000-000000000158','Rodillera importada voley','de202026-1215-4000-8000-000000000006',30,'La rodillera deportiva Voley es la elección ideal para quienes practican voleibol y buscan protección y comodidad en cada jugada. Fabricada con una mezcla de nylon y spandex, ofrece una excelente transpirabilidad, permitiendo que tus piernas se mantengan frescas y secas durante el juego. Su diseño ergonómico se adapta perfectamente a la forma de la rodilla, brindando soporte sin restringir el movimiento.
-TALLA STANDAR NIÑAS 
-TALLA ADULTO 
viene uno para cada rodilla
Tambien tenemos; mangas, protector para dedos, etc.
','/images/696855937aab6_WhatsApp-Image-2026-01-14-at-9-22-32-PM-2--781c4b91.jpeg','["/images/696855937aab6_WhatsApp-Image-2026-01-14-at-9-22-32-PM-2--781c4b91.jpeg","/images/696855937adca_WhatsApp-Image-2026-01-14-at-9-22-33-PM-3--dc2fdd5a.jpeg","/images/696855937b695_D_Q_NP_2X_624682-MLV100782549120_122025-E-40bba19f.webp","/images/6a07de80e4747_WhatsApp-Image-2026-01-14-at-9-22-35-PM-1--3d1c00f2.jpeg"]','','["Estándar"]',100,true,true,false,'',null,'158','https://multideportes-internacional-sac.tiendaes.com/?id=158'),
('de202026-1215-4001-8000-000000000159','Pelota voley acolchadas','de202026-1215-4000-8000-000000000006',35,'Pelota de voley acolchada, suave y liviana, ideal para niñas -y grandes 

Material: pvc Microfibra (para un mejor agarre).

Tamaño: #5','/images/696857059d012_WhatsApp-Image-2026-01-14-at-9-22-33-PM-2--c34f6677.jpeg','["/images/696857059d012_WhatsApp-Image-2026-01-14-at-9-22-33-PM-2--c34f6677.jpeg","/images/696857059d916_WhatsApp-Image-2026-01-14-at-9-22-34-PM-1--7eb63851.jpeg","/images/696857059dbd7_WhatsApp-Image-2026-01-14-at-9-22-34-PM-febea40c.jpeg","/images/696857059ddfa_OIP-4ddab16a.webp"]','','["Estándar"]',100,true,true,false,'',null,'159','https://multideportes-internacional-sac.tiendaes.com/?id=159'),
('de202026-1215-4001-8000-000000000160','Rodillera de voley economica','de202026-1215-4000-8000-000000000006',20,'relleno de esponja y borde elasticado .
talla standar niñas
talla standar adultos y jovenes','/images/6968576e918f2_WhatsApp-Image-2026-01-14-at-9-22-34-PM-5--564838e6.jpeg','["/images/6968576e918f2_WhatsApp-Image-2026-01-14-at-9-22-34-PM-5--564838e6.jpeg","/images/6968576e91bfa_WhatsApp-Image-2026-01-14-at-9-22-34-PM-4--a030fe8f.jpeg","/images/6968576e91e58_WhatsApp-Image-2026-01-14-at-9-22-34-PM-3--86c5604b.jpeg","/images/6968576e9279c_WhatsApp-Image-2026-01-14-at-9-22-34-PM-6--a315e69a.jpeg"]','','["Estándar"]',102,true,false,false,'',null,'160','https://multideportes-internacional-sac.tiendaes.com/?id=160'),
('de202026-1215-4001-8000-000000000161','Pelota voley cuero pu','de202026-1215-4000-8000-000000000006',45,'Material de alta calidad: Su fabricación en materiales resistentes garantiza que la pelota mantenga su forma y rendimiento incluso en condiciones de juego intensas.

Diseño aerodinámico: Mejora la estabilidad y precisión en cada golpe, permitiéndote realizar jugadas espectaculares.

Versatilidad: Perfecta para usar en canchas de interior y exterior, adaptándose a diferentes superficies.

Colores vibrantes: Disponible en una variedad de colores que te permiten elegir la que más te guste y destacar en la cancha.
Material: PU 
Peso: 260-280gr
Espesor: 1.6mm
Circunferencia: 65 – 67 cm.
Tamaño: #5','/images/6a07d740b862c_e66def36-18a3-43be-923b-079ae677782b-97344155.jpg','["/images/6a07d740b862c_e66def36-18a3-43be-923b-079ae677782b-97344155.jpg","/images/6a07d740b886f_4584abe1-ad63-418e-be6e-82ab4192f602-fa1cf21f.jpg"]','','["Estándar"]',102,true,false,false,'',null,'161','https://multideportes-internacional-sac.tiendaes.com/?id=161'),
('de202026-1215-4001-8000-000000000162','Sets de voley','de202026-1215-4000-8000-000000000006',50,'rodillera importada mas manga tubular 50 soles 
rodillera manga ,protector dedos 70 soles 
rodillera ,manga ,protector dedos,pelotacocida  ,shor -140soles  
','/images/69685a8f81bcb_WhatsApp-Image-2026-01-14-at-9-22-33-PM-3--8dc0d12c.jpeg','["/images/69685a8f81bcb_WhatsApp-Image-2026-01-14-at-9-22-33-PM-3--8dc0d12c.jpeg","/images/69685a8f81deb_WhatsApp-Image-2026-01-14-at-9-22-32-PM-76357e2f.jpeg","/images/69685a8f8251b_WhatsApp-Image-2026-01-14-at-9-22-35-PM-8ab2f426.jpeg"]','','["Estándar"]',97,true,false,false,'',null,'162','https://multideportes-internacional-sac.tiendaes.com/?id=162'),
('de202026-1215-4001-8000-000000000163','Sujetador de balon','de202026-1215-4000-8000-000000000006',40,'-sujetador con ligas a los extremos 
-sujetador de balon con correa en la cintura 

*Ambos modelos cuestan igual ,CUALQUIERA 40 SOLES ','/images/69685b790ccb5_68df2fbf-a117-40b2-9611-b711841dd6dd-f0b13969.jpg','["/images/69685b790ccb5_68df2fbf-a117-40b2-9611-b711841dd6dd-f0b13969.jpg","/images/69685b790cedb_cd00aff6-6200-4e5e-a84a-7d24d5322f79-a1329bf9.webp","/images/69685b790d038_OIP-d59126f7.webp","/images/69685b790d173_923a313b-e0f1-4fcb-99aa-bdeef3ae46fc-9dfbba9d.webp","/images/69685b790d2b6_WhatsApp-Image-2026-01-14-at-9-22-35-PM-4--be61ef9f.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'163','https://multideportes-internacional-sac.tiendaes.com/?id=163'),
('de202026-1215-4001-8000-000000000164','Net para voley','de202026-1215-4000-8000-000000000006',30,'Costura reforzada en la parte superior e inferior
Materiales resistentes: Nylon y Polipropileno
Incluye sogas para templar 

Malla Amateur -30SOLES  (8metros *1metro alto)
Malla Net semiprofesional 50 soles(10 metros de largo *1m alto )
Malla net profesional 100 soles (10*1 doble costura y cable de acero)

colores variados 


','/images/69685e2eb0aff_download-0d0a08c0.webp','["/images/69685e2eb0aff_download-0d0a08c0.webp","/images/69685e2eb0c9f_e14595e7-100c-4638-b4b7-82e95ea4ea04-bee92fae.webp","/images/69685e2eb0db6_download-2cbe9388.webp","/images/69685e2eb0eb9_f3a304d3-b548-451a-bf8d-b631a27aff41-439c4c04.webp","/images/69685e2eb0fd0_WhatsApp-Image-2026-01-14-at-9-22-33-PM-1--364fd6fd.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'164','https://multideportes-internacional-sac.tiendaes.com/?id=164'),
('de202026-1215-4001-8000-000000000165','Raquetas badminton','de202026-1215-4000-8000-000000000007',35,'CARACTERISTICAS:.
Material: Metal y plástico.
Colores: SURTIDOS
Uso para entrenamiento.

SET INCLUYE:
2 Raquetas
3 Plumillas
1 Estuche','/images/696bd62e9a8cb_WhatsApp-Image-2026-01-17-at-12-11-49-PM-1--5bf5ef4c.jpeg','["/images/696bd62e9a8cb_WhatsApp-Image-2026-01-17-at-12-11-49-PM-1--5bf5ef4c.jpeg","/images/696bd62e9acaf_WhatsApp-Image-2026-01-17-at-12-11-59-PM-2ddab02b.jpeg","/images/696bd62e9b687_WhatsApp-Image-2026-01-17-at-12-11-54-PM-c9931bbb.jpeg","/images/696bd62e9ba3a_WhatsApp-Image-2026-01-17-at-12-11-57-PM-2--19a037be.jpeg","/images/696bd62e9c15b_WhatsApp-Image-2026-01-17-at-12-11-56-PM-4--e763f7c9.jpeg"]','','["Estándar"]',102,true,false,false,'',null,'165','https://multideportes-internacional-sac.tiendaes.com/?id=165'),
('de202026-1215-4001-8000-000000000166','Blister set pinpon','de202026-1215-4000-8000-000000000007',19.97,'BLISTER 
2 paletas + 3 pelotas + soporte + red (80CM largo )

','/images/696bd820beb19_621295cd-9152-478e-9945-750cbd7e63f6-69e077b9.webp','["/images/696bd820beb19_621295cd-9152-478e-9945-750cbd7e63f6-69e077b9.webp","/images/696bd820bede0_32ac4850-31ee-4c56-9145-f605c86afcc1-8e157b13.jpg","/images/696bd820beffa_40d4199c-a12b-40e9-a472-3bb362b32947-389f30a7.jpg","/images/696bd820bf3c2_540324-800-800-2ef1fce1.webp"]','','["Estándar"]',97,true,false,false,'',null,'166','https://multideportes-internacional-sac.tiendaes.com/?id=166'),
('de202026-1215-4001-8000-000000000167','Raqueta tenis adulto +pelota','de202026-1215-4000-8000-000000000007',50,'viene una raqueta mas una pelota todo en su funda ','/images/696bd9d9b49a2_WhatsApp-Image-2026-01-17-at-12-11-57-PM-5--c13ab4d8.jpeg','["/images/696bd9d9b49a2_WhatsApp-Image-2026-01-17-at-12-11-57-PM-5--c13ab4d8.jpeg","/images/696bd9d9b5051_WhatsApp-Image-2026-01-17-at-12-11-56-PM-1--8d690e4f.jpeg","/images/696bd9d9b541c_55ff10f3-14a3-49fc-ae73-9239bd025bb0-ba34dbe0.jpg"]','','["Estándar"]',99,true,false,false,'',null,'167','https://multideportes-internacional-sac.tiendaes.com/?id=167'),
('de202026-1215-4001-8000-000000000168','Set pin pon estuche','de202026-1215-4000-8000-000000000007',39.99,'KIT PARA PINGPONG  (2 PALETAS + 3 BOLAS + FUNDA)
2 Raquetas ping pong
3 Pelotas
1 Estuche con cierre ','/images/696be12966b03_WhatsApp-Image-2026-01-17-at-12-11-51-PM-38c1e5b7.jpeg','["/images/696be12966b03_WhatsApp-Image-2026-01-17-at-12-11-51-PM-38c1e5b7.jpeg","/images/696be12966d2e_WhatsApp-Image-2026-01-17-at-12-11-50-PM-23030a7c.jpeg","/images/696be12967674_OIP-76a0ef15.webp"]','','["Estándar"]',98,true,false,false,'',null,'168','https://multideportes-internacional-sac.tiendaes.com/?id=168'),
('de202026-1215-4001-8000-000000000169','Set de fronton','de202026-1215-4000-8000-000000000007',90,'-Dos raquetas fronton madera 
-Mas pote de  3 pelotas','/images/696be1db264c5_WhatsApp-Image-2026-01-17-at-12-11-57-PM-1--e4935793.jpeg','["/images/696be1db264c5_WhatsApp-Image-2026-01-17-at-12-11-57-PM-1--e4935793.jpeg","/images/696be1db2689b_WhatsApp-Image-2026-01-17-at-12-11-56-PM-6--48258d0d.jpeg","/images/696be1db269f0_WhatsApp-Image-2026-01-17-at-12-11-57-PM-475ea4e7.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'169','https://multideportes-internacional-sac.tiendaes.com/?id=169'),
('de202026-1215-4001-8000-000000000170','Set pin pon','de202026-1215-4000-8000-000000000007',70,'SET PIN PON 1 =dos raquetas ,3 pelotas ,red automatica retractil ,viene en caja =70soles 
SET PIN PON 2=cuatro raquetas ,3 pelotas ,red automatica retractil ,mas estuche con cierre =100 soles ','/images/696bf3d8acaad_WhatsApp-Image-2026-01-17-at-12-11-56-PM-5--122c49c1.jpeg','["/images/696bf3d8acaad_WhatsApp-Image-2026-01-17-at-12-11-56-PM-5--122c49c1.jpeg","/images/696bf3d8acf20_WhatsApp-Image-2026-01-17-at-12-11-56-PM-2--62ef5378.jpeg","/images/696bf3d8ad74f_WhatsApp-Image-2026-01-17-at-12-11-58-PM-1--45eb15b7.jpeg","/images/696bf3d8adb0d_WhatsApp-Image-2026-01-17-at-12-11-58-PM-2--ba9d7b3a.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'170','https://multideportes-internacional-sac.tiendaes.com/?id=170'),
('de202026-1215-4001-8000-000000000171','Set raquetas pickleball','de202026-1215-4000-8000-000000000007',80,'Paletas de Pickleball,Juego de 2 paletas de madera raquetas y 4  Pelotas,con bolsa de transporte de almacenamiento portátil','/images/696bf523e9d17_WhatsApp-Image-2026-01-17-at-12-11-58-PM-4--6c1ac2d8.jpeg','["/images/696bf523e9d17_WhatsApp-Image-2026-01-17-at-12-11-58-PM-4--6c1ac2d8.jpeg","/images/696bf523ea070_WhatsApp-Image-2026-01-17-at-12-11-58-PM-3--0e812623.jpeg","/images/696bf523eac96_dc18339d-4716-4f95-8a17-08b51ee1701d-0084b5ab.jpg","/images/696bf523eafa2_WhatsApp-Image-2026-01-17-at-12-11-58-PM-6--bb9e7897.jpeg"]','','["Estándar"]',99,true,true,false,'',null,'171','https://multideportes-internacional-sac.tiendaes.com/?id=171'),
('de202026-1215-4001-8000-000000000172','Raquetas fronton con diseño','de202026-1215-4000-8000-000000000007',70,'-una raqueta liviana de 190 gr de madera -70 soles 
-Pote de 3 pelotas 25 soles 
*Ambos por 90 soles.','/images/696bf59c9068d_WhatsApp-Image-2026-01-17-at-12-11-57-PM-3--cd96bce4.jpeg','["/images/696bf59c9068d_WhatsApp-Image-2026-01-17-at-12-11-57-PM-3--cd96bce4.jpeg","/images/696bf59c90ae4_WhatsApp-Image-2026-01-17-at-12-12-00-PM-1--8814db97.jpeg","/images/696bf59c90f35_WhatsApp-Image-2026-01-17-at-12-12-00-PM-5b9c66cf.jpeg","/images/696bf59c913ba_WhatsApp-Image-2026-01-17-at-12-11-59-PM-4--52760182.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'172','https://multideportes-internacional-sac.tiendaes.com/?id=172'),
('de202026-1215-4001-8000-000000000173','Set tenis niños','de202026-1215-4000-8000-000000000007',40,'Es ideal para jugar con amigos o la familia, pasarán muchas horas de diversión al aire libre.

Están fabricadas en plástico resistente y vienen en un bolso transportador perfecto para llevar a todos lados!

Apto para niños a partir de 6 años.

Medidas aproximadas del producto: 53cm.

*Dos raquetas mas una pelota en su funda ','/images/696bf6bbae217_WhatsApp-Image-2026-01-17-at-12-11-58-PM-5--c095cdd7.jpeg','["/images/696bf6bbae217_WhatsApp-Image-2026-01-17-at-12-11-58-PM-5--c095cdd7.jpeg","/images/696bf6bbae444_WhatsApp-Image-2026-01-17-at-12-11-59-PM-2--2a1ce370.jpeg","/images/696bf6bbae5a8_WhatsApp-Image-2026-01-17-at-12-11-59-PM-3--b07d172f.jpeg","/images/696bf6f5d10fb_WhatsApp-Image-2026-01-17-at-12-11-57-PM-4--b2d84735.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'173','https://multideportes-internacional-sac.tiendaes.com/?id=173'),
('de202026-1215-4001-8000-000000000174','Pelota cocida acolchada voley','de202026-1215-4000-8000-000000000007',35,'Características:
Pelota de voley acolchada, suave y liviana, ideal para niñas.

Material: Cuero Microfibra (para un mejor agarre).

Tamaño: #5
','/images/6a07dbad0b815_696c0cf24d75a_WhatsApp-Image-2026-01-14-at-9-22-34-PM-1--413cf559.jpg','["/images/6a07dbad0b815_696c0cf24d75a_WhatsApp-Image-2026-01-14-at-9-22-34-PM-1--413cf559.jpg","/images/6a07dbad0bab4_696c0cf24dc06_D_NQ_NP_2X_627505-MPE76437858111_052024-F-12f1b222.webp","/images/696c0cf24d9bb_WhatsApp-Image-2026-01-14-at-9-22-34-PM-1d288ab8.jpeg","/images/696c0cf24dc06_D_NQ_NP_2X_627505-MPE76437858111_052024-F-e7422d87.webp"]','','["Estándar"]',98,true,false,false,'',null,'174','https://multideportes-internacional-sac.tiendaes.com/?id=174'),
('de202026-1215-4001-8000-000000000175','Pelota voley cuero','de202026-1215-4000-8000-000000000007',45,'PELOTA DE VOLEY MTD
RECOMENDADO PARA ACADEMIAS, CLUB Y COLEGIO

PESO Y MEDIDA OFICIAL
AGRADABLE TACTO SUAVE
MATERIAL PU
CÁMARA DE BUTILO 
PAÑOS: VULCANIZADOS
PESO: 260 - 280gr
VALVULA DE CIERRE AUTOMATICO 
INCLUYE AGUJA + MALLA 

MARCA MATADORCITA CON UNA CONSTRUCCIÓN RESISTENTE Y TACTO SUAVE, QUE TE TRAE MI DEPORTE PERU PARA TUS ENTRENAMIENTOS Y PARTIDOS DE COMPETENCIA. ','/images/696c0d8a294de_WhatsApp-Image-2026-01-14-at-9-22-36-PM-1--17fced61.jpeg','["/images/696c0d8a294de_WhatsApp-Image-2026-01-14-at-9-22-36-PM-1--17fced61.jpeg","/images/696c0d8a297bd_WhatsApp-Image-2026-01-14-at-9-22-35-PM-5--f39d5d09.jpeg","/images/696c0d8a299e1_WhatsApp-Image-2026-01-14-at-9-22-36-PM-d08dbd11.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'175','https://multideportes-internacional-sac.tiendaes.com/?id=175'),
('de202026-1215-4001-8000-000000000176','Pelota basket','de202026-1215-4000-8000-000000000007',30,'pelota de basket goma
 numero  3 pequeño 
numero 5 mediano 
numero 7 grande ','/images/696c0f493c682_c7393ace-4fb2-4e25-b50a-042b65834bf3-bee03c36.jpg','["/images/696c0f493c682_c7393ace-4fb2-4e25-b50a-042b65834bf3-bee03c36.jpg","/images/696c0f493c931_c9dd0949-ac02-420b-bd9d-a7876453fa8c-56be2786.jpg","/images/696c0f493cc28_f7e5ba79-95b3-4f5d-b0d7-70389aa5bad1-64dcd3d2.jpg","/images/696c0f493cee8_80d9b54a-3031-4862-a50a-758dfcdd5977-43241992.jpg"]','','["Estándar"]',100,true,true,false,'',null,'176','https://multideportes-internacional-sac.tiendaes.com/?id=176'),
('de202026-1215-4001-8000-000000000177','Pelota de futbol','de202026-1215-4000-8000-000000000007',35,'Material: PVC vulcanizado
Válvula de cierre automático
Alta calidad garantizada
Peso: 400-450gr
Tamaño:#3 #4  #5','/images/696c11067d472_df8e9f56-a044-424d-9ea5-9329677c2ff5-e23ff882.jpg','["/images/696c11067d472_df8e9f56-a044-424d-9ea5-9329677c2ff5-e23ff882.jpg","/images/696c11067d6dc_WhatsApp-Image-2025-12-20-at-9-16-02-PM-2799fd66.jpeg","/images/696c11067d815_WhatsApp-Image-2025-12-20-at-9-15-21-PM-3--2c2207df.jpeg","/images/696c11067e232_WhatsApp-Image-2025-12-20-at-9-15-21-PM-2--1a4494a7.jpeg","/images/696c11067e4b7_WhatsApp-Image-2025-12-16-at-6-28-32-PM-4--9478172b.jpeg","/images/696c11067e62a_WhatsApp-Image-2025-12-16-at-1-58-12-PM-57f26807.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'177','https://multideportes-internacional-sac.tiendaes.com/?id=177'),
('de202026-1215-4001-8000-000000000178','Pelota antiestres','de202026-1215-4000-8000-000000000007',15,' pelota de silicona unidad  15 soles 
3 por 35 soles ','/images/696c11d896c1a_WhatsApp-Image-2025-12-09-at-10-46-15-PM-c94c1c83.jpeg','["/images/696c11d896c1a_WhatsApp-Image-2025-12-09-at-10-46-15-PM-c94c1c83.jpeg","/images/696c11d896eb7_WhatsApp-Image-2025-12-05-at-11-23-47-PM-74c74410.jpeg","/images/696c11d897150_WhatsApp-Image-2025-12-09-at-10-46-51-PM-c21af219.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'178','https://multideportes-internacional-sac.tiendaes.com/?id=178'),
('de202026-1215-4001-8000-000000000179','60 pelota pin pon','de202026-1215-4000-8000-000000000007',55,'set de 60 unidades de pelota para pin pon con buen bote ,lleva 3 estrellas
viene en color blanco y naranja ','/images/696c13f72177f_WhatsApp-Image-2025-03-24-at-7-24-21-PM-ac7aa678.jpeg','["/images/696c13f72177f_WhatsApp-Image-2025-03-24-at-7-24-21-PM-ac7aa678.jpeg","/images/696c13f721a83_WhatsApp-Image-2025-03-24-at-7-24-43-PM-7b3f5b86.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'179','https://multideportes-internacional-sac.tiendaes.com/?id=179'),
('de202026-1215-4001-8000-000000000180','Bolas futbolin','de202026-1215-4000-8000-000000000007',7,'el precio es de cada uno Bolas de futbolín, Pelotas de Futbolín ','/images/696c15e84efa7_WhatsApp-Image-2025-02-03-at-6-44-31-PM-7f91ec0b.jpeg','["/images/696c15e84efa7_WhatsApp-Image-2025-02-03-at-6-44-31-PM-7f91ec0b.jpeg","/images/696c15e84f261_WhatsApp-Image-2025-02-03-at-6-42-47-PM-73537be4.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'180','https://multideportes-internacional-sac.tiendaes.com/?id=180'),
('de202026-1215-4001-8000-000000000181','Plumilla badminton','de202026-1215-4000-8000-000000000007',20,'plumilla para jugar badminton de pluma de ganzo y pvc set de 3 unidades ','/images/696c19ccb86f7_08643048-318e-4d51-9058-3d8c7b5db110-fa9c3b8c.jpg','["/images/696c19ccb86f7_08643048-318e-4d51-9058-3d8c7b5db110-fa9c3b8c.jpg","/images/696c19ccb8904_a11a9644-3fc7-4efa-a932-b08f0022fcb2-328ca027.jpg","/images/696c19ccb8a80_ef65a3d4-845b-4847-8e9d-7e514b8cb8da-1c91a4ae.jpg","/images/696c19ccb8be6_5ceb4274-7586-49bb-9585-dd10651b947a-1ea8fdd4.jpg"]','','["Estándar"]',100,true,false,false,'',null,'181','https://multideportes-internacional-sac.tiendaes.com/?id=181'),
('de202026-1215-4001-8000-000000000182','3 pelotas fronton','de202026-1215-4000-8000-000000000007',25,'Frasco con 3 Pelotas de Frontón

Colores surtidos
Diámetro: 18.5 cm

Importadas','/images/69715bcef134b_Fronton-Pelotas-Winner-01w-9eaac80a.jpg','["/images/69715bcef134b_Fronton-Pelotas-Winner-01w-9eaac80a.jpg","/images/69715bcef1657_OIP-d3082afd.webp","/images/69715bcef180a_OIP-ffb4feca.webp","/images/69715bcef19b2_PELOTAS_FRONTON_RUNNING_SPORT_PERU_NEGRO-d6d66fe9.jpg","/images/69715c247c95b_WhatsApp-Image-2025-12-16-at-1-52-16-PM-4d2fec57.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'182','https://multideportes-internacional-sac.tiendaes.com/?id=182'),
('de202026-1215-4001-8000-000000000183','Pelota pilates','de202026-1215-4000-8000-000000000008',40,'Pelota de Yoga para ejercicio, gimnasia, Fitness, Pilates, ejercicio de equilibrio, gimnasio, Fitness, Yoga, pelota central, entrenamiento interior.viene con su inflador en caja.','/images/69716083bab14_WhatsApp-Image-2025-12-05-at-11-23-49-PM-931aaf01.jpeg','["/images/69716083bab14_WhatsApp-Image-2025-12-05-at-11-23-49-PM-931aaf01.jpeg","/images/69716083bad5e_OIP-68a4d083.webp","/images/69716083baeb1_OIP-3ad3ab36.webp"]','','["Estándar"]',99,true,true,false,'',null,'183','https://multideportes-internacional-sac.tiendaes.com/?id=183'),
('de202026-1215-4001-8000-000000000184','Rodillo foam','de202026-1215-4000-8000-000000000008',40,'Para ejercicios ,rutinas y estiramientos .
Recuperación muscular
Mejora de la flexibilidad
Alivio de contracturas y dolores musculares
Entrenamiento y fisioterapia','/images/697162e4416bc_WhatsApp-Image-2025-09-26-at-7-15-10-PM-4--5fe43a10.jpeg','["/images/697162e4416bc_WhatsApp-Image-2025-09-26-at-7-15-10-PM-4--5fe43a10.jpeg","/images/697162e4418be_WhatsApp-Image-2025-09-26-at-7-15-10-PM-1--8b19084a.jpeg","/images/697162e441a7d_WhatsApp-Image-2025-09-26-at-7-15-10-PM-2--34d318bf.jpeg","/images/697162e442c6a_Foam-Roller_IMG2-1024x1024-3b4dcba0.jpg","/images/697162e443633_R-ea0edcb4.jpg"]','','["Estándar"]',99,true,false,false,'',null,'184','https://multideportes-internacional-sac.tiendaes.com/?id=184'),
('de202026-1215-4001-8000-000000000185','Faja termica unisex','de202026-1215-4000-8000-000000000008',25,'faja termica largo 1.90 con pega color negro y azul es unisex','/images/6971641896a93_1d892c6f-e967-45e8-8cbf-74cc6de88a50-003574ba.webp','["/images/6971641896a93_1d892c6f-e967-45e8-8cbf-74cc6de88a50-003574ba.webp","/images/6971641896c56_WhatsApp-Image-2024-07-12-at-6-23-50-PM-1--4d1092d1.jpeg","/images/6971641896da5_WhatsApp-Image-2024-07-12-at-6-23-50-PM-d021ecc2.jpeg","/images/6971641896eea_d7e25f53-3345-4364-9aa1-929f18b1ef50-8ceae4c5.jpg"]','','["Estándar"]',100,true,false,false,'',null,'185','https://multideportes-internacional-sac.tiendaes.com/?id=185'),
('de202026-1215-4001-8000-000000000186','Cinta ritmica','de202026-1215-4000-8000-000000000008',15,'La cinta rítmica es un aparato utilizado en la gimnasia rítmica, que combina danza y movimientos acrobáticos.
son nacionales con palo de madera y gancho para que gire correctamente.colores surtidos ','/images/697165ad9a7ab_WhatsApp-Image-2024-12-06-at-9-10-00-PM-7c7be46a.jpeg','["/images/697165ad9a7ab_WhatsApp-Image-2024-12-06-at-9-10-00-PM-7c7be46a.jpeg","/images/697165ad9abfb_WhatsApp-Image-2024-12-06-at-9-10-34-PM-87ebdef1.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'186','https://multideportes-internacional-sac.tiendaes.com/?id=186'),
('de202026-1215-4001-8000-000000000187','Aro pilates','de202026-1215-4000-8000-000000000008',40,'Aro magico tonificador de todo el cuerpo y ganar musculo.
El aro de Pilates es un accesorio que nos ayuda a intensificar el ejercicio y a mejorar la postura.','/images/6971696ed66f4_aro-pilates-lila-akrafit-600x600-201a1d15.jpg','["/images/6971696ed66f4_aro-pilates-lila-akrafit-600x600-201a1d15.jpg","/images/6971696ed6963_OIP-4b611a83.webp","/images/6971696ed7b56_OIP-a98fe625.webp","/images/6971696ed7c9b_OIP-342132fc.webp","/images/6971696ed7dc1_WhatsApp-Image-2026-01-21-at-6-58-30-PM-a936b689.jpeg"]','','["Estándar"]',99,true,false,false,'',null,'187','https://multideportes-internacional-sac.tiendaes.com/?id=187'),
('de202026-1215-4001-8000-000000000188','Colchoneta mat de yoga','de202026-1215-4000-8000-000000000008',40,'Perfectamente enrollable y antideslizante.
• Calidad superior, incluye bolso para su fácil transporte.
• Hecho de espuma Eva (SIN latex, SIN PVC).
• Muy ligera, así que es muy fácil de llevar a cualquier lugar.
• Impermeable y de secado rápido
• Libre de olores y ecológica.
• Adecuado para Ejercicio y Fitness, Pilates, Yoga
• Medidas: 183cm x 61cm x 0.6cm
• Peso: 1.25kg
• Grosor 6mm .viene con su funda .','/images/69716a494e683_OIP-f2e6c950.webp','["/images/69716a494e683_OIP-f2e6c950.webp","/images/69716a494e896_OIP-283872a5.webp","/images/69716a494e9dc_OIP-45bbf8da.webp","/images/69716a494eb56_OIP-63a08ddb.webp","/images/69716a494ed04_OIP-83afc7cb.webp"]','','["Estándar"]',1000,true,true,false,'',null,'188','https://multideportes-internacional-sac.tiendaes.com/?id=188'),
('de202026-1215-4001-8000-000000000189','Ladrillo bloque  para yoga','de202026-1215-4000-8000-000000000008',35,'mejora tus practicas con estabilidad y equilibrio.
Son de goma eva ','/images/69716b49ee62e_download-a5c9fe5b.webp','["/images/69716b49ee62e_download-a5c9fe5b.webp","/images/69716b49ee99e_OIP-dcc3d56a.webp","/images/69716b49eeb94_OIP-2d28b5d4.webp","/images/69716b49eed04_OIP-9ff1167b.webp","/images/69716b49eee6c_OIP-12896a61.webp"]','','["Estándar"]',100,true,false,false,'Destacado',null,'189','https://multideportes-internacional-sac.tiendaes.com/?id=189'),
('de202026-1215-4001-8000-000000000190','Protector inginal','de202026-1215-4000-8000-000000000005',40,'protector elastico inguinal con copa de pvc  tallas s,m,l,xl varon -40soles
tambien hay para damas en el modelo de la ultima foto -40 soles ','/images/69716d7674e61_8878fe37-c801-4d86-a526-c52a7be58d67-9be7d8dc.jpg','["/images/69716d7674e61_8878fe37-c801-4d86-a526-c52a7be58d67-9be7d8dc.jpg","/images/69716d767515d_288a6a05-a053-4065-93c0-597295505146-d9ad76a2.webp","/images/69716d76752cb_773949c7-931a-4d2a-b1ec-e2def70ae614-1732adae.jpg","/images/69716d7675457_595dbdaa-5821-4698-9c5c-39d1932904ea-4c82fc30.jpg"]','','["Estándar"]',100,true,false,false,'',null,'190','https://multideportes-internacional-sac.tiendaes.com/?id=190'),
('de202026-1215-4001-8000-000000000191','Mancuernas pesas de vinil','de202026-1215-4000-8000-000000000002',40,'Pesas de vinil para gimnasio Mancuernas antideslizantes fitness
 1 kg-40soles el par
2kg-55 soles el par
3kg-65el par 
4kg-75 el par
5kg-85 el par 
Necesitas entrenar en casa o gimnasio, la mejor opción para entrenar son las mancuernas de vinil, suaves al tacto, antideslizantes y con una estabilidad única, puedes añadir a tu rutina flexiones o planchas abdominales usando las mancuernas para aumentar el rango de movimiento y siéntete seguro al usarlas.','/images/6a07c939f29cf_WhatsApp-Image-2026-05-15-at-8-29-43-PM-863a18b0.jpeg','["/images/6a07c939f29cf_WhatsApp-Image-2026-05-15-at-8-29-43-PM-863a18b0.jpeg","/images/6a07c939f2c0d_WhatsApp-Image-2026-05-15-at-8-29-34-PM-4915fae3.jpeg","/images/6a07c939f2e2f_WhatsApp-Image-2026-05-15-at-8-29-25-PM-fbedc3f2.jpeg"]','','["Estándar"]',98,true,false,false,'',null,'191','https://multideportes-internacional-sac.tiendaes.com/?id=191'),
('de202026-1215-4001-8000-000000000192','Bolas de billar','de202026-1215-4000-8000-000000000007',95,'Este set de bolas de billar incluye 16 unidades reglamentarias de alta calidad, diseñadas para una experiencia de juego excepcional.

CARACTERÍSTICAS

Marca: WINNER.
Modelo: Billar.
Material: Resina.
Color: Multicolor.
Peso: 3kg.
Incluye: Set de Bolas de Billar 16 unidades.
','/images/6a07cd0b964ec_Captura-de-pantalla_15-5-2026_20465_www-bing-com-ac80f5ea.jpeg','["/images/6a07cd0b964ec_Captura-de-pantalla_15-5-2026_20465_www-bing-com-ac80f5ea.jpeg","/images/6a07cd0b96662_WhatsApp-Image-2026-05-15-at-8-46-43-PM-38bbda9f.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'192','https://multideportes-internacional-sac.tiendaes.com/?id=192'),
('de202026-1215-4001-8000-000000000193','Liga de resistencia modelo 8','de202026-1215-4000-8000-000000000002',35,'La liga de resistencia el forma de 8 es una excelente opción para quienes buscan un entrenamiento versátil y eficiente. Esta liga permite realizar una amplia gama de ejercicios que trabajan todos los grupos musculares, mejorando la resistencia y la tonificación. Es adaptable a todos los niveles de fitness, desde principiantes hasta expertos, y es fácil de transportar y almacenar. Además, se puede utilizar para sesiones de estiramientos, cardio,etc.','/images/6a07d68273c44_WhatsApp-Image-2026-05-15-at-9-26-46-PM-82c84bc3.jpeg','["/images/6a07d68273c44_WhatsApp-Image-2026-05-15-at-9-26-46-PM-82c84bc3.jpeg","/images/6a07d68273daf_WhatsApp-Image-2026-05-15-at-9-26-16-PM-d353c797.jpeg","/images/6a07d68273f4a_WhatsApp-Image-2026-05-15-at-9-26-03-PM-f489da1e.jpeg"]','','["Estándar"]',100,true,false,false,'',null,'193','https://multideportes-internacional-sac.tiendaes.com/?id=193'),
('de202026-1215-4001-8000-000000000194','Step de madera','de202026-1215-4000-8000-000000000002',40,'STEP Aeróbicos Pilates Antideslizantes Madera Microporoso Se nos ha demostrado continuamente que, entrenar y ejercitarnos con pesas es un aliado altamente efectivo , por un lado, ayuda a que los músculos (incluyendo el corazón) se fortalezcan, de la misma forma, la insulina (hormona de nuestro aparato digestivo encargada de facilitar que la glucosa que circula en nuestro cuerpo y se pueda utilizar como energía), es controlada de manera más adecuada por nuestro organismo creando una vida más saludable','/images/6a1dbf5c6b8a5_1000619055-cdc527e3.jpg','["/images/6a1dbf5c6b8a5_1000619055-cdc527e3.jpg","/images/6a1dbf5c6be87_1000619056-4fbd8209.jpg","/images/6a1dbf5c6bfd5_1000141388_opt-2801f258.webp"]','','["Estándar"]',96,true,false,false,'',null,'194','https://multideportes-internacional-sac.tiendaes.com/?id=194'),
('de202026-1215-4001-8000-000000000195','Pedalera de ejercicio','de202026-1215-4000-8000-000000000002',90,'Ejercitador de manos y pies con pantalla LCD multifuncional le muestra inf sobre su entrenamiento,puede ajustar la tensión. Fácilmente para una experiencia de ejercicio personalizada,ideal para principiantes y rehabilitación después de una cirugía o lesión .','/images/6a9f507f96a60_37288-ea08dd74.jpg','["/images/6a9f507f96a60_37288-ea08dd74.jpg","/images/6a9f507f96ddc_37289_opt-77a06469.webp","/images/6a9f507f97089_37406_opt-1a89c835.webp"]','','["Estándar"]',100,true,false,false,'',null,'195','https://multideportes-internacional-sac.tiendaes.com/?id=195'),
('de202026-1215-4001-8000-000000000196','Trampolín con resorte y barra de soporte','de202026-1215-4000-8000-000000000002',250,'🤸‍♀️ 1 metro de diámetro, tamaño ideal para adultos
⚖️ Soporta hasta 180 kg
🌀 Resortes de alta resistencia
🖐️ Barra de apoyo ajustable (mayor seguridad y equilibrio)
🦶 Patas antideslizantes
🎁 Incluye funda protectora','/images/6a9f52616a61b_45320-9db3fd13.jpg','["/images/6a9f52616a61b_45320-9db3fd13.jpg","/images/6a9f52616a8ef_90064-ecc4ef16.jpg","/images/6a9f52616abed_77170_opt-68895d01.webp"]','','["Estándar"]',100,true,false,false,'',null,'196','https://multideportes-internacional-sac.tiendaes.com/?id=196'),
('de202026-1215-4001-8000-000000000197','Bate de béisbol','de202026-1215-4000-8000-000000000007',35,'Cada tamaño tiene su precio allí en la imagen ','/images/6a9f549eccf0c_4175-81e7de05.jpg','["/images/6a9f549eccf0c_4175-81e7de05.jpg","/images/6a9f549ecd248_995_opt-366ab373.webp","/images/6a9f549ecd527_59faa82d-5b5e-440d-826a-6a77b30554f5-1_all_1048-6e05e7c0.jpg"]','','["Estándar"]',100,true,false,false,'',null,'197','https://multideportes-internacional-sac.tiendaes.com/?id=197'),
('de202026-1215-4001-8000-000000000198','Guante de béisbol','de202026-1215-4000-8000-000000000007',50,'','/images/6a9f56e3f0c81_1202_opt-1ddb7709.webp','["/images/6a9f56e3f0c81_1202_opt-1ddb7709.webp","/images/6a9f56e3f0f5e_1149_opt-6eb204ae.webp"]','','["Estándar"]',0,false,false,false,'',null,'198','https://multideportes-internacional-sac.tiendaes.com/?id=198'),
('de202026-1215-4001-8000-000000000199','Rueda abdominal','de202026-1215-4000-8000-000000000002',35,'La rueda para hacer abdominales es uno de los productos más solicitados y eficaces, el cual te permite hacer una rutina completa para endurecer los músculos y tonificar el abdomen. El diseño de esta rueda es superpráctico y fácil de manejar, se recomienda usarlo siempre en una superficie plana donde la rueda pueda girar sin ningún tipo de problema y así poder evitar que esta se enrede y retrase cada uno de tus movimientos.','/images/6af66cc195c13_206497-6f467cc4.jpg','["/images/6af66cc195c13_206497-6f467cc4.jpg","/images/6af66cc195f31_206494-5944f272.jpg"]','','["Estándar"]',100,true,true,false,'',null,'199','https://multideportes-internacional-sac.tiendaes.com/?id=199')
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
