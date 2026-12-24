for (const root of document.querySelectorAll('.fms-linear')) {
  const title = root.querySelector('b');
  const out = root.querySelector('output');
  const bar = root.querySelector('[role="progressbar"]');
  const first = title?.textContent;
  let shown = 0;
  let frame = 0;

  /* The number counts along with the bar instead of jumping. */
  const count = to => {
    cancelAnimationFrame(frame);
    const from = shown;
    const long = matchMedia('(prefers-reduced-motion: reduce)').matches ? 1 : 420;
    const start = performance.now();
    const step = now => {
      const t = Math.min(1, (now - start) / long);
      shown = Math.round(from + (to - from) * (1 - (1 - t) ** 3));
      if (out) out.textContent = `${shown}%`;
      if (t < 1) frame = requestAnimationFrame(step);
    };
    frame = requestAnimationFrame(step);
  };
  const draw = () => {
    if (!root.hasAttribute('data-value')) {
      bar.removeAttribute('aria-valuenow');
      if (out) out.textContent = '';
      return;
    }
    const value = Math.min(100, Math.max(0, +root.dataset.value || 0));
    const done = value === 100 && root.dataset.state !== 'gagal';
    root.style.setProperty('--at', value);
    bar.setAttribute('aria-valuenow', value);
    count(value);
    if (done === root.classList.contains('is-done')) return;
    root.classList.toggle('is-done', done);
    if (title) title.innerHTML = done ? '<svg viewBox="0 0 24 24" aria-hidden="true"><path pathLength="1" d="m5 12.6 4.6 4.6L19.4 7.4"/></svg><span></span>' : '<span></span>';
    if (title) title.lastChild.textContent = (done && root.dataset.done) || first;
    if (done) root.dispatchEvent(new CustomEvent('fms:done', { bubbles: true }));
  };
  // Change data-value or data-state from anywhere; the bar follows.
  new MutationObserver(draw).observe(root, { attributes: true, attributeFilter: ['data-value', 'data-state'] });
  draw();
}
