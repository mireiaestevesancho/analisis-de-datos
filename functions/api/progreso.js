// Progreso del usuario con sesión: GET lo lee, PUT lo guarda (JSON de hasta 512 KB)
import { json, usuarioActual, mismoOrigen } from '../_lib/sesion.js';
const MAX = 512 * 1024;

export async function onRequestGet({ env, request }) {
  const u = await usuarioActual(env, request);
  if (!u) return json({ error: 'sin sesión' }, 401);
  const fila = await env.DB.prepare('SELECT datos, actualizado FROM progreso WHERE usuario = ?1').bind(u.id).first();
  return json({ progreso: fila ? JSON.parse(fila.datos) : null, actualizado: fila ? fila.actualizado : 0 });
}

export async function onRequestPut({ env, request }) {
  if (!mismoOrigen(request)) return json({ error: 'origen no permitido' }, 403);
  const u = await usuarioActual(env, request);
  if (!u) return json({ error: 'sin sesión' }, 401);
  const txt = await request.text();
  if (txt.length > MAX) return json({ error: 'progreso demasiado grande' }, 413);
  let p;
  try { p = JSON.parse(txt); } catch { return json({ error: 'JSON no válido' }, 400); }
  if (!p || typeof p !== 'object' || p.v !== 1) return json({ error: 'formato no válido' }, 400);
  const ahora = Date.now();
  await env.DB.prepare(
    `INSERT INTO progreso (usuario, datos, actualizado) VALUES (?1, ?2, ?3)
     ON CONFLICT(usuario) DO UPDATE SET datos = ?2, actualizado = ?3`
  ).bind(u.id, JSON.stringify(p), ahora).run();
  return json({ ok: true, actualizado: ahora });
}
