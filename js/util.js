'use strict';

const clamp = (value, min, max) => Math.min(max, Math.max(min, value));
const lerp = (from, to, share) => from + (to - from) * share;

/** Small deterministic generator, so the same seed always gives the same page. */
function seeded(seed) {
  let state = seed >>> 0 || 1;
  return () => {
    state = (Math.imul(state ^ (state >>> 15), state | 1) + 0x6d2b79f5) >>> 0;
    return ((state ^ (state >>> 14)) >>> 0) / 4294967296;
  };
}

const pick = (list, random = Math.random) => list[Math.floor(random() * list.length)];

const Motion = (() => {
  const query = matchMedia('(prefers-reduced-motion: reduce)');
  return { get reduced() { return query.matches; } };
})();

/** localStorage can be missing or blocked. The page must work the same without it. */
const Memory = {
  read(key, fallback) {
    try {
      const value = JSON.parse(localStorage.getItem(`fms.${key}`));
      return value ?? fallback;
    } catch {
      return fallback;
    }
  },
  write(key, value) {
    try {
      localStorage.setItem(`fms.${key}`, JSON.stringify(value));
    } catch {
      /* Private mode: the value lasts for this visit only. */
    }
  },
};

/**
 * Damped spring sampled from elapsed time, so it looks the same at any frame rate and can be
 * interrupted at any point without a jump.
 */
class Spring {
  constructor(value, paint, { stiffness = 170, damping = 16 } = {}) {
    this.value = value;
    this.target = value;
    this.velocity = 0;
    this.paint = paint;
    this.stiffness = stiffness;
    this.damping = damping;
    this.frame = 0;
  }

  set(value) {
    cancelAnimationFrame(this.frame);
    this.frame = 0;
    this.value = this.target = value;
    this.velocity = 0;
    this.paint(value);
  }

  to(target, velocity = this.velocity) {
    this.target = target;
    this.velocity = velocity;
    if (Motion.reduced) return this.set(target);
    if (this.frame) return undefined;
    let last = performance.now();
    const tick = (now) => {
      let left = clamp((now - last) / 1000, 0, 0.05);
      last = now;
      while (left > 0) {
        const step = Math.min(left, 1 / 240);
        this.velocity += ((this.target - this.value) * this.stiffness - this.velocity * this.damping) * step;
        this.value += this.velocity * step;
        left -= step;
      }
      if (Math.abs(this.target - this.value) < 0.001 && Math.abs(this.velocity) < 0.01) {
        this.frame = 0;
        this.value = this.target;
        this.velocity = 0;
        this.paint(this.value);
        return;
      }
      this.paint(this.value);
      this.frame = requestAnimationFrame(tick);
    };
    this.frame = requestAnimationFrame(tick);
    return undefined;
  }
}

/**
 * Pointer drag that lets go cleanly: on pointerup, on cancel, and when the window loses focus.
 *
 * `start(point)` returns false to ignore the press. With `axis: 'x'` a touch only becomes a drag
 * once it moves sideways, so swiping up and down still scrolls the page.
 */
function bindDrag(element, { start, move, end, axis = 'both' }) {
  element.addEventListener('pointerdown', (event) => {
    if (event.button !== 0 || !event.isPrimary || event.ctrlKey) return;
    const waits = axis === 'x' && event.pointerType === 'touch';
    const { pointerId, clientX: fromX, clientY: fromY } = event;
    const listeners = new AbortController();
    const options = { signal: listeners.signal };
    let active = false;
    let trail = [{ x: fromX, y: fromY, time: event.timeStamp }];

    const begin = (now) => {
      if (start?.({ x: fromX, y: fromY, target: event.target, pointerType: event.pointerType, event: now }) === false) {
        listeners.abort();
        return false;
      }
      active = true;
      return true;
    };
    const finish = (now, released) => {
      listeners.abort();
      if (!active) return;
      active = false;
      const last = trail[trail.length - 1];
      const first = trail[0];
      const seconds = Math.max(0.008, (last.time - first.time) / 1000);
      const fresh = released ? clamp(1 - (now.timeStamp - last.time) / 100, 0, 1) : 0;
      end?.({
        x: last.x,
        y: last.y,
        dx: last.x - fromX,
        dy: last.y - fromY,
        vx: ((last.x - first.x) / seconds) * fresh,
        vy: ((last.y - first.y) / seconds) * fresh,
        released,
      });
    };

    if (!waits && !begin(event)) return;
    if (active && event.pointerType === 'mouse') event.preventDefault();

    window.addEventListener('pointermove', (now) => {
      if (now.pointerId !== pointerId) return;
      if (now.pointerType === 'mouse' && !(now.buttons & 1)) return void finish(now, false);
      const dx = now.clientX - fromX;
      const dy = now.clientY - fromY;
      if (!active) {
        if (Math.abs(dy) > 8 && Math.abs(dy) >= Math.abs(dx)) return void listeners.abort();
        if (Math.abs(dx) < 8 || !begin(now)) return;
      }
      trail.push({ x: now.clientX, y: now.clientY, time: now.timeStamp });
      while (trail.length > 2 && now.timeStamp - trail[1].time >= 90) trail = trail.slice(1);
      move?.({ x: now.clientX, y: now.clientY, dx, dy, event: now });
    }, options);
    window.addEventListener('pointerup', (now) => now.pointerId === pointerId && finish(now, true), options);
    window.addEventListener('pointercancel', (now) => now.pointerId === pointerId && finish(now, false), options);
    window.addEventListener('blur', (now) => finish(now, false), options);
  });
}

/** Tells a component when it is near the viewport, so nothing draws or simulates offscreen. */
function whenVisible(element, change, margin = '0px') {
  new IntersectionObserver((entries) => change(entries[entries.length - 1].isIntersecting), {
    rootMargin: margin,
  }).observe(element);
}
