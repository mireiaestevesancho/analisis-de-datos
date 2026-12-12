// Punto de entrada del Worker de Cloudflare.
// Los archivos de public/ los sirve Cloudflare directamente; aquí solo llegan las rutas /api/...
import * as config from './functions/api/config.js';
import * as yo from './functions/api/yo.js';
import * as progreso from './functions/api/progreso.js';
import * as google from './functions/api/auth/google.js';
import * as salir from './functions/api/auth/salir.js';
import { json } from './functions/_lib/sesion.js';

const RUTAS = {
  '/api/config': config,
  '/api/yo': yo,
  '/api/progreso': progreso,
  '/api/auth/google': google,
  '/api/auth/salir': salir,
};

export default {
  async fetch(request, env) {
    const ruta = new URL(request.url).pathname.replace(/\/$/, '');
    const mod = RUTAS[ruta];
    if (!mod) return json({ error: 'no encontrado' }, 404);
    const m = request.method.charAt(0) + request.method.slice(1).toLowerCase();
    const handler = mod['onRequest' + m];
    if (!handler) return json({ error: 'método no permitido' }, 405);
    try { return await handler({ env, request }); }
    catch (e) { console.error(e); return json({ error: 'error del servidor' }, 500); }
  },
};
