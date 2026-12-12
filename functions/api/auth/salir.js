import { json, sha256, leerCookie, cookieSesion, COOKIE, mismoOrigen } from '../../_lib/sesion.js';
export async function onRequestPost({ env, request }) {
  if (!mismoOrigen(request)) return json({ error: 'origen no permitido' }, 403);
  const token = leerCookie(request, COOKIE);
  if (token && env.DB) await env.DB.prepare('DELETE FROM sesiones WHERE token = ?1').bind(await sha256(token)).run();
  return json({ ok: true }, 200, { 'set-cookie': cookieSesion('', 0, request) });
}
