// Progreso de los ejercicios: marcar cada pregunta y cada ejercicio como hecho (se guarda con el resto del progreso)
(() => {
  if (typeof Progreso === 'undefined') return;
  const slug = t => t.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 50);
  const arts = [...document.querySelectorAll('article.ex')];
  arts.forEach(a => { if (!a.id) a.id = 'ex-' + slug(a.querySelector('h3').textContent); });

  // Botones en cada pregunta y al final de cada ejercicio
  for (const a of arts) {
    const qs = [...a.querySelectorAll('ol.rq > li')];
    qs.forEach((li, i) => {
      const b = document.createElement('button');
      b.type = 'button'; b.className = 'q-hecha'; b.dataset.key = a.id + '#' + i;
      b.innerHTML = '<span class="tick" aria-hidden="true"></span><span class="lbl">Hecha</span>';
      li.querySelector('p').prepend(b);
      b.onclick = () => {
        const on = !Progreso.ejOn(b.dataset.key);
        Progreso.ej(b.dataset.key, on);
        if (on && qs.every((_, j) => Progreso.ejOn(a.id + '#' + j)) && !Progreso.ejOn(a.id)) Progreso.ej(a.id, true);
      };
    });
    const pie = document.createElement('div'); pie.className = 'ex-pie';
    pie.innerHTML = '<span class="ex-cnt"></span><button type="button" class="ex-hecho"></button>';
    a.appendChild(pie);
    pie.querySelector('.ex-hecho').onclick = () => {
      const on = !Progreso.ejOn(a.id);
      Progreso.ej(a.id, on);
      if (on) { const nx = arts[arts.indexOf(a) + 1]; if (nx && !Progreso.ejOn(nx.id)) setTimeout(() => nx.scrollIntoView({behavior: 'smooth', block: 'start'}), 250); }
    };
    const chip = document.createElement('span'); chip.className = 'ex-chip';
    a.querySelector('h3').appendChild(chip);
  }

  // Barra de progreso por tema y total
  const secs = [...document.querySelectorAll('section.lesson-card[id^="t"]')];
  for (const s of secs) {
    const h = s.querySelector('h2');
    const bar = document.createElement('div'); bar.className = 'ej-tbar';
    bar.innerHTML = '<div class="ej-track"><i></i></div><span></span>';
    h.after(bar);
  }
  const hero = document.querySelector('.study-hero');
  const tot = document.createElement('div'); tot.className = 'ej-total';
  tot.innerHTML = '<div class="ej-track"><i></i></div><span></span>';
  if (hero) hero.appendChild(tot);

  function pinta() {
    let hechos = 0;
    for (const a of arts) {
      const qs = [...a.querySelectorAll('.q-hecha')];
      let qd = 0;
      for (const b of qs) { const on = Progreso.ejOn(b.dataset.key); b.classList.toggle('on', on); b.setAttribute('aria-pressed', on); if (on) qd++; }
      const done = Progreso.ejOn(a.id);
      if (done) hechos++;
      a.classList.toggle('ex-done', done);
      a.querySelector('.ex-hecho').textContent = done ? '✓ Ejercicio hecho' : 'Marcar ejercicio como hecho';
      a.querySelector('.ex-hecho').classList.toggle('on', done);
      a.querySelector('.ex-cnt').textContent = qs.length ? `${qd}/${qs.length} preguntas hechas` : '';
      a.querySelector('.ex-chip').textContent = done ? '✓ Hecho' : (qd ? `${qd}/${qs.length}` : '');
      a.querySelector('.ex-chip').className = 'ex-chip' + (done ? ' on' : qd ? ' mid' : '');
    }
    for (const s of secs) {
      const as = [...s.querySelectorAll('article.ex')], d = as.filter(a => Progreso.ejOn(a.id)).length;
      const bar = s.querySelector('.ej-tbar');
      bar.querySelector('i').style.width = (as.length ? 100 * d / as.length : 0) + '%';
      bar.querySelector('span').textContent = `${d}/${as.length} ejercicios hechos`;
    }
    tot.querySelector('i').style.width = (100 * hechos / arts.length) + '%';
    tot.querySelector('span').textContent = `Llevas ${hechos} de ${arts.length} ejercicios hechos`;
  }
  Progreso.on(pinta);
})();
