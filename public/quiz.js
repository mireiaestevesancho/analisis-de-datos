{
  const bar = document.querySelector('#simbar');
  const box = document.querySelector('#quiz');
  const head = document.querySelector('#simhead');
  const letters = 'abcdefg';
  let state = null;

  const shuffle = a => { const b = a.slice(); for (let i = b.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [b[i], b[j]] = [b[j], b[i]]; } return b; };
  const esc = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  const temaName = ['', 'Descriptiva', 'Regresión', 'Componentes principales', 'Discriminante', 'Clúster', 'Árboles y random forest'];

  const GROUPS = [['tema', 'Por tema'], ['mix', 'Mezcla por bloque'], [undefined, 'Exámenes reales']];
  const labels = () => {
    const P = Progreso.get();
    bar.innerHTML = GROUPS.map(([g, title]) => `<div class="sg"><span class="sg-t">${title}</span><div>` + SIMS.filter(s => s.group === g).map(s => {
      let extra = '';
      if (s.list) { const r = P.sims[s.id]; if (r && r.best) extra = ` · mejor ${r.best}/${s.list.length}`; }
      else if (s.group === 'tema') { const m = TEMAS_META.find(t => t.n === s.random[0]); const st = Progreso.stats(m.k); extra = ` · ${st.qd}/${st.qt}`; }
      const pressed = state && state.sim.id === s.id;
      const tc = s.group === 'tema' ? ` style="--c:${TEMAS_META.find(t => t.n === s.random[0]).color}"` : '';
      return `<button type="button" data-id="${s.id}" aria-pressed="${pressed}"${tc}>${s.name}${extra}</button>`;
    }).join('') + '</div></div>').join('');
  };

  // Los tests aleatorios guardan su orden: al volver salen igual, con lo que ya habías contestado
  function pick(sim, nuevo) {
    if (sim.list) return sim.list;
    const todas = Object.keys(POOL).filter(k => sim.random.includes(POOL[k].t));
    const saved = Progreso.get().sims[sim.id];
    if (!nuevo && saved && Array.isArray(saved.order)) {
      let ids = saved.order.filter(k => POOL[k] && sim.random.includes(POOL[k].t));
      if (sim.n >= todas.length) ids = ids.concat(shuffle(todas.filter(k => !ids.includes(k))));   // preguntas nuevas, al final
      if (ids.length) return ids;
    }
    const ids = shuffle(todas).slice(0, sim.n);
    Progreso.simSet(sim.id, {order: ids, desde: nuevo ? Date.now() : 0});   // la primera vez se ven también las respuestas que ya tenías
    return ids;
  }

  function score() {
    const done = state.answers.filter(a => a !== null).length;
    const ok = state.answers.filter((a, i) => a === POOL[state.ids[i]].ok).length;
    const n = state.ids.length;
    const nota = (10 * ok / n).toFixed(1).replace('.', ',');
    head.querySelector('.score').innerHTML = `<b>${ok}/${n}</b><span>${done} contestadas · nota ${nota}</span>`;
    head.querySelector('.bar i').style.width = (100 * done / n) + '%';
  }

  // Código y salida de R de la pregunta (como en el examen)
  function salida(qid, q) {
    const o = (typeof SIM_OUT !== 'undefined') ? SIM_OUT[qid] : null;
    if (!o && !q.code) return '';
    if (!o) return `<details class="qcode"><summary>Código R</summary><pre>${esc(q.code)}</pre></details>`;
    const nota = o.ldaplus ? '<p class="rnote">ldaPlus no está disponible aquí: su salida está calculada con R base (MASS) y da los mismos números. El signo de cada función discriminante es arbitrario.</p>'
      : o.sin_datos ? '<p class="rnote">Faltan los datos de este ejercicio: se muestran los resultados de la tarea.</p>' : '';
    return `<div class="rbox"><div class="rbox-h"><span>Código y salida de R</span></div><pre class="r">${esc(q.code)}</pre><pre class="rout-o">${esc(o.out)}</pre></div>${nota}`;
  }

  function render(id, nuevo) {
    const sim = SIMS.find(s => s.id === id) || SIMS[0];
    const ids = pick(sim, nuevo);
    state = {sim, ids, answers: ids.map(() => null)};
    head.innerHTML = `<h2>${sim.name}</h2><p>${sim.desc}</p>
      <div class="score"></div><div class="bar"><i style="width:0"></i></div>
      <div class="actions"><button type="button" id="again">${sim.list ? 'Empezar de nuevo' : (sim.n >= 99 ? 'Barajar y empezar de nuevo' : 'Otras preguntas')}</button></div>`;
    head.querySelector('#again').addEventListener('click', () => { if (sim.list) { Progreso.resetSim(sim.id); render(sim.id); } else render(sim.id, true); });
    box.innerHTML = ids.map((qid, i) => {
      const q = POOL[qid];
      const other = (SRC[qid] || []).filter(n => n !== sim.name);
      return `<article class="q" id="q${i}">
        <div class="qh"><span>Pregunta ${i + 1} · ${temaName[q.t]}</span><span>${sim.list ? '' : (SRC[qid] || []).join(' · ')}</span></div>
        <div class="qt">${q.q}</div>
        ${salida(qid, q)}
        <div class="quiz-options">${q.opts.map((o, j) => `<button type="button" class="option" data-q="${i}" data-o="${j}">${letters[j]}) ${o}</button>`).join('')}</div>
        <div class="feedback" aria-live="polite"></div>
        ${other.length && sim.list ? `<p class="src">También en: ${other.join(' · ')}</p>` : ''}
      </article>`;
    }).join('');
    if (window.renderMathInElement) renderMathInElement(box, {delimiters: [{left: '\\(', right: '\\)', display: false}], throwOnError: false});
    labels();
    const saved = Progreso.get().sims[sim.id];
    if (sim.list && saved && saved.ans && saved.ans.length === ids.length) saved.ans.forEach((o, i) => { if (o !== null) apply(i, o); });
    if (!sim.list) {
      const desde = (saved && saved.desde) || 0, Q = Progreso.get().q;
      ids.forEach((qid, i) => { const r = Q[qid]; if (r && (r.t || 0) >= desde && r.a !== undefined && r.a !== null) apply(i, r.a); });
    }
    score();
    if (location.hash !== '#' + sim.id) history.replaceState(null, '', '#' + sim.id);
  }

  function apply(i, o) {
    const q = POOL[state.ids[i]];
    state.answers[i] = o;
    const art = box.querySelector('#q' + i);
    for (const x of art.querySelectorAll('.option')) {
      x.disabled = true;
      if (+x.dataset.o === q.ok) x.classList.add('correct');
      else if (+x.dataset.o === o) x.classList.add('incorrect');
    }
    art.querySelector('.feedback').innerHTML = `<p><b>${o === q.ok ? 'Correcto.' : 'No. La respuesta es ' + letters[q.ok] + ') ' + q.opts[q.ok] + '.'}</b></p>
      <div class="why">${q.why}</div>`;
    if (window.renderMathInElement) renderMathInElement(art, {delimiters: [{left: '\\(', right: '\\)', display: false}], throwOnError: false});
  }

  box.addEventListener('click', e => {
    const b = e.target.closest('.option');
    if (!b || b.disabled) return;
    const i = +b.dataset.q, o = +b.dataset.o, qid = state.ids[i];
    apply(i, o);
    Progreso.answer(qid, o, o === POOL[qid].ok);
    if (!state.sim.list) labels();
    if (state.sim.list) {
      const ok = state.answers.filter((a, k) => a === POOL[state.ids[k]].ok).length;
      Progreso.simAnswers(state.sim.id, state.answers, ok, state.ids.length);
      labels();
    }
    score();
  });

  bar.addEventListener('click', e => {
    const b = e.target.closest('button');
    if (b) { render(b.dataset.id); head.scrollIntoView({block: 'start'}); }
  });

  const fromHash = () => render((location.hash || '#b1').slice(1));
  window.addEventListener('hashchange', () => { if (!state || location.hash.slice(1) !== state.sim.id) fromHash(); });
  fromHash();
  window.addEventListener('load', () => { if (window.renderMathInElement) renderMathInElement(box, {delimiters: [{left: '\\(', right: '\\)', display: false}], throwOnError: false}); });
}
