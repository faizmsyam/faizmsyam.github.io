for (const root of document.querySelectorAll('.fms-panes')) {
  const [first] = root.children;
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const min = +(root.dataset.min ?? 110);
  const start = parseFloat(root.style.getPropertyValue('--at')) || 50;
  const bar = Object.assign(document.createElement('div'), { tabIndex: 0, role: 'separator' });
  bar.setAttribute('role', 'separator');
  bar.setAttribute('aria-label', english ? 'Resize panels' : 'Ubah ukuran panel');
  bar.setAttribute('aria-valuemin', 0);
  bar.setAttribute('aria-valuemax', 100);
  first.after(bar);

  const key = root.dataset.key && `fms-panes-${root.dataset.key}`;
  let [at, open] = [start, start];
  try {
    if (key && localStorage.getItem(key) !== null) at = +localStorage.getItem(key);
  } catch {} // storage can be blocked

  const tall = () => root.classList.contains('is-tall');
  const length = () => (tall() ? root.clientHeight : root.clientWidth);
  const limits = () => {
    const low = Math.min(45, (min / length()) * 100);
    return [low, 100 - low];
  };
  const paint = value => {
    root.style.setProperty('--at', `${value.toFixed(2)}%`);
    root.classList.toggle('is-shut', value === 0);
    bar.setAttribute('aria-valuenow', Math.round(value));
  };
  /* Past half of the smallest size the first panel folds away; Enter or a pull brings it back. */
  const settle = (value, glide = true) => {
    const [low, high] = limits();
    at = value < low / 2 ? 0 : Math.min(high, Math.max(low, value));
    if (at) open = at;
    root.classList.toggle('is-gliding', glide);
    paint(at);
    if (glide) setTimeout(() => root.classList.remove('is-gliding'), 700);
    try {
      if (key) localStorage.setItem(key, at.toFixed(2));
    } catch {}
    root.dispatchEvent(new CustomEvent('fms:resize', { bubbles: true, detail: at }));
  };

  let from = null;
  bar.addEventListener('pointerdown', event => {
    if (event.button) return;
    bar.setPointerCapture(event.pointerId);
    bar.classList.add('is-held');
    root.classList.remove('is-gliding');
    from = { pointer: tall() ? event.clientY : event.clientX, at };
  });
  bar.addEventListener('pointermove', event => {
    if (!from) return;
    const value = from.at + (((tall() ? event.clientY : event.clientX) - from.pointer) / length()) * 100;
    const [low, high] = limits();
    // Pulling past the limit gets heavier, like rubber.
    from.now = value < low / 2 ? 0 : value < low ? low - (low - value) * 0.35 : value > high ? high + (value - high) * 0.25 : value;
    paint(from.now);
  });
  const drop = () => {
    bar.classList.remove('is-held');
    if (from?.now !== undefined) settle(from.now);
    from = null;
  };
  bar.addEventListener('pointerup', drop);
  bar.addEventListener('pointercancel', drop);
  bar.addEventListener('dblclick', () => settle(start));
  bar.addEventListener('keydown', event => {
    const step = { ArrowLeft: -4, ArrowUp: -4, ArrowRight: 4, ArrowDown: 4 }[event.key];
    const [low, high] = limits();
    if (step) settle(at === 0 ? (step > 0 ? low : 0) : at + step < low && at > low ? low : at === low && step < 0 ? 0 : at + step);
    else if (event.key === 'Home') settle(low);
    else if (event.key === 'End') settle(high);
    else if (event.key === 'Enter') settle(at ? 0 : open);
    else return;
    event.preventDefault();
  });

  // On a narrow screen the panels stack and the bar lies down.
  new ResizeObserver(() => {
    const flip = root.dataset.stack === 'always' || (root.dataset.stack !== 'never' && root.clientWidth < 420);
    root.classList.toggle('is-tall', flip);
    bar.setAttribute('aria-orientation', flip ? 'horizontal' : 'vertical');
    if (!from) paint(at);
  }).observe(root);
}
