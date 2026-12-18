// Progreso del estudiante: se guarda en el navegador y, si inicia sesión con Google, en el servidor (Cloudflare).
// Dentro de Claude, sin servidor, usa la cuenta de Claude si la plataforma lo permite.
const Progreso = (() => {
  const KEY = 'ad-progreso-v1';
  const vacio = () => ({v: 1, q: {}, sims: {}, temas: {}, secs: {}, ej: {}, t: 0});
  let P = vacio();
  let db = null, uid = null, timer = null, nube = false, yo = null;
  const subs = [];

  try { const s = localStorage.getItem(KEY); if (s) P = Object.assign(vacio(), JSON.parse(s)); } catch (e) {}

  const notify = () => subs.forEach(f => { try { f(P); } catch (e) {} });
  const estado = txt => { for (const el of document.querySelectorAll('[data-sync]')) el.textContent = txt; };

  // Une dos progresos quedándose con lo más reciente de cada cosa
  function merge(a, b) {
    const r = vacio();
    for (const k of ['q', 'temas', 'sims', 'secs', 'ej']) {
      r[k] = Object.assign({}, a[k]);
      for (const [id, v] of Object.entries(b[k] || {})) {
        const cur = r[k][id];
        if (!cur || (v && (v.t || 0) > (cur.t || 0))) r[k][id] = v;
      }
    }
    r.t = Math.max(a.t || 0, b.t || 0);
    return r;
  }

  async function subir() {
    if (nube) {
      const r = await fetch('api/progreso', {method: 'PUT', headers: {'content-type': 'application/json'}, body: JSON.stringify(P), credentials: 'same-origin'});
      if (r.status === 401) { nube = false; yo = null; pintarCuenta(); location.href = '/entrar?volver=' + encodeURIComponent(location.pathname); throw new Error('sesión caducada'); }
      if (!r.ok) throw new Error('error ' + r.status);
      estado('Guardado en tu cuenta de Google');
    } else if (db && uid) {
      await db.doc('data/users/' + uid + '/progreso').set({json: JSON.stringify(P)});
      estado('Guardado en tu cuenta de Claude');
    }
  }

  function save() {
    P.t = Date.now();
    try { localStorage.setItem(KEY, JSON.stringify(P)); } catch (e) {}
    notify();
    if (nube || (db && uid)) {
      clearTimeout(timer);
      estado('Guardando…');
      timer = setTimeout(() => { timer = null; subir().catch(() => estado('Guardado en este navegador')); }, 250);
    }
  }

  // Si quedaba algo por subir y se sale de la página, se sube ya (sin perder el último cambio)
  function vaciar() {
    if (!timer) return;
    clearTimeout(timer); timer = null;
    if (nube) {
      try { fetch('api/progreso', {method: 'PUT', headers: {'content-type': 'application/json'}, body: JSON.stringify(P), credentials: 'same-origin', keepalive: true}); } catch (e) {}
    } else if (db && uid) {
      subir().catch(() => {});
    }
  }
  addEventListener('pagehide', vaciar);
  document.addEventListener('visibilitychange', () => { if (document.visibilityState === 'hidden') vaciar(); });

  // ---- Cuenta de Google (solo cuando la web está en Cloudflare con /api) ----
  let gisListo = null;
  function cargarGIS() {
    if (gisListo) return gisListo;
    gisListo = new Promise((ok, ko) => {
      const s = document.createElement('script');
      s.src = 'https://accounts.google.com/gsi/client'; s.async = true;
      s.onload = ok; s.onerror = ko; document.head.appendChild(s);
    });
    return gisListo;
  }

  function cajaCuenta() {
    let c = document.getElementById('cuenta');
    if (c) return c;
    const pie = document.querySelector('.sidebar-footer');
    if (!pie) return null;
    c = document.createElement('div'); c.id = 'cuenta'; c.className = 'cuenta';
    pie.parentNode.insertBefore(c, pie);
    return c;
  }

  function pintarCuenta(clientId) {
    const c = cajaCuenta();
    if (!c) return;
    const esc = t => String(t || '').replace(/[&<>"']/g, m => ({'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[m]));
    if (yo) {
      const ini = (yo.nombre || yo.email || '?').trim().charAt(0).toUpperCase();
      c.innerHTML = '<div class="cu-yo">' + (yo.foto ? '<img src="' + esc(yo.foto) + '" alt="" referrerpolicy="no-referrer">' : '<span class="cu-ini">' + esc(ini) + '</span>') +
        '<span class="cu-n"><b>' + esc(yo.nombre || yo.email) + '</b><small data-sync>Guardado en tu cuenta de Google</small></span></div>' +
        '<button type="button" class="cu-salir">Cerrar sesión</button>';
      c.querySelector('.cu-salir').onclick = async () => {
        try { await fetch('api/auth/salir', {method: 'POST', credentials: 'same-origin'}); } catch (e) {}
        try { google.accounts.id.disableAutoSelect(); } catch (e) {}
        nube = false; yo = null; pintarCuenta(clientId); estado('Guardado en este navegador');
        location.href = '/entrar';
      };
    } else if (clientId) {
      c.innerHTML = '<p class="cu-txt">Entra con Google para guardar tu progreso en cualquier dispositivo.</p><div class="cu-btn"></div>';
      cargarGIS().then(() => {
        google.accounts.id.initialize({client_id: clientId, callback: alEntrar, ux_mode: 'popup', use_fedcm_for_prompt: true});
        google.accounts.id.renderButton(c.querySelector('.cu-btn'), {theme: 'outline', size: 'large', text: 'signin_with', shape: 'pill', locale: 'es', width: 230});
      }).catch(() => { c.querySelector('.cu-txt').textContent = 'No se ha podido cargar el acceso con Google.'; });
    } else c.innerHTML = '';
    pintarCuenta.clientId = clientId;
  }

  async function alEntrar(resp) {
    try {
      const r = await fetch('api/auth/google', {method: 'POST', headers: {'content-type': 'application/json'}, body: JSON.stringify({credential: resp.credential}), credentials: 'same-origin'});
      if (!r.ok) throw new Error();
      yo = (await r.json()).usuario;
      await unirConServidor();
    } catch (e) { estado('No se ha podido iniciar sesión'); }
  }

  // Junta lo guardado en este navegador con lo del servidor y sube el resultado
  async function unirConServidor() {
    const r = await fetch('api/progreso', {credentials: 'same-origin'});
    if (!r.ok) { yo = null; pintarCuenta(pintarCuenta.clientId); return; }
    const d = await r.json();
    if (d.progreso) P = merge(P, d.progreso);
    nube = true;
    try { localStorage.setItem(KEY, JSON.stringify(P)); } catch (e) {}
    pintarCuenta(pintarCuenta.clientId);
    notify();
    await subir();
  }

  async function conectarNube() {
    let cfg;
    try {
      const r = await fetch('api/config', {credentials: 'same-origin'});
      if (!r.ok || !(r.headers.get('content-type') || '').includes('json')) return false;
      cfg = await r.json();
    } catch (e) { return false; }
    try {
      const r = await fetch('api/yo', {credentials: 'same-origin'});
      yo = r.ok ? (await r.json()).usuario : null;
    } catch (e) { yo = null; }
    pintarCuenta(cfg.googleClientId);
    if (yo) { try { await unirConServidor(); } catch (e) { estado('Guardado en este navegador'); } }
    return true;
  }

  async function conectar() {
    estado('Guardado en este navegador');
    if (!window.claude || !claude.use) { await conectarNube(); return; }
    try {
      const [d, u] = await Promise.all([claude.use('db'), claude.use('user')]);
      if (!d || !u) return;
      const id = await u.id();
      if (!id) return;
      const snap = await d.doc('data/users/' + id + '/progreso').get();
      if (snap.exists && !(snap.metadata && snap.metadata.fromCache)) {
        try { P = merge(P, JSON.parse(snap.data().json || '{}')); } catch (e) {}
      }
      db = d; uid = id;
      try { localStorage.setItem(KEY, JSON.stringify(P)); } catch (e) {}
      notify();
      await d.doc('data/users/' + id + '/progreso').set({json: JSON.stringify(P)});
      estado('Guardado en tu cuenta de Claude');
    } catch (e) { db = null; uid = null; estado('Guardado en este navegador'); }
  }

  const api = {
    get: () => P,
    usuario: () => yo,
    on: f => { subs.push(f); f(P); },
    answer(qid, a, ok) { P.q[qid] = {a, ok, t: Date.now()}; save(); },
    simAnswers(simId, ans, ok, n) {
      const prev = P.sims[simId] || {};
      const done = ans.filter(x => x !== null).length;
      P.sims[simId] = {ans, ok, n, done, best: Math.max(prev.best || 0, done === n ? ok : 0), t: Date.now()};
      save();
    },
    // Tests aleatorios: guardar su orden y desde cuándo cuentan las respuestas mostradas
    simSet(simId, obj) { P.sims[simId] = Object.assign({}, P.sims[simId], obj, {t: Date.now()}); save(); },
    resetSim(simId) { const s = P.sims[simId]; if (s) { P.sims[simId] = {best: s.best || 0, t: Date.now()}; save(); } },
    tema(k, on) { P.temas[k] = {on, t: Date.now()}; save(); },
    sec(k, sid, on) { P.secs[k + '#' + sid] = {on, t: Date.now()}; save(); },
    secOn: (k, sid) => !!(P.secs[k + '#' + sid] && P.secs[k + '#' + sid].on),
    // Ejercicios: el ejercicio entero (id) y cada pregunta (id#n)
    ej(id, on) { P.ej = P.ej || {}; P.ej[id] = {on, t: Date.now()}; save(); },
    ejOn: id => !!(P.ej && P.ej[id] && P.ej[id].on),
    // Avance de un tema: 60 % apartados marcados + 40 % preguntas de examen del tema contestadas
    stats(k) {
      const m = (typeof TEMAS_META !== 'undefined') ? TEMAS_META.find(t => t.k === k) : null;
      if (!m) return {pct: 0};
      const sd = m.secs.filter(s => api.secOn(k, s)).length;
      const qs = (typeof POOL !== 'undefined') ? Object.keys(POOL).filter(id => POOL[id].t === m.n) : [];
      const qd = qs.filter(id => P.q[id]).length, qok = qs.filter(id => P.q[id] && P.q[id].ok).length;
      const pct = qs.length ? Math.round(100 * (0.6 * sd / m.secs.length + 0.4 * qd / qs.length)) : Math.round(100 * sd / m.secs.length);
      return {pct, sd, st: m.secs.length, qd, qt: qs.length, qok};
    },
    exportar: () => btoa(unescape(encodeURIComponent(JSON.stringify(P)))),
    importar(code) {
      const obj = JSON.parse(decodeURIComponent(escape(atob(code.trim()))));
      if (!obj || obj.v !== 1) throw new Error('código no válido');
      P = merge(P, obj); save();
    },
    borrar() { P = vacio(); save(); }
  };
  setTimeout(conectar, 0);
  return api;
})();
