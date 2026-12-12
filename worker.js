// Punto de entrada del Worker de Cloudflare.
// Todo el contenido exige haber iniciado sesión con Google, salvo la página de entrar y la de privacidad.
import * as config from './functions/api/config.js';
import * as yo from './functions/api/yo.js';
import * as progreso from './functions/api/progreso.js';
import * as google from './functions/api/auth/google.js';
import * as salir from './functions/api/auth/salir.js';
import { json, usuarioActual } from './functions/_lib/sesion.js';

const RUTAS = {
  '/api/config': config,
  '/api/yo': yo,
  '/api/progreso': progreso,
  '/api/auth/google': google,
  '/api/auth/salir': salir,
};

// Lo único que se puede ver sin iniciar sesión
const PUBLICAS = new Set(['/entrar', '/entrar.html', '/privacidad', '/privacidad.html', '/style.css', '/favicon.ico', '/robots.txt']);

async function api(request, env, ruta) {
  const mod = RUTAS[ruta];
  if (!mod) return json({ error: 'no encontrado' }, 404);
  const m = request.method.charAt(0) + request.method.slice(1).toLowerCase();
  const handler = mod['onRequest' + m];
  if (!handler) return json({ error: 'método no permitido' }, 405);
  return handler({ env, request });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const ruta = url.pathname.replace(/\/$/, '') || '/';
    try {
      if (ruta.startsWith('/api/')) return await api(request, env, ruta);
      if (PUBLICAS.has(ruta)) return env.ASSETS.fetch(request);

      if (!(await usuarioActual(env, request))) {
        const quiereHtml = (request.headers.get('accept') || '').includes('text/html');
        if (!quiereHtml) return new Response('Inicia sesión para ver este contenido', { status: 401 });
        const destino = new URL('/entrar', url);
        destino.searchParams.set('volver', url.pathname + url.search + url.hash);
        return Response.redirect(destino.toString(), 302);
      }
      const r = await env.ASSETS.fetch(request);
      const h = new Headers(r.headers);
      h.set('cache-control', 'private, no-cache'); // que el navegador vuelva a preguntar si hay sesión
      return new Response(r.body, { status: r.status, statusText: r.statusText, headers: h });
    } catch (e) {
      console.error(e);
      return json({ error: 'error del servidor' }, 500);
    }
  },
};
