{
  // Fórmulas con KaTeX si la librería está cargada (las de los temas ya vienen dibujadas)
  const math = () => {
    if (window.renderMathInElement) renderMathInElement(document.querySelector('#contenido'), {
      delimiters: [{left: '$$', right: '$$', display: true}, {left: '\\(', right: '\\)', display: false}], throwOnError: false});
  };
  if (document.readyState === 'complete') math(); else window.addEventListener('load', math);

  // Botón Copiar en cada bloque de código
  for (const pre of document.querySelectorAll('pre.r')) {
    const box = document.createElement('div');
    box.className = 'codebox';
    pre.replaceWith(box);
    box.append(pre);
    const b = document.createElement('button');
    b.type = 'button'; b.className = 'copy'; b.textContent = 'Copiar';
    b.addEventListener('click', async () => {
      try { await navigator.clipboard.writeText(pre.innerText); b.textContent = 'Copiado'; }
      catch (e) { b.textContent = 'Selecciona y copia'; }
      setTimeout(() => { b.textContent = 'Copiar'; }, 1600);
    });
    box.append(b);
  }

  // Scripts completos bajo demanda
  for (const d of document.querySelectorAll('details[data-src]')) {
    d.addEventListener('toggle', async () => {
      if (!d.open || d.dataset.loaded) return;
      const pre = d.querySelector('pre');
      try { const r = await fetch(d.dataset.src); pre.textContent = await r.text(); d.dataset.loaded = '1'; }
      catch (e) { pre.textContent = 'No se ha podido cargar el archivo. Ábrelo desde la página Datos y código.'; }
    });
  }

  // Barra de lectura
  const rb = document.querySelector('.readbar i');
  if (rb) {
    const onScroll = () => {
      const h = document.documentElement;
      const p = h.scrollHeight > h.clientHeight ? h.scrollTop / (h.scrollHeight - h.clientHeight) : 0;
      rb.style.width = (100 * p).toFixed(1) + '%';
    };
    addEventListener('scroll', onScroll, {passive: true}); onScroll();
  }

  // Descarga de apuntes: con el permiso de descargas de Claude si está; si no (Cloudflare), descarga normal del PDF
  let dl = null;
  if (window.claude && claude.use) claude.use('downloads').then(x => { dl = x; }).catch(() => {});
  for (const b of document.querySelectorAll('.dl')) {
    b.addEventListener('click', async () => {
      const url = b.dataset.pdf, name = b.dataset.name || url.split('/').pop();
      const old = b.textContent;
      if (dl) {
        try {
          b.textContent = 'Preparando…';
          const blob = await (await fetch(url)).blob();
          await dl.save({filename: name, data: blob});
          b.textContent = 'Descargado';
        } catch (e) {
          b.textContent = old;
          if (!e || e.code !== 'declined') window.open(url, '_blank');
        }
        setTimeout(() => { b.textContent = old; }, 2000);
        return;
      }
      const a = document.createElement('a');
      a.href = url; a.download = name; a.target = '_blank'; a.rel = 'noopener';
      document.body.append(a); a.click(); a.remove();
    });
  }

  // Progreso del tema
  const k = location.pathname.split('/').pop().replace('.html', '');
  const meta = (typeof TEMAS_META !== 'undefined') ? TEMAS_META.find(t => t.k === k) : null;
  if (meta && typeof Progreso !== 'undefined') {
    for (const sid of meta.secs) {
      const sec = document.getElementById(sid);
      if (!sec) continue;
      const b = document.createElement('button');
      b.type = 'button'; b.className = 'done-btn'; b.dataset.sec = sid;
      b.addEventListener('click', () => {
        const on = !Progreso.secOn(k, sid);
        Progreso.sec(k, sid, on);
        if (on) {
          const i = meta.secs.indexOf(sid), next = meta.secs[i + 1];
          const t = next ? document.getElementById(next) : document.getElementById('fin');
          if (t) setTimeout(() => t.scrollIntoView({behavior: matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth', block: 'start'}), 250);
        }
      });
      const row = document.createElement('div');
      row.className = 'done-row';
      row.append(b);
      sec.append(row);
    }
    let last = null;
    const draw = () => {
      const s = Progreso.stats(k);
      for (const b of document.querySelectorAll('.done-btn')) {
        const on = Progreso.secOn(k, b.dataset.sec);
        b.setAttribute('aria-pressed', String(on));
        b.textContent = on ? 'Apartado hecho ✓' : 'Marcar apartado como hecho';
        document.getElementById(b.dataset.sec).classList.toggle('is-done', on);
      }
      for (const a of document.querySelectorAll('.steps-nav a')) a.classList.toggle('on', Progreso.secOn(k, a.dataset.sec));
      for (const tp of document.querySelectorAll('.tprog')) {
        tp.querySelector('i').style.width = s.pct + '%';
        tp.querySelector('.tp-txt').textContent = `${s.pct} % · ${s.sd}/${s.st} apartados · ${s.qd}/${s.qt} preguntas de examen`;
      }
      const fp = document.querySelector('.fin-pct');
      if (fp) {
        fp.textContent = s.pct + ' %';
        document.querySelector('.fin-txt').textContent = s.pct >= 100 ? '¡Tema completado!' : (s.sd < s.st ? `te quedan ${s.st - s.sd} apartados` : `te quedan ${s.qt - s.qd} preguntas del test`);
        document.querySelector('.finish').classList.toggle('complete', s.pct >= 100);
      }
      if (last !== null && last < 100 && s.pct >= 100) document.body.classList.add('party');
      last = s.pct;
    };
    Progreso.on(draw);
  }
}
{
  // Comprobaciones rápidas
  for (const c of document.querySelectorAll('.check')) {
    const ok = +c.dataset.ok;
    const bs = [...c.querySelectorAll('button')];
    bs.forEach((b, i) => b.addEventListener('click', () => {
      bs.forEach((x, j) => { x.disabled = true; if (j === ok) x.classList.add('correct'); else if (j === i) x.classList.add('incorrect'); });
      c.classList.add('answered');
      const e = c.querySelector('.exp');
      if (e && !e.dataset.p) { e.dataset.p = 1; e.innerHTML = '<b>' + (i === ok ? 'Correcto.' : 'No exactamente.') + '</b> ' + e.innerHTML; }
    }));
  }
}
{
  for (const b of document.querySelectorAll('.copy-all')) {
    b.addEventListener('click', async () => {
      const code = b.closest('.lines').dataset.code;
      try { await navigator.clipboard.writeText(code); b.textContent = 'Copiado'; }
      catch (e) { b.textContent = 'No se pudo copiar'; }
      setTimeout(() => { b.textContent = 'Copiar código'; }, 1600);
    });
  }
}
