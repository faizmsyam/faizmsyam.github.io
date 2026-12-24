for (const root of document.querySelectorAll('.fms-duo')) {
  const figure = root.querySelector('figure');
  const slips = [...root.querySelectorAll('figure li')].map(element => ({ element, angle: 0, speed: 0 }));
  const lively = +getComputedStyle(root).getPropertyValue('--motion') > 0 && !matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (!lively || !slips.length) continue;

  /* Each slip is a pendulum. A passing pointer pushes the ones it brushes. */
  let [running, before] = [false, 0];
  const swing = now => {
    // Counted in sixtieths of a second, so a 120 Hz screen moves at the same pace.
    const k = Math.min(3, Math.max(0, now - before) * 0.06);
    before = now;
    let awake = false;
    for (const slip of slips) {
      slip.speed = (slip.speed - slip.angle * 0.022 * k) * 0.965 ** k;
      slip.angle += slip.speed * k;
      if (Math.abs(slip.speed) + Math.abs(slip.angle) > 0.05) awake = true;
      else slip.angle = slip.speed = 0;
      slip.element.style.setProperty('--swing', slip.angle.toFixed(2));
    }
    running = awake;
    if (awake) requestAnimationFrame(swing);
  };
  const push = (x, force) => {
    for (const slip of slips) {
      const box = slip.element.getBoundingClientRect();
      const far = Math.abs(x - box.left - box.width / 2) / box.width;
      if (far < 1) slip.speed = Math.max(-2.6, Math.min(2.6, slip.speed - force * (1 - far) * 0.09));
    }
    if (!running) {
      running = true;
      before = performance.now();
      requestAnimationFrame(swing);
    }
  };
  figure.addEventListener('pointermove', event => push(event.clientX, event.movementX));
  figure.addEventListener('pointerdown', event => push(event.clientX, 26));
}
