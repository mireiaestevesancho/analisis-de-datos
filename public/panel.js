{
  const $ = id => document.getElementById(id);
  const nPool = Object.keys(POOL).length;
  const draw = P => {
    // Tarjetas de tema y avance global
    let sum = 0, next = null;
    for (const m of TEMAS_META) {
      const s = Progreso.stats(m.k);
      sum += s.pct;
      const t = document.querySelector(`.ttile[data-tema="${m.k}"]`);
      if (t) {
        t.querySelector('.bar i').style.width = s.pct + '%';
        t.querySelector('.tt-pct').textContent = s.pct + ' %';
        t.querySelector('.tt-cta').textContent = s.pct >= 100 ? 'Completado ✓ · repasar' : s.pct > 0 ? 'Continuar →' : 'Empezar →';
        t.classList.toggle('complete', s.pct >= 100);
      }
      if (s.pct < 100 && (!next || (s.pct > 0 && next.s.pct === 0))) next = {m, s};
    }
    const g = Math.round(sum / TEMAS_META.length);
    $('g-ring').style.setProperty('--p', g);
    $('g-pct').textContent = g + ' %';
    const qs = Object.keys(P.q).filter(k => POOL[k]);
    const ok = qs.filter(k => P.q[k].ok).length;
    if (!next) { $('g-title').textContent = '¡Has completado los seis temas!'; $('g-next').textContent = 'Hacer un simulacro'; $('g-next').href = 'simulacros.html#b1'; }
    else {
      $('g-title').textContent = next.s.pct > 0 ? `Sigue con el tema ${next.m.n}: ${next.m.short}` : (g === 0 ? 'Empieza por el tema 0: R desde cero' : `Siguiente: tema ${next.m.n}, ${next.m.short}`);
      $('g-next').textContent = next.s.pct > 0 || g > 0 ? 'Continuar' : 'Empezar';
      $('g-next').href = next.m.k + '.html';
    }
    $('g-sub').textContent = `${qs.length}/${nPool} preguntas de examen · ${qs.length ? Math.round(100 * ok / qs.length) + ' % de acierto' : 'aún sin empezar'}`;

    // Panel de progreso
    const done = TEMAS_META.filter(m => Progreso.stats(m.k).pct >= 100).length;
    $('p-temas').textContent = done + '/' + TEMAS_META.length;
    $('p-preg').textContent = qs.length + '/' + nPool;
    $('p-acierto').textContent = qs.length ? Math.round(100 * ok / qs.length) + ' %' : '–';
    $('p-sims').innerHTML = SIMS.filter(s => s.list).map(s => {
      const r = P.sims[s.id] || {}, n = s.list.length, d = r.done || 0;
      return `<a href="simulacros.html#${s.id}"><span>${s.name}</span><span class="bar"><i style="width:${100 * d / n}%"></i></span><small>${d}/${n} hechas${r.best ? ' · mejor nota ' + (10 * r.best / n).toFixed(1).replace('.', ',') : ''}</small></a>`;
    }).join('');
  };
  Progreso.on(draw);
  $('p-copy').addEventListener('click', async () => {
    const code = Progreso.exportar();
    try { await navigator.clipboard.writeText(code); $('p-msg').textContent = 'Código copiado.'; }
    catch (e) { $('p-code').value = code; $('p-code').select(); $('p-msg').textContent = 'Tu código está en el cuadro: cópialo a mano.'; }
  });
  $('p-load').addEventListener('click', () => {
    try { Progreso.importar($('p-code').value); $('p-msg').textContent = 'Progreso cargado.'; $('p-code').value = ''; }
    catch (e) { $('p-msg').textContent = 'Ese código no es válido.'; }
  });
  let armed = false;
  $('p-reset').addEventListener('click', () => {
    if (!armed) { armed = true; $('p-reset').textContent = 'Pulsa otra vez para borrar'; setTimeout(() => { armed = false; $('p-reset').textContent = 'Borrar mi progreso'; }, 4000); return; }
    Progreso.borrar(); armed = false; $('p-reset').textContent = 'Borrar mi progreso'; $('p-msg').textContent = 'Progreso borrado.';
  });
}
