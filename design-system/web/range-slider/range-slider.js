for (const root of document.querySelectorAll('.fms-range')) {
  const rail = root.querySelector('.fms-range-rail');
  const [low, high] = rail.querySelectorAll('input');
  const { gap = 0, prefix = '', suffix = '', bars } = root.dataset;
  const format = new Intl.NumberFormat(root.closest('[lang]')?.lang || 'id');
  const show = n => `${prefix}${format.format(n)}${suffix}`;
  const [min, max] = [+low.min, +low.max];
  const text = document.createElement('output');
  const chart = Object.assign(document.createElement('div'), { className: 'fms-range-bars', ariaHidden: true });
  rail.before(text);

  /* Optional: how many items sit at each price. The bars inside the range light up. */
  const counts = bars ? bars.split(/[\s,]+/).map(Number) : [];
  if (counts.length) {
    const top = Math.max(...counts);
    for (const n of counts) {
      const bar = document.createElement('i');
      bar.style.setProperty('--v', (n / top) * 100);
      chart.append(bar);
    }
    rail.before(chart);
  }

  const paint = () => {
    const [a, b] = [low, high].map(input => (input.value - min) / (max - min));
    rail.style.setProperty('--a', a);
    rail.style.setProperty('--b', b);
    [...chart.children].forEach((bar, i) => {
      const middle = (i + 0.5) / counts.length;
      bar.classList.toggle('is-in', middle >= a && middle <= b);
    });
    text.textContent = `${show(+low.value)} \u2013 ${show(+high.value)}`;
    for (const input of [low, high]) input.setAttribute('aria-valuetext', show(+input.value));
    // Where both handles meet at the end, the lower one must stay reachable.
    low.style.zIndex = a > 0.9 ? 2 : 1;
  };
  rail.addEventListener('input', event => {
    if (event.target === low) low.value = Math.min(+low.value, +high.value - gap);
    else high.value = Math.max(+high.value, +low.value + +gap);
    paint();
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: { min: +low.value, max: +high.value } }));
  });
  rail.addEventListener('pointerdown', () => root.classList.add('is-held'));
  for (const type of ['pointerup', 'pointercancel']) addEventListener(type, () => root.classList.remove('is-held'));
  paint();
}
