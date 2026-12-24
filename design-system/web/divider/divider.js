for (const root of document.querySelectorAll('.fms-divider:not([data-vertical])')) {
  if (!(+getComputedStyle(root).getPropertyValue('--motion') > 0) || matchMedia('(prefers-reduced-motion: reduce)').matches) continue;
  const middle = 22;
  const string = '<svg aria-hidden="true"><path d="M1 22H4000"/></svg>';
  const plain = !root.textContent.trim();
  root.insertAdjacentHTML('afterbegin', string);
  if (!plain) root.insertAdjacentHTML('beforeend', string);
  root.classList.add('is-string');
  root.classList.toggle('is-plain', plain);

  for (const svg of root.querySelectorAll('svg')) {
    const path = svg.firstElementChild;
    let [at, pull, held, wait] = [0, 0, false, 0];
    const draw = y => {
      const wide = svg.clientWidth - 1;
      path.setAttribute('d', Math.abs(y) < 0.2 ? 'M1 22H4000' : `M1 ${middle}Q${at.toFixed(1)} ${(middle + y * 2).toFixed(1)} ${wide} ${middle}`);
    };
    /* Let go and it swings back: a cosine that dies out. */
    const release = () => {
      if (!held) return;
      held = false;
      const [start, from] = [performance.now(), pull];
      cancelAnimationFrame(wait);
      const swing = now => {
        const t = (now - start) / 1000;
        const y = from * Math.cos(t * 46) * Math.exp(-t * 4.6);
        draw(y);
        if (t < 1.4 && !held) wait = requestAnimationFrame(swing);
        else if (!held) draw(0);
      };
      wait = requestAnimationFrame(swing);
    };
    let last = null;
    svg.addEventListener('pointermove', event => {
      const box = svg.getBoundingClientRect();
      const y = event.clientY - box.top - middle;
      const crossed = last !== null && Math.sign(y) !== Math.sign(last);
      last = y;
      if (!held && (crossed || Math.abs(y) < 4)) {
        held = true;
        cancelAnimationFrame(wait);
      }
      if (!held) return;
      at = Math.min(box.width * 0.85, Math.max(box.width * 0.15, event.clientX - box.left));
      pull = y;
      if (Math.abs(y) > 15) release();
      else draw(y);
    });
    for (const type of ['pointerleave', 'pointercancel', 'pointerup'])
      svg.addEventListener(type, () => {
        last = null;
        release();
      });
  }
}
