-- MULTIDEPORTES INTERNACIONAL: ejecutar solo en su proyecto Supabase nuevo.
-- Crea catálogo, permisos y almacenamiento sin importar productos de otras tiendas.
begin;
create table public.categories (
 id uuid primary key default gen_random_uuid(), name text not null check(length(name) between 1 and 200),
 subtitle text not null default '', created_at timestamptz not null default now()
);
create table public.products (
 id uuid primary key default gen_random_uuid(), name text not null,
 "categoryId" uuid not null references public.categories(id) on delete restrict,
 price numeric(10,2) not null check(price >= 0), description text not null default '',
 image text not null default '', color text not null default '', sizes jsonb not null default '["Única"]',
 available boolean not null default true, visible boolean not null default true,
 demo boolean not null default false, badge text not null default '', images jsonb not null default '[]', stock integer check(stock >= 0), "originalPrice" numeric(10,2), "sourceId" text, "sourceUrl" text, created_at timestamptz not null default now()
);
alter table public.products enable row level security;
alter table public.categories enable row level security;
revoke all on public.products, public.categories from anon, authenticated;
grant select on public.products, public.categories to anon, authenticated;
grant all on public.products, public.categories to service_role;
create policy "public categories" on public.categories for select to anon, authenticated using (true);
create policy "visible products" on public.products for select to anon, authenticated using (visible = true);
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('products','products',true,2000000,array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;
-- Bucket público para lectura. No crear políticas de escritura para anon/authenticated.


insert into public.categories(id,name,subtitle) values
('de202026-1215-4000-8000-000000000001','Natación y buceo','Domina el agua'),
('de202026-1215-4000-8000-000000000002','Fitness y entrenamiento','Tu próxima repetición'),
('de202026-1215-4000-8000-000000000003','Fútbol y entrenamiento','Todo empieza en la cancha'),
('de202026-1215-4000-8000-000000000004','Deporte infantil','Pequeños grandes deportistas'),
('de202026-1215-4000-8000-000000000005','Boxeo y combate','Entrena con determinación'),
('de202026-1215-4000-8000-000000000006','Vóley','Eleva tu juego'),
('de202026-1215-4000-8000-000000000007','Pelotas, raquetas y béisbol','Encuentra tu deporte'),
('de202026-1215-4000-8000-000000000008','Pilates, yoga y fajas','Fuerza en equilibrio'),
('de202026-1215-4000-8000-000000000009','Accesorios de natación y buceo','Explora bajo el agua');
insert into public.products("id","name","categoryId","price","description","image","images","color","sizes","stock","available","visible","demo","badge","originalPrice","sourceId","sourceUrl") values
('de202026-1215-4001-8000-000000000030','Juego de mancuernas ajustables 20kg','de202026-1215-4000-8000-000000000002',180,'Puedes elegir diferentes pesos de acuerdo a tus propias preferencias para satisfacer las necesidades de intensidad de ti y tu familia en diferentes etapas de ejercicio.
5 modos: juego de mancuernas ajustables XTREME , con 5 modos de uso: como mancuernas,como barra corta y larga, pesa Rusa y push up.
Lleva mancuernas a tu hogar, construye tu gimnasio en casa. Comienza tu viaje de fitness con un entrenamiento de mancuernas','/images/693b1c8fd1647_WR2Z6emPeG1JDO8v0aOj-4e2c80c4.png','["/images/693b1c8fd1647_WR2Z6emPeG1JDO8v0aOj-4e2c80c4.png","/images/693b1c8fd20ac_TdhHcUljbV5W77QrmaI7-9354d061.png"]','','["Estándar"]',98,true,true,false,'Oferta',200,'30','https://multideportes-internacional-sac.tiendaes.com/?id=30'),
('de202026-1215-4001-8000-000000000080','Pelota futbol','de202026-1215-4000-8000-000000000003',35,'PELOTA  MATERIAL PVC VULCANIZADO DE 3 CAPAS , PARA TODO TERRENO

NUMERO : 3-4-5

Material PVC Vulcanizado
De 3 capas vulcanizado
Peso y medida oficial','/images/693b815f56ada_WhatsApp-Image-2025-09-26-at-7-15-06-PM-3--224aa81f.jpeg','["/images/693b815f56ada_WhatsApp-Image-2025-09-26-at-7-15-06-PM-3--224aa81f.jpeg","/images/693b815f56e10_chatgpt-image-5-ago-2025-224257-046633ab.png","/images/693b815f57194_WhatsApp-Image-2025-07-02-at-8-59-03-PM-f9303b9d.jpeg","/images/693b815f57d3d_WhatsApp-Image-2025-07-02-at-8-49-11-PM-16e4c24b.jpeg"]','','["Estándar"]',100,true,true,false,'',null,'80','https://multideportes-internacional-sac.tiendaes.com/?id=80'),
('de202026-1215-4001-8000-000000000142','Guantes de boxeo nacional','de202026-1215-4000-8000-000000000005',35,'PAR DE GUANTES CUERINA  ECONOMICOS (UNO PARA CADA MANO) PREGUNTAR POR COLORES DISPONIBLES .
-TAMAÑO STANDAR ADULTO
-TAMBIEN TENEMOS PARA NIÑOS ','/images/6966e83da3610_WhatsApp-Image-2026-01-13-at-6-59-43-PM-5--c38e28cb.jpeg','["/images/6966e83da3610_WhatsApp-Image-2026-01-13-at-6-59-43-PM-5--c38e28cb.jpeg","/images/6966e83da38cf_WhatsApp-Image-2026-01-13-at-6-59-41-PM-3--27f5714c.jpeg","/images/6966e83da3b73_WhatsApp-Image-2026-01-13-at-7-13-05-PM-9759186e.jpeg","/images/6966e83da4475_7fee3080-edc8-4835-ae6d-f57a87e1af44-76edc54f.jpg"]','','["ADULTOS Y NIÑOS"]',100,true,true,false,'',null,'142','https://multideportes-internacional-sac.tiendaes.com/?id=142'),
('de202026-1215-4001-8000-000000000010','Máscara de buceo vidrio -más snorkel','de202026-1215-4000-8000-000000000001',80,'Snorkel de silicona con borde pvc resistente 
Visor de vidrio Templado con correa ajustable para cualquier talla.','/images/6a07cb32eb11f_WhatsApp-Image-2026-05-15-at-8-37-34-PM_opt-0e556019.webp','["/images/6a07cb32eb11f_WhatsApp-Image-2026-05-15-at-8-37-34-PM_opt-0e556019.webp","/images/6a07cb32eb342_ed8f84fd-3457-4da1-a887-eeb6aa181e47-93f77c52.jpg","/images/693b1708f3c7c_934fb411-653e-4934-8b35-10fd3d3055b8-79ad78d1.webp"]','','["marillo","naranja"]',100,true,true,false,'',null,'10','https://multideportes-internacional-sac.tiendaes.com/?id=10'),
('de202026-1215-4001-8000-000000000024','Mini escaladora mini elíptica','de202026-1215-4000-8000-000000000002',180,'Mini escaladora de paso portátil con bandas de resistencia y pantalla. Equipo de entrenamiento para usar en el hogar para hombres y mujeres.Pueden trabajar todo el cuerpo completo, mediante el ejercicio, escalera y fitness.
Es de alta calidad, perfecto para trabajar más de 20 músculos centrales diferentes mediante el uso de ejercicios aeróbicos para ayudar a tonificar el pecho, la espalda y los hombros, además de ejercitar la parte interna y externa de los muslos, abdominales y oblicuos. Soporta hasta 100 kg. 
Con solo usarlo durante 20 minutos todos los días.','/images/693b59e31f85c_693b1afb1d064_d879983c-a153-4ea8-8381-e026ad60de83-873e3f27.webp','["/images/693b59e31f85c_693b1afb1d064_d879983c-a153-4ea8-8381-e026ad60de83-873e3f27.webp","/images/693b59e31fa7f_267a5c1d-39bf-46fc-8678-62d43c68e84d-40f79a91.webp"]','','["Estándar"]',98,true,true,false,'Destacado',null,'24','https://multideportes-internacional-sac.tiendaes.com/?id=24'),
('de202026-1215-4001-8000-000000000026','5ligas elásticas cerradas largas crossfit','de202026-1215-4000-8000-000000000002',150,'La banda de resistencia se puede combinar con la mayoría de las máquinas del gimnasio para ayudarte a practicar más y mejorar tus resultados.

Material: Látex

Set de 5 bandas (rojo, amarillo,morado ,verde ,azul)
DIFERENTES RESISTENCIAS.','/images/693b1b71a31f0_f13e408b-d452-4ae9-8a0d-0160af01b320-96f99da6.webp','["/images/693b1b71a31f0_f13e408b-d452-4ae9-8a0d-0160af01b320-96f99da6.webp","/images/693b1b71a340f_d011babb-800e-41a0-b3e8-4debe5653212-c16d77c2.webp","/images/693b1b71a35be_3732e426-44e7-454a-94f9-f8de8e4ad073-6b89b16d.webp","/images/693b5b105459a_WhatsApp-Image-2025-09-26-at-7-15-04-PM-2--2e126254.jpeg","/images/693b5b1054927_WhatsApp-Image-2025-09-26-at-7-15-04-PM-1--2250c33c.jpeg"]','','["Estándar"]',100,true,true,false,'Destacado',null,'26','https://multideportes-internacional-sac.tiendaes.com/?id=26'),
('de202026-1215-4001-8000-000000000199','Rueda abdominal','de202026-1215-4000-8000-000000000002',35,'La rueda para hacer abdominales es uno de los productos más solicitados y eficaces, el cual te permite hacer una rutina completa para endurecer los músculos y tonificar el abdomen. El diseño de esta rueda es superpráctico y fácil de manejar, se recomienda usarlo siempre en una superficie plana donde la rueda pueda girar sin ningún tipo de problema y así poder evitar que esta se enrede y retrase cada uno de tus movimientos.','/images/6af66cc195c13_206497-6f467cc4.jpg','["/images/6af66cc195c13_206497-6f467cc4.jpg","/images/6af66cc195f31_206494-5944f272.jpg"]','','["Estándar"]',100,true,true,false,'',null,'199','https://multideportes-internacional-sac.tiendaes.com/?id=199'),
('de202026-1215-4001-8000-000000000114','Guantes de arquero con varilla','de202026-1215-4000-8000-000000000003',55,'Estos guantes se amoldan perfectamente a la mano gracias a la palma pre-formada combinada con un puño elástico. Sus ventajas adherencia Palma pre-formada de látex para ofrecer un mejor agarre del balon.

Excelente resistencia perfecto para los entrenamientos y partidos fulbito. (Grass  sintético ó Losa) 
Estos guantes se amoldan perfectamente a la mano gracias a la palma pre-formada.
Palma de látex de espesor mayor 3mm, absorbe con eficacia el impacto y antideslizante.

– Látex sintético pakistan
– CORTE FLAT.','/images/694759a8904f9_WhatsApp-Image-2025-12-20-at-9-20-29-PM-3--4dbb664e.jpeg','["/images/694759a8904f9_WhatsApp-Image-2025-12-20-at-9-20-29-PM-3--4dbb664e.jpeg","/images/694754afb2c69_WhatsApp-Image-2025-03-26-at-8-08-16-PM-3ac92c53.jpeg","/images/694754afb2dd8_WhatsApp-Image-2025-03-26-at-8-08-16-PM-1--4967d178.jpeg","/images/694754afb3882_WhatsApp-Image-2025-03-26-at-8-08-16-PM-2--80dc3f95.jpeg","/images/694754afb39e7_WhatsApp-Image-2025-03-26-at-8-08-15-PM-5a8a8139.jpeg","/images/694759a890883_694754afb2a2f_WhatsApp-Image-2025-03-26-at-8-08-16-PM-3--cb8b1e56.jpg"]','','["Estándar"]',100,true,true,false,'',null,'114','https://multideportes-internacional-sac.tiendaes.com/?id=114'),
('de202026-1215-4001-8000-000000000105','Conos de entrenamiento','de202026-1215-4000-8000-000000000003',34,'DOCENA 34 SOLES- COLORES VARIADOS SEGUN EL STOK
25CM DE ALTO ','/images/69421c794e37e_WhatsApp-Image-2025-12-12-at-3-13-39-PM-6411b813.jpeg','["/images/69421c794e37e_WhatsApp-Image-2025-12-12-at-3-13-39-PM-6411b813.jpeg","/images/69421c794e580_WhatsApp-Image-2025-02-03-at-6-07-32-PM-ac5f8377.jpeg","/images/69421c794e6b9_WhatsApp-Image-2025-02-03-at-6-07-32-PM-1--4a839ecf.jpeg"]','','["Estándar"]',100,true,true,false,'',null,'105','https://multideportes-internacional-sac.tiendaes.com/?id=105'),
('de202026-1215-4001-8000-000000000085','Par de arcos 1.20*80 plegables','de202026-1215-4000-8000-000000000004',130,'Par de Arcos de Fútbol para Entrenamientos Plegables

Estos arcos son perfectos para entrenamientos y partidos informales, ya que son fáciles de trasportar y montar en cualquier lugar, ya sea en el patio trasero o en el campo

Fácil de usar: configuración instantánea y fácil de plegar, simplemente gira para abrir en la dirección de la propagación de la portería.
Seguro para jugadores y equipos de todas las edades.
La portería de entrenamiento plegable se pliega rápida y fácilmente para una instalación instantánea y fácil portabilidad, se guarda en una bolsa de transporte para un fácil almacenamiento a largo plazo y portabilidad.
Medidas: 120x80x80CM
Incluye estacas.viene con su funda


precio es de los dos arcos no incluye los accesorios ','/images/693b8849c9ba7_WhatsApp-Image-2025-12-11-at-10-11-54-PM-effe0ffa.jpeg','["/images/693b8849c9ba7_WhatsApp-Image-2025-12-11-at-10-11-54-PM-effe0ffa.jpeg","/images/693b8849c9e12_chatgpt-image-24-jul-2025-204748-c15dbf5b.webp","/images/693b8849c9fac_c74387bd-33d5-4d86-bb47-8e56a5f43054-62a8ee66.webp"]','','["Estándar"]',100,true,true,false,'',null,'85','https://multideportes-internacional-sac.tiendaes.com/?id=85'),
('de202026-1215-4001-8000-000000000131','Tablero canasta de basket mas pelota','de202026-1215-4000-8000-000000000004',100,'tablero 60 *43 cm mas pelota de goma ','/images/695338318fc95_WhatsApp-Image-2025-12-29-at-9-13-37-PM-1--b941c07e.jpeg','["/images/695338318fc95_WhatsApp-Image-2025-12-29-at-9-13-37-PM-1--b941c07e.jpeg","/images/69533831900b9_WhatsApp-Image-2025-12-29-at-9-13-34-PM-2--ab78220d.jpeg","/images/695338319049a_WhatsApp-Image-2025-12-29-at-9-13-33-PM-1--1a3e7285.jpeg"]','','["Estándar"]',100,true,true,false,'',null,'131','https://multideportes-internacional-sac.tiendaes.com/?id=131'),
('de202026-1215-4001-8000-000000000148','Guantes importados','de202026-1215-4000-8000-000000000005',65,'GUANTES DE PU CUERO IMPORTADOS 8-10-12-14 ONZAS
PREGUNTAR POR COLORES DISPONIBLES','/images/6966f1c7df65b_WhatsApp-Image-2026-01-13-at-6-59-43-PM-1--d4642388.jpeg','["/images/6966f1c7df65b_WhatsApp-Image-2026-01-13-at-6-59-43-PM-1--d4642388.jpeg","/images/6966f1c7dfa8f_WhatsApp-Image-2026-01-13-at-6-59-40-PM-1--e942a4e3.jpeg","/images/6966f20282a8c_WhatsApp-Image-2026-01-13-at-6-59-42-PM-2--8b7c13a1.jpeg","/images/6966f20282cc8_WhatsApp-Image-2026-01-13-at-6-59-41-PM-6--9f9390b3.jpeg"]','','["Estándar"]',98,true,true,false,'',null,'148','https://multideportes-internacional-sac.tiendaes.com/?id=148'),
('de202026-1215-4001-8000-000000000159','Pelota voley acolchadas','de202026-1215-4000-8000-000000000006',35,'Pelota de voley acolchada, suave y liviana, ideal para niñas -y grandes 

Material: pvc Microfibra (para un mejor agarre).

Tamaño: #5','/images/696857059d012_WhatsApp-Image-2026-01-14-at-9-22-33-PM-2--c34f6677.jpeg','["/images/696857059d012_WhatsApp-Image-2026-01-14-at-9-22-33-PM-2--c34f6677.jpeg","/images/696857059d916_WhatsApp-Image-2026-01-14-at-9-22-34-PM-1--7eb63851.jpeg","/images/696857059dbd7_WhatsApp-Image-2026-01-14-at-9-22-34-PM-febea40c.jpeg","/images/696857059ddfa_OIP-4ddab16a.webp"]','','["Estándar"]',100,true,true,false,'',null,'159','https://multideportes-internacional-sac.tiendaes.com/?id=159'),
('de202026-1215-4001-8000-000000000158','Rodillera importada voley','de202026-1215-4000-8000-000000000006',30,'La rodillera deportiva Voley es la elección ideal para quienes practican voleibol y buscan protección y comodidad en cada jugada. Fabricada con una mezcla de nylon y spandex, ofrece una excelente transpirabilidad, permitiendo que tus piernas se mantengan frescas y secas durante el juego. Su diseño ergonómico se adapta perfectamente a la forma de la rodilla, brindando soporte sin restringir el movimiento.
-TALLA STANDAR NIÑAS 
-TALLA ADULTO 
viene uno para cada rodilla
Tambien tenemos; mangas, protector para dedos, etc.
','/images/696855937aab6_WhatsApp-Image-2026-01-14-at-9-22-32-PM-2--781c4b91.jpeg','["/images/696855937aab6_WhatsApp-Image-2026-01-14-at-9-22-32-PM-2--781c4b91.jpeg","/images/696855937adca_WhatsApp-Image-2026-01-14-at-9-22-33-PM-3--dc2fdd5a.jpeg","/images/696855937b695_D_Q_NP_2X_624682-MLV100782549120_122025-E-40bba19f.webp","/images/6a07de80e4747_WhatsApp-Image-2026-01-14-at-9-22-35-PM-1--3d1c00f2.jpeg"]','','["Estándar"]',100,true,true,false,'',null,'158','https://multideportes-internacional-sac.tiendaes.com/?id=158'),
('de202026-1215-4001-8000-000000000171','Set raquetas pickleball','de202026-1215-4000-8000-000000000007',80,'Paletas de Pickleball,Juego de 2 paletas de madera raquetas y 4  Pelotas,con bolsa de transporte de almacenamiento portátil','/images/696bf523e9d17_WhatsApp-Image-2026-01-17-at-12-11-58-PM-4--6c1ac2d8.jpeg','["/images/696bf523e9d17_WhatsApp-Image-2026-01-17-at-12-11-58-PM-4--6c1ac2d8.jpeg","/images/696bf523ea070_WhatsApp-Image-2026-01-17-at-12-11-58-PM-3--0e812623.jpeg","/images/696bf523eac96_dc18339d-4716-4f95-8a17-08b51ee1701d-0084b5ab.jpg","/images/696bf523eafa2_WhatsApp-Image-2026-01-17-at-12-11-58-PM-6--bb9e7897.jpeg"]','','["Estándar"]',99,true,true,false,'',null,'171','https://multideportes-internacional-sac.tiendaes.com/?id=171'),
('de202026-1215-4001-8000-000000000176','Pelota basket','de202026-1215-4000-8000-000000000007',30,'pelota de basket goma
 numero  3 pequeño 
numero 5 mediano 
numero 7 grande ','/images/696c0f493c682_c7393ace-4fb2-4e25-b50a-042b65834bf3-bee03c36.jpg','["/images/696c0f493c682_c7393ace-4fb2-4e25-b50a-042b65834bf3-bee03c36.jpg","/images/696c0f493c931_c9dd0949-ac02-420b-bd9d-a7876453fa8c-56be2786.jpg","/images/696c0f493cc28_f7e5ba79-95b3-4f5d-b0d7-70389aa5bad1-64dcd3d2.jpg","/images/696c0f493cee8_80d9b54a-3031-4862-a50a-758dfcdd5977-43241992.jpg"]','','["Estándar"]',100,true,true,false,'',null,'176','https://multideportes-internacional-sac.tiendaes.com/?id=176'),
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
('de202026-1215-4001-8000-000000000183','Pelota pilates','de202026-1215-4000-8000-000000000008',40,'Pelota de Yoga para ejercicio, gimnasia, Fitness, Pilates, ejercicio de equilibrio, gimnasio, Fitness, Yoga, pelota central, entrenamiento interior.viene con su inflador en caja.','/images/69716083bab14_WhatsApp-Image-2025-12-05-at-11-23-49-PM-931aaf01.jpeg','["/images/69716083bab14_WhatsApp-Image-2025-12-05-at-11-23-49-PM-931aaf01.jpeg","/images/69716083bad5e_OIP-68a4d083.webp","/images/69716083baeb1_OIP-3ad3ab36.webp"]','','["Estándar"]',99,true,true,false,'',null,'183','https://multideportes-internacional-sac.tiendaes.com/?id=183'),
('de202026-1215-4001-8000-000000000002','Manoplas palas ergonómicas de natación','de202026-1215-4000-8000-000000000001',25,'Las palas manoplas de natación ergonómicas son accesorios diseñados para mejorar la técnica y fuerza durante el nado. Su forma se adapta a la mano, permitiendo un agarre más natural y cómodo. Estas palas aumentan la resistencia del agua, lo que ayuda a fortalecer los músculos del tren superior. Además, son ideales para entrenar la posición de la mano y la coordinación en el estilo de nado. Su diseño ergonómico reduce el riesgo de lesiones y mejora el rendimiento en la natación.','/images/693b4e3ad38a5_9d976d61-c5ea-4f80-b680-6736166731cf-98937009.webp','["/images/693b4e3ad38a5_9d976d61-c5ea-4f80-b680-6736166731cf-98937009.webp","/images/693b0c57540cd_GuSQBUXcuiabU4T7x6za-4c6106f4.jpg","/images/693b0c5754309_KXspOv05g927LgsFVmdm-8ea58334.jpg","/images/693b4e3ad3bd1_44761dab-1896-4788-8a27-84211b236200-c5a03f46.jpg"]','azul, rosado, amarillo','["niños","adultos"]',100,true,true,false,'',null,'2','https://multideportes-internacional-sac.tiendaes.com/?id=2'),
('de202026-1215-4001-8000-000000000017','Set de buceo para niños','de202026-1215-4000-8000-000000000009',45,'☺️¡Aventuras acuáticas garantizadas! Compra nuestra máscara de buceo y snorkel para niños, diseñados para ofrecer comodidad, seguridad y diversión en cada inmersión. ¡Haz que tus pequeños descubran el mundo marino con facilidad y confianza👋

','/images/693b19c2a877a_9ac0be20-5905-42fd-91cc-bfadc42a3510-8e451c58.webp','["/images/693b19c2a877a_9ac0be20-5905-42fd-91cc-bfadc42a3510-8e451c58.webp","/images/693b19c2a89f7_62897586-ff13-4e64-b95d-70575b2b3be0-ef825ad3.webp","/images/693b19c2a8b9e_a7767ed2-6295-4f7e-9fe1-cdeeb6477f9a-ff13d3b3.webp","/images/693b19c2a8da1_5e4ce658-c1e5-45b9-b022-3fb1513883d2-65680b76.webp","/images/693b57e853a90_WhatsApp-Image-2025-12-11-at-6-09-21-PM-5080a33f.jpeg","/images/693b57e853d2c_WhatsApp-Image-2025-12-11-at-6-08-50-PM-dc567f1f.jpeg"]','','["Niños"]',98,true,true,false,'',null,'17','https://multideportes-internacional-sac.tiendaes.com/?id=17');
commit;
