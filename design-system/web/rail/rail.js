for (const root of document.querySelectorAll('.fms-rail')) {
  const list = root.querySelector('ul');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const icon = d => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${d}"/></svg>`;
  const nav = document.createElement('nav');
  nav.setAttribute('aria-label', english ? 'Scroll' : 'Geser');
  nav.innerHTML = `<button type="button" aria-label="${english ? 'Back' : 'Sebelumnya'}">${icon('m14.500 6-6 6 6 6')}</button><button type="button" aria-label="${english ? 'Next' : 'Berikutnya'}">${icon('m9.500 6 6 6-6 6')}</button>`;
  list.before(nav);
  list.tabIndex = 0;
  if (!list.getAttribute('aria-label')) list.setAttribute('aria-label', root.getAttribute('aria-label') || root.querySelector('h2')?.textContent || '');
  const [back, next] = nav.children;
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const lively = () => !calm.matches && +getComputedStyle(root).getPropertyValue('--motion') > 0;

  const edges = () => {
    const [left, right] = [list.scrollLeft, list.scrollWidth - list.clientWidth - list.scrollLeft];
    list.style.setProperty('--left', `${Math.min(26, Math.max(0, left))}px`);
    list.style.setProperty('--right', `${Math.min(26, Math.max(0, right))}px`);
    back.setAttribute('aria-disabled', left < 2);
    next.setAttribute('aria-disabled', right < 2);
    nav.hidden = list.scrollWidth <= list.clientWidth + 2;
  };
  const step = way => list.scrollBy({ left: way * Math.max(list.firstElementChild.offsetWidth, list.clientWidth * 0.75), behavior: calm.matches ? 'auto' : 'smooth' });
  back.addEventListener('click', () => step(-1));
  next.addEventListener('click', () => step(1));

  /* Cards lean into the speed and straighten up when it stops. */
  let [last, lean, frame, before] = [list.scrollLeft, 0, 0, 0];
  const settle = now => {
    // Counted in sixtieths of a second, so a 120 Hz screen moves at the same pace.
    const k = Math.min(3, Math.max(0.1, (now - before) * 0.06));
    before = now;
    const speed = (list.scrollLeft - last) / k;
    last = list.scrollLeft;
    lean += (Math.max(-9, Math.min(9, speed * 0.32)) - lean) * (1 - 0.78 ** k);
    const still = Math.abs(lean) < 0.05 && !speed;
    list.style.setProperty('--lean', still ? 0 : lean.toFixed(2));
    frame = still ? 0 : requestAnimationFrame(settle);
  };
  list.addEventListener('scroll', () => {
    edges();
    if (frame || !lively()) return;
    before = performance.now();
    frame = requestAnimationFrame(settle);
  }, { passive: true });

  /* A mouse can pull the row; let go and it glides on. Fingers already do this. */
  let grab = null;
  list.addEventListener('pointerdown', event => {
    if (event.pointerType !== 'mouse' || event.button) return;
    grab = { x: event.clientX, from: list.scrollLeft, speed: 0, at: event.clientX, moved: false };
  });
  addEventListener('pointermove', event => {
    if (!grab) return;
    const by = event.clientX - grab.x;
    if (!grab.moved && Math.abs(by) < 5) return;
    grab.moved = true;
    list.classList.add('is-held');
    grab.speed = grab.speed * 0.6 + (event.clientX - grab.at) * 0.4;
    grab.at = event.clientX;
    list.scrollLeft = grab.from - by;
  });
  const drop = () => {
    if (!grab) return;
    const { moved, speed } = grab;
    grab = null;
    if (!moved) return;
    let [glide, then] = [speed, performance.now()];
    const coast = now => {
      const k = Math.min(6, Math.max(0, now - then) * 0.06);
      then = now;
      list.scrollLeft -= glide * k;
      glide *= 0.94 ** k;
      if (Math.abs(glide) > 0.6 && !grab && !calm.matches) return requestAnimationFrame(coast);
      // Finish on the nearest card before snapping is switched on again.
      const wide = list.firstElementChild.offsetWidth + (parseFloat(getComputedStyle(list).columnGap) || 0);
      list.scrollTo({ left: Math.max(0, Math.round((list.scrollLeft + 26) / wide) * wide - 26), behavior: calm.matches ? 'auto' : 'smooth' });
      setTimeout(() => !grab && list.classList.remove('is-held'), 420);
    };
    requestAnimationFrame(coast);
    // Letting go over a link is not a click on it.
    const stop = event => event.preventDefault();
    list.addEventListener('click', stop, true);
    setTimeout(() => list.removeEventListener('click', stop, true), 60);
  };
  addEventListener('pointerup', drop);
  addEventListener('pointercancel', drop);
  list.addEventListener('dragstart', event => event.preventDefault());
  new ResizeObserver(edges).observe(list);
  edges();
}
