// Recibe el token de Google Identity Services, lo comprueba y abre una sesión
import { json, sha256, cookieSesion, DURACION, mismoOrigen } from '../../_lib/sesion.js';

async function verificar(credential, clientId) {
  // Google comprueba la firma y la caducidad; aquí se comprueba que el token es para esta web
  let r;
  try { r = await fetch('https://oauth2.googleapis.com/tokeninfo?id_token=' + encodeURIComponent(credential)); }
  catch { return null; }
  if (!r.ok) return null;
  const t = await r.json();
  const emisorOk = t.iss === 'accounts.google.com' || t.iss === 'https://accounts.google.com';
  if (t.aud !== clientId || !emisorOk || Number(t.exp) * 1000 < Date.now()) return null;
  if (t.email_verified !== 'true' && t.email_verified !== true) return null;
  return t;
}

export async function onRequestPost({ env, request }) {
  if (!mismoOrigen(request)) return json({ error: 'origen no permitido' }, 403);
  if (!env.GOOGLE_CLIENT_ID || !env.DB) return json({ error: 'falta configurar GOOGLE_CLIENT_ID o la base de datos' }, 500);
  let body;
  try { body = await request.json(); } catch { return json({ error: 'petición no válida' }, 400); }
  if (!body || typeof body.credential !== 'string') return json({ error: 'falta credential' }, 400);

  const t = await verificar(body.credential, env.GOOGLE_CLIENT_ID);
  if (!t) return json({ error: 'token de Google no válido' }, 401);

  const ahora = Date.now();
  await env.DB.prepare(
    `INSERT INTO usuarios (id, email, nombre, foto, creado, ultimo) VALUES (?1, ?2, ?3, ?4, ?5, ?5)
     ON CONFLICT(id) DO UPDATE SET email = ?2, nombre = ?3, foto = ?4, ultimo = ?5`
  ).bind(t.sub, t.email, t.name || null, t.picture || null, ahora).run();

  const bytes = crypto.getRandomValues(new Uint8Array(32));
  const token = [...bytes].map(b => b.toString(16).padStart(2, '0')).join('');
  await env.DB.batch([
    env.DB.prepare('DELETE FROM sesiones WHERE caduca < ?1').bind(ahora),
    env.DB.prepare('INSERT INTO sesiones (token, usuario, caduca) VALUES (?1, ?2, ?3)')
      .bind(await sha256(token), t.sub, ahora + DURACION * 1000),
  ]);
  return json({ usuario: { email: t.email, nombre: t.name || null, foto: t.picture || null } }, 200,
    { 'set-cookie': cookieSesion(token, DURACION, request) });
}
