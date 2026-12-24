for (const root of document.querySelectorAll('.fms-compare')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const names = [...root.querySelectorAll('span')].map(name => name.textContent);
  const range = Object.assign(document.createElement('input'), { type: 'range', min: 0, max: 100, step: 1, value: root.dataset.at ?? 50 });
  range.setAttribute('aria-label', english ? 'Drag to compare' : 'Geser untuk membandingkan');
  const line = document.createElement('i');
  line.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 7l-5 5 5 5"/><path d="M15 7l5 5-5 5"/></svg>';
  root.append(range, line);

  const paint = at => {
    root.style.setProperty('--at', `${at}%`);
    root.classList.toggle('is-low', at < 24);
    root.classList.toggle('is-high', at > 76);
    range.setAttribute('aria-valuetext', `${names[0] ?? ''} ${Math.round(at)}%, ${names[1] ?? ''} ${100 - Math.round(at)}%`);
  };
  range.addEventListener('input', () => paint(+range.value));

  /* The whole picture is the handle, not only the knob. */
  let held = false;
  const follow = event => {
    const box = root.getBoundingClientRect();
    const at = Math.min(100, Math.max(0, ((event.clientX - box.left) / box.width) * 100));
    range.value = at;
    paint(at);
  };
  root.addEventListener('pointerdown', event => {
    if (event.button) return;
    held = true;
    root.setPointerCapture(event.pointerId);
    root.classList.add('is-held');
    follow(event);
  });
  root.addEventListener('pointermove', event => held && follow(event));
  for (const type of ['pointerup', 'pointercancel'])
    root.addEventListener(type, () => {
      if (held) root.dispatchEvent(new CustomEvent('fms:compare', { bubbles: true, detail: +range.value }));
      held = false;
      root.classList.remove('is-held');
      range.focus({ preventScroll: true }); // the arrow keys carry on from here
    });
  paint(+range.value);
}
