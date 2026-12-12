// Utilidades compartidas: sesiones con cookie HttpOnly guardadas en D1
export const COOKIE = 'ad_sesion';
export const DURACION = 60 * 60 * 24 * 90; // 90 días, en segundos

export const json = (data, status = 200, extra = {}) =>
  new Response(JSON.stringify(data), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store', ...extra },
  });

export async function sha256(txt) {
  const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(txt));
  return [...new Uint8Array(buf)].map(b => b.toString(16).padStart(2, '0')).join('');
}

export function leerCookie(request, nombre) {
  const c = request.headers.get('cookie') || '';
  for (const parte of c.split(';')) {
    const [k, ...v] = parte.trim().split('=');
    if (k === nombre) return decodeURIComponent(v.join('='));
  }
  return null;
}

export function cookieSesion(token, maxAge, request) {
  const segura = new URL(request.url).protocol === 'https:' ? '; Secure' : '';
  return `${COOKIE}=${token}; Path=/; HttpOnly; SameSite=Lax; Max-Age=${maxAge}${segura}`;
}

// Devuelve el usuario de la sesión o null
export async function usuarioActual(env, request) {
  const token = leerCookie(request, COOKIE);
  if (!token || !env.DB) return null;
  const fila = await env.DB.prepare(
    `SELECT u.id, u.email, u.nombre, u.foto FROM sesiones s JOIN usuarios u ON u.id = s.usuario
     WHERE s.token = ?1 AND s.caduca > ?2`
  ).bind(await sha256(token), Date.now()).first();
  return fila || null;
}

// Peticiones que cambian algo: solo desde la propia web
export function mismoOrigen(request) {
  const origen = request.headers.get('origin');
  return !origen || origen === new URL(request.url).origin;
}
