# Multideportes Internacional

Versión independiente basada en la arquitectura React + Vite, API de servidor y administración con Supabase del catálogo anterior. No se copiaron credenciales, conexiones, repositorio Git ni despliegues de Fiore.

## Contenido

- 20 productos reales, con fotografías locales, galerías, precios y stock publicado el 15/12/2026.
- Las 8 categorías del menú original y la novena categoría usada por el producto 17. Se mejoró la escritura de los nombres; `sourceName` conserva la correspondencia original.
- WhatsApp +51 934 544 054 y redes de Multideportes.
- Identidad azul eléctrico, negro azulado y blanco a partir del logo proporcionado. Animaciones con alternativa para movimiento reducido.
- Búsqueda, filtros, orden, galerías, pedido por WhatsApp, categorías compartibles y panel `/admin`.

La descarga total de 195 productos se conserva intacta en `../extracciones/multideportes-2026-12-15/`. Este proyecto solo publica los 20 registros de `public/catalog.json`. `seleccion-productos.json` contiene sus IDs originales. Las fotos seleccionadas se copiaron: no dependen de la tienda antigua.

## Desarrollo

`npm install`, `npm run dev`, `npm run build`, `npm test`.

## Nueva base y correo pendientes

1. Crear o identificar un proyecto Supabase NUEVO y exclusivo de Multideportes.
2. Ejecutar `setup.sql` una sola vez en esa base vacía. Crea tablas, permisos, bucket, las 9 categorías y exactamente los 20 productos. No ejecutarlo en la base de Fiore.
3. Configurar en el servidor las variables de `.env.example`, todas con prefijo `MULTIDEPORTES_`. El correo administrativo puede usarse como `MULTIDEPORTES_ADMIN_USER`. Falta recibir el correo y la URL del nuevo proyecto. Las claves se configuran de forma privada en el servidor, nunca en código del navegador.
4. Crear un proyecto de hosting separado con esta carpeta como raíz. No reutilizar la vinculación del cliente anterior. Las imágenes locales viajan en el despliegue.
5. Confirmar precios, stock y condiciones de entrega con el cliente antes de publicar.

No se ha creado ni conectado una base remota y no se ha publicado esta versión. La versión local funciona con su catálogo de respaldo. `store.email` queda vacío hasta recibir el correo real.

El botón administrativo de importar sirve para una base con tablas pero sin carga inicial; evita duplicados mediante el comparador existente. El SQL ya incluye la carga inicial. Los videos y audios completos permanecen en el respaldo; esta primera selección usa galerías de fotos.
