for (const root of document.querySelectorAll('.fms-flow')) {
  const steps = [...root.children];
  const lang = (root.closest('[lang]')?.lang || 'id').startsWith('en') ? 'en' : 'id';
  const words = lang === 'en'
    ? { yes: 'Approve', no: 'Reject', why: 'Why is it rejected?', send: 'Reject', cancel: 'Cancel', now: 'Waiting for a decision', today: t => `Today, ${t}`, stopped: 'Not needed' }
    : { yes: 'Setujui', no: 'Tolak', why: 'Kenapa ditolak?', send: 'Tolak', cancel: 'Batal', now: 'Menunggu keputusan', today: t => `Hari ini, ${t}`, stopped: 'Tidak dilanjutkan' };
  const marks = { ok: 'm5.500 12.500 4.500 4.500 8.500-10', bad: 'm7 7 10 10m0-10L7 17' };
  const dots = steps.map(step => {
    const dot = Object.assign(document.createElement('span'), { className: 'fms-flow-dot' });
    dot.setAttribute('aria-hidden', true);
    step.prepend(dot);
    return dot;
  });
  const paint = () =>
    steps.forEach((step, i) => {
      const { state } = step.dataset;
      dots[i].innerHTML = marks[state] ? `<svg viewBox="0 0 24 24"><path d="${marks[state]}"/></svg>` : i + 1;
      state === 'now' ? step.setAttribute('aria-current', 'step') : step.removeAttribute('aria-current');
    });

  const decide = (step, state, note) => {
    const i = steps.indexOf(step);
    const time = words.today(new Date().toLocaleTimeString(lang === 'id' ? 'id' : 'en', { hour: '2-digit', minute: '2-digit' }));
    step.dataset.state = state;
    step.classList.add('is-fresh');
    step.querySelector('form')?.remove();
    step.querySelector('time').textContent = time;
    if (note) step.querySelector('p').append(Object.assign(document.createElement('q'), { textContent: note }));
    root.classList.toggle('is-stopped', state === 'bad');
    const next = steps[i + 1];
    paint();
    if (state === 'bad') for (const rest of steps.slice(i + 1)) rest.querySelector('time').textContent = words.stopped;
    else if (next)
      setTimeout(() => {
        next.dataset.state = 'now';
        next.classList.add('is-fresh');
        next.querySelector('time').textContent = words.now;
        paint();
        ask(next);
      }, 480); // once the pipe has filled
    step.tabIndex = -1;
    step.focus({ preventScroll: true });
    root.dispatchEvent(new CustomEvent('fms:decide', { bubbles: true, detail: { step: i, approved: state === 'ok', note: note ?? '' } }));
  };
  /* Only the reader's own step has buttons, and saying no needs a reason. */
  const ask = step => {
    if (step.dataset.state !== 'now' || !step.querySelector('[data-me]')) return;
    const form = document.createElement('form');
    const choose = () => (form.innerHTML = `<button type="button" value="ok">${words.yes}</button><button type="button" value="no">${words.no}</button>`);
    choose();
    form.addEventListener('click', event => {
      const { value } = event.target.closest('button') ?? {};
      if (value === 'ok') decide(step, 'ok');
      if (value === 'back') {
        choose();
        form.querySelector('[value="no"]').focus();
      }
      if (value === 'no') {
        form.innerHTML = `<input required aria-label="${words.why}" placeholder="${words.why}"><button type="submit" value="send">${words.send}</button><button type="button" value="back">${words.cancel}</button>`;
        form.querySelector('input').focus();
      }
    });
    form.addEventListener('submit', event => {
      event.preventDefault();
      const reason = form.querySelector('input').value.trim();
      if (reason) decide(step, 'bad', reason);
    });
    step.append(form);
  };
  paint();
  steps.forEach(ask);
  const fit = () => root.classList.toggle('is-wide', root.clientWidth >= steps.length * 158);
  fit();
  new ResizeObserver(fit).observe(root);
}
