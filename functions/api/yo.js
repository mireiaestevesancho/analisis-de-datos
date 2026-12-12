import { json, usuarioActual } from '../_lib/sesion.js';
export async function onRequestGet({ env, request }) {
  const u = await usuarioActual(env, request);
  return json({ usuario: u ? { email: u.email, nombre: u.nombre, foto: u.foto } : null });
}
