import { json } from '../_lib/sesion.js';
// El ID de cliente de Google es público; el navegador lo necesita para pintar el botón
export const onRequestGet = ({ env }) => json({ googleClientId: env.GOOGLE_CLIENT_ID || null });
