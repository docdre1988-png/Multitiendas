# Base de datos completa — Multideportes Internacional (195 productos)

Esta carpeta contiene el inventario completo descargado de `multideportes-internacional-sac.tiendaes.com` ya adaptado al esquema de la nueva tienda, con las **9 categorías** creadas y los **195 productos** listos para actualizar y publicar progresivamente.

## Archivos incluidos

- `catalogo-completo-195.sql`: Script SQL idempotente para Supabase. Carga o actualiza las 9 categorías y los 195 productos. Los **20 productos iniciales** quedan publicados (`visible = true`) y los **175 restantes** quedan guardados como ocultos (`visible = false`) para ir activándolos cuando el cliente confirme precios, stock e imágenes.
- `catalogo-completo-195.json`: Respaldo estructurado completo con los 195 productos en formato compatible con el catálogo.
- `inventario-195.csv`: Planilla compatible con Excel / Google Sheets para que el cliente revise y actualice precios, stock y qué productos publicar.

## Cómo publicar los productos restantes

1. **Desde el panel `/admin`**: Ingresa al administrador, busca el producto oculto, actualiza su precio/stock/foto si hace falta y marca **Mostrar en catálogo**.
2. **Imágenes**: Las fotos de los 20 productos iniciales ya están en `public/images/`. Las fotos de los 175 productos restantes se encuentran respaldadas en `../../extracciones/multideportes-2026-12-15/recursos/productos/` (y pueden subirse directamente desde `/admin` o copiarse a `public/images/`).
3. **Regenerar archivos**: Si se actualiza la extracción, ejecuta `node scripts/generar-db-completa.mjs`.
