'use strict';

/** The pull cord in the corner. Pulling it far enough switches between daylight and desk lamp. */
const Lamp = (() => {
  const root = document.documentElement;
  const POINTS = 12;
  const LINK = 7.6;
  const REST = (POINTS - 1) * LINK;
  const CLICK = 30; // how far past its own length the cord has to be pulled
  const listeners = new Set();

  const light = new Spring(root.classList.contains('night') ? 1 : 0, (value) => {
    for (const listener of listeners) listener(value);
  }, { stiffness: 70, damping: 15 });

  function set(night) {
    root.classList.toggle('night', night);
    Memory.write('night', night);
    document.querySelector('meta[name="theme-color"]').content = night ? '#161d26' : '#cfd9e1';
    light.to(night ? 1 : 0, 0);
  }

  function start() {
    const knob = document.querySelector('.cord__knob');
    const path = document.querySelector('.cord__line path');
    const x = new Float32Array(POINTS);
    const y = new Float32Array(POINTS);
    const px = new Float32Array(POINTS);
    const py = new Float32Array(POINTS);
    let held = null;
    let frame = 0;
    let last = 0;
    let calm = 0;

    for (let i = 0; i < POINTS; i++) {
      y[i] = py[i] = Motion.reduced ? i * LINK : i * LINK * 0.2;
      x[i] = px[i] = Motion.reduced ? 0 : i * 1.6;
    }

    const paint = () => {
      let d = `M${140 + x[0]} ${y[0]}`;
      for (let i = 1; i < POINTS - 1; i++) {
        d += `Q${(140 + x[i]).toFixed(1)} ${y[i].toFixed(1)} ${(140 + (x[i] + x[i + 1]) / 2).toFixed(1)} ${((y[i] + y[i + 1]) / 2).toFixed(1)}`;
      }
      const end = POINTS - 1;
      path.setAttribute('d', `${d}L${(140 + x[end]).toFixed(1)} ${y[end].toFixed(1)}`);
      const tilt = Math.atan2(x[end] - x[end - 2], y[end] - y[end - 2]);
      knob.style.transform = `translate(${x[end].toFixed(1)}px, ${(y[end] - 78).toFixed(1)}px) rotate(${(-tilt).toFixed(3)}rad)`;
    };

    const step = () => {
      let fastest = 0;
      for (let i = 1; i < POINTS; i++) {
        const vx = (x[i] - px[i]) * 0.985;
        const vy = (y[i] - py[i]) * 0.985;
        px[i] = x[i];
        py[i] = y[i];
        x[i] += vx;
        y[i] += vy + 0.16;
        fastest = Math.max(fastest, Math.abs(vx) + Math.abs(vy));
      }
      const link = held ? Math.max(LINK, Math.hypot(held.x, held.y) / (POINTS - 1)) : LINK;
      for (let n = 0; n < 14; n++) {
        x[0] = y[0] = 0;
        if (held) {
          x[POINTS - 1] = held.x;
          y[POINTS - 1] = held.y;
        }
        for (let i = 0; i < POINTS - 1; i++) {
          const dx = x[i + 1] - x[i];
          const dy = y[i + 1] - y[i];
          const d = Math.hypot(dx, dy) || 1e-6;
          const share = ((d - link) / d) * 0.5;
          x[i] += dx * share;
          y[i] += dy * share;
          x[i + 1] -= dx * share;
          y[i + 1] -= dy * share;
        }
      }
      x[0] = y[0] = 0;
      return fastest;
    };

    const run = (time) => {
      const steps = clamp(Math.round((time - last) / (1000 / 120)), 1, 6);
      last = time;
      let fastest = 0;
      for (let i = 0; i < steps; i++) fastest = step();
      paint();
      calm = fastest < 0.03 && !held ? calm + 1 : 0;
      frame = calm < 20 ? requestAnimationFrame(run) : 0;
    };
    const wake = () => {
      calm = 0;
      if (frame) return;
      last = performance.now();
      frame = requestAnimationFrame(run);
    };
    const flip = () => {
      const night = !root.classList.contains('night');
      set(night);
      knob.setAttribute('aria-checked', String(night));
      navigator.vibrate?.(12);
    };

    let grip = { x: 0, y: 0 };
    let clicked = false;
    bindDrag(knob, {
      start: () => {
        grip = { x: x[POINTS - 1], y: y[POINTS - 1] };
        held = { ...grip };
        clicked = false;
        wake();
      },
      move: ({ dx, dy }) => {
        const toX = grip.x + dx;
        const toY = Math.max(6, grip.y + dy);
        const length = Math.hypot(toX, toY);
        // Beyond its length the cord resists, like a spring behind the switch.
        const most = length > REST ? REST + ((length - REST) * 0.62) / (1 + (length - REST) / 240) : length;
        held = { x: (toX * most) / length, y: (toY * most) / length };
        if (!clicked && most > REST + CLICK) {
          clicked = true;
          flip();
        }
        wake();
      },
      end: ({ dx, dy, released }) => {
        held = null;
        // A plain click still works: the cord gives a short tug by itself.
        if (released && !clicked && Math.hypot(dx, dy) < 5) tug();
        wake();
      },
    });
    const tug = () => {
      flip();
      if (Motion.reduced) return;
      py[POINTS - 1] = y[POINTS - 1] - 9;
      wake();
    };
    knob.addEventListener('keydown', (event) => {
      if (event.repeat || (event.key !== ' ' && event.key !== 'Enter')) return;
      event.preventDefault();
      tug();
    });
    // Screen readers and voice control send a click without pointer events.
    knob.addEventListener('click', (event) => { if (!event.detail) tug(); });
    knob.setAttribute('aria-checked', String(root.classList.contains('night')));
    if (Motion.reduced) paint();
    else wake();
  }

  return {
    start,
    get night() { return light.value; },
    onChange(listener) { listeners.add(listener); },
  };
})();
