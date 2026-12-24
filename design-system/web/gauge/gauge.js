for (const root of document.querySelectorAll('.fms-gauge')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const [min, max] = [+(root.dataset.min ?? 0), +(root.dataset.max ?? 100)];
  const stops = [min, ...(root.dataset.zones ?? '').split(',').filter(Boolean).map(Number), max];
  const names = (root.dataset.labels ?? '').split(',').filter(Boolean);
  const share = value => Math.min(1, Math.max(0, (value - min) / (max - min)));
  const title = root.querySelector('p').textContent.trim();
  const calm = matchMedia('(prefers-reduced-motion: reduce)');

  /* A half circle from left to right, with a small gap between the zones. */
  const point = f => [100 - 80 * Math.cos(Math.PI * f), 100 - 80 * Math.sin(Math.PI * f)].map(n => n.toFixed(2)).join(' ');
  const gap = +getComputedStyle(root).getPropertyValue('--motion') > 0 ? 0.052 : 0.006;
  const arcs = stops.slice(1).map((end, i) => {
    const [a, z] = [share(stops[i]) + (i ? gap : 0), share(end) - (i < stops.length - 2 ? gap : 0)];
    // Two zones are good and bad, three have a middle.
    const zone = stops.length === 3 && i === 1 ? 2 : Math.min(i, 2);
    return `<path data-zone="${zone}" d="M${point(a)}A80 80 0 0 1 ${point(Math.max(a, z))}"/>`;
  });
  root.insertAdjacentHTML('afterbegin', `<svg viewBox="0 0 200 114" aria-hidden="true">${arcs.join('')}<g><polygon points="96.500,100 99.200,38 100.800,38 103.500,100"/></g><circle cx="100" cy="100" r="10"/></svg><b aria-hidden="true"></b>`);
  const [svg, number, label] = root.children;
  root.setAttribute('role', 'meter');
  root.setAttribute('aria-valuemin', min);
  root.setAttribute('aria-valuemax', max);
  root.setAttribute('aria-label', title);

  /* The needle is a spring: it shoots past, comes back, and settles. */
  let [at, speed, frame] = [min, 0, 0];
  const draw = () => {
    svg.style.setProperty('--turn', `${(share(at) * 180 - 90).toFixed(2)}deg`);
    number.firstChild.data = Math.round(at).toLocaleString(english ? 'en' : 'id');
  };
  const set = () => {
    const value = Math.min(max, Math.max(min, +root.dataset.value || 0));
    const zone = Math.max(0, stops.findLastIndex((stop, i) => i < stops.length - 1 && value >= stop));
    [...svg.querySelectorAll('path')].forEach((arc, i) => arc.classList.toggle('is-on', i === zone));
    const unit = root.dataset.unit ?? '';
    number.innerHTML = ' ';
    if (unit) number.append(Object.assign(document.createElement('small'), { textContent: unit }));
    label.replaceChildren(title, ...(names[zone] ? [': ', Object.assign(document.createElement('strong'), { textContent: names[zone] })] : []));
    root.setAttribute('aria-valuenow', value);
    root.setAttribute('aria-valuetext', `${value.toLocaleString(english ? 'en' : 'id')}${unit}${names[zone] ? `, ${names[zone]}` : ''}`);
    const lively = +getComputedStyle(root).getPropertyValue('--motion') > 0;
    cancelAnimationFrame(frame);
    let before = performance.now();
    const step = now => {
      // Counted in sixtieths of a second, so a 120 Hz screen moves at the same pace.
      const k = Math.min(3, Math.max(0, now - before) * 0.06);
      before = now;
      speed = (speed + (value - at) * (lively ? 0.045 : 0.09) * k) * (lively ? 0.86 : 0.6) ** k;
      at += speed * k;
      const still = Math.abs(value - at) < (max - min) / 2000 && Math.abs(speed) < (max - min) / 2000;
      if (still) [at, speed] = [value, 0];
      draw();
      if (!still) frame = requestAnimationFrame(step);
    };
    if (calm.matches) {
      at = value;
      draw();
    } else frame = requestAnimationFrame(step);
  };
  set();
  // Change data-value from anywhere and the needle follows.
  new MutationObserver(set).observe(root, { attributeFilter: ['data-value'] });
}
