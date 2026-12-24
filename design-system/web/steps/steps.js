for (const steps of document.querySelectorAll('.fms-steps')) {
  const items = [...steps.querySelectorAll('li')];
  const [back, next] = steps.querySelectorAll('button');
  let at = Math.max(0, items.findIndex(item => item.hasAttribute('aria-current')));

  const draw = () => {
    items.forEach((item, i) => {
      const done = i < at || at === items.length - 1;
      item.classList.toggle('is-done', done);
      if (i === at && !done) item.setAttribute('aria-current', 'step');
      else item.removeAttribute('aria-current');
      const mark = item.querySelector('i');
      if (done && !mark.firstElementChild) mark.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5" pathLength="1" /></svg>';
      if (!done) mark.textContent = i + 1;
    });
    back.disabled = at === 0;
    next.disabled = at === items.length - 1;
  };
  steps.addEventListener('click', event => {
    const go = +event.target.closest('[data-go]')?.dataset.go;
    if (!go) return;
    at = Math.min(items.length - 1, Math.max(0, at + go));
    draw();
    steps.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: at }));
  });
  draw();
}
