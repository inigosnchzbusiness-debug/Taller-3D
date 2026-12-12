# Taller 3D

App web privada para presupuestar y organizar los pedidos del taller de impresión y escaneo 3D:
presupuestos, pedidos, planificación de impresoras por placas, stock de modelos y ajustes.

- Web estática (HTML + JS), publicada con GitHub Pages.
- Datos e inicio de sesión en Supabase. Solo los usuarios creados en Supabase pueden entrar.
- `config.js` lleva la URL del proyecto y la clave *publishable*, que es pública por diseño.
  Nunca pongas aquí la clave `service_role` / `secret`.

## Puesta en marcha de Supabase
1. SQL Editor → ejecutar `schema.sql`.
2. (Opcional) ejecutar `datos-iniciales.sql` para traer los datos de la primera versión.
3. Authentication → Users → crear los usuarios del taller (Auto Confirm).
4. Authentication → Sign In / Providers → Email → desactivar «Allow new users to sign up».
