'use strict';

/**
 * Mochi, the orange tabby from Pos Jaga (github.com/faizmsyam/pos-jaga-wallpaper).
 * The front view is the same drawing as in the wallpaper, here for canvas.
 */
const Mochi = (() => {
  const COAT = '#d58b48';
  const DARK = '#9a5626';
  const LIGHT = '#f4d6ad';
  const EAR = '#e3a597';

  // [path, fill, stroke, stroke width, opacity]
  const BUST = [
    ['M-19 40C-24 20-20 6-9 0H9C20 6 24 20 19 40Z', COAT],
    ['M-7 1C-4 3 4 3 7 1C8 12 5 20 0 23C-5 20-8 12-7 1Z', LIGHT, null, 0, 0.85],
    ['M-17 14q4 1 7-1M-19 21q4.6 1 8-1M17 14q-4 1-7-1M19 21q-4.6 1-8-1', null, DARK, 2, 0.55],
  ];
  const FACE = [
    ['M-14.6-12.4L-13.6-28.4C-13.4-29.8-12-30.1-11.1-29.2L-3.4-19.6ZM14.6-12.4L13.6-28.4C13.4-29.8 12-30.1 11.1-29.2L3.4-19.6Z', COAT],
    ['M-12.6-15L-12.1-25.6L-6.6-19.4ZM12.6-15L12.1-25.6L6.6-19.4Z', EAR],
    ['M-15.5-7C-16.4-16-10-22 0-22C10-22 16.4-16 15.5-7C15-.8 9 3.8 0 4.4C-9 3.8-15-.8-15.5-7Z', COAT],
    ['M-15.4-6.4C-16.8-3.6-16.6-1-15 .6L-14-1.2L-13.2 1.2C-11.4 2.8-9.4 3.6-7 4.1ZM15.4-6.4C16.8-3.6 16.6-1 15 .6L14-1.2L13.2 1.2C11.4 2.8 9.4 3.6 7 4.1Z', COAT],
    ['M-5.2-18.8l1.3 4.2 1.4-3.4 1.2 3.4 1.4-4.2M-8.4-17.2q1 3 .4 5.4M8.4-17.2q-1 3-.4 5.4M-15-7.4q3.4.8 5.6-.2M-14.6-3.8q3 .6 5-.4M15-7.4q-3.4.8-5.6-.2M14.6-3.8q-3 .6-5-.4', null, DARK, 1.3, 0.55],
    ['M-6.2-5.2C-6.6-1.6-2.6.7 0-1C2.6.7 6.6-1.6 6.2-5.2C4-7-4-7-6.2-5.2Z', LIGHT, null, 0, 0.8],
    ['M-4 .4C-2.4 2.8 2.4 2.8 4 .4C2 1.4-2 1.4-4 .4Z', LIGHT, null, 0, 0.8],
    ['M-13.4-1.2C-9 3.2 9 3.2 13.4-1.2C9 2.2-9 2.2-13.4-1.2Z', '#000', null, 0, 0.12],
    ['M-10.6-10.4C-9.4-13.3-4.6-13.7-3.2-10.6C-4.4-8-9-7.7-10.6-10.4ZM10.6-10.4C9.4-13.3 4.6-13.7 3.2-10.6C4.4-8 9-7.7 10.6-10.4Z', '#cdb23c', '#1b1a18', 0.7],
    ['M-7.8-10.6a1 2.3 0 1 0 2 0a1 2.3 0 1 0-2 0M5.8-10.6a1 2.3 0 1 0 2 0a1 2.3 0 1 0-2 0', '#0d0c0a'],
    ['M-2.1-6.4C-1-6.9 1-6.9 2.1-6.4L0-4Z', '#d38c82'],
    ['M0-4V-2.9M0-2.9C-1-1.6-2.7-1.6-3.3-2.7M0-2.9C1-1.6 2.7-1.6 3.3-2.7', null, '#2a211d', 0.7],
    ['M-4.6-4.6L-19-7.4M-4.6-3.4L-19.4-2.6M-4.4-2.2L-17.8 1.8M4.6-4.6L19-7.4M4.6-3.4L19.4-2.6M4.4-2.2L17.8 1.8', null, '#f3efe6', 0.45, 0.8],
  ];

  function trace(g, parts) {
    for (const [path, fill, stroke, width, opacity = 1] of parts) {
      const shape = new Path2D(path);
      g.globalAlpha = opacity;
      if (fill) {
        g.fillStyle = fill;
        g.fill(shape);
      }
      if (stroke) {
        g.strokeStyle = stroke;
        g.lineWidth = width;
        g.lineCap = g.lineJoin = 'round';
        g.stroke(shape);
      }
    }
    g.globalAlpha = 1;
  }

  /** Head and shoulders, looking straight at the camera. */
  function portrait(g, x, y, scale) {
    g.save();
    g.translate(x, y);
    g.scale(scale, scale);
    trace(g, BUST);
    trace(g, FACE);
    g.restore();
  }

  /** A long striped arm with a paw at the end, drawn from the shoulder to wherever it reaches. */
  function arm(svg) {
    svg.innerHTML = `
      <path fill="none" stroke="rgb(10 20 50 / .3)" stroke-linecap="round" style="filter: blur(7px)"/>
      <path fill="none" stroke="#a8622b" stroke-linecap="round"/>
      <path fill="none" stroke="${COAT}" stroke-linecap="round"/>
      <path fill="none" stroke="${DARK}" stroke-linecap="round" opacity=".75"/>
      <g><path d="M-14-19C-2-25 18-24 25-15C31-6 31 7 25 15C18 24-2 25-14 19Z" fill="#e9b47a" stroke="#a8622b" stroke-width="2"/><path d="M29-7C22-8 17-8 12-7M29 7C22 8 17 8 12 7" stroke="${DARK}" stroke-width="2.4" stroke-linecap="round" fill="none"/></g>`;
    const [shadow, edge, fur, stripes] = svg.querySelectorAll('path');
    const paw = svg.querySelector('g');
    svg.style.display = 'none';

    function draw(from, to, s = 1) {
      const dx = to.x - from.x;
      const dy = to.y - from.y;
      const length = Math.hypot(dx, dy) || 1;
      const bend = Math.min(46 * s, length * 0.16);
      const mx = from.x + dx * 0.5 + (dy / length) * bend;
      const my = from.y + dy * 0.5 - (dx / length) * bend;
      const line = `M${from.x} ${from.y}Q${mx} ${my} ${to.x} ${to.y}`;
      for (const [path, width] of [[shadow, 30], [edge, 37], [fur, 33]]) {
        path.setAttribute('d', line);
        path.setAttribute('stroke-width', width * s);
      }
      shadow.setAttribute('transform', `translate(${12 * s} ${15 * s})`);
      let bands = '';
      for (let along = 26 * s; along < length - 44 * s; along += 25 * s) {
        const t = along / length;
        const bx = (1 - t) ** 2 * from.x + 2 * (1 - t) * t * mx + t * t * to.x;
        const by = (1 - t) ** 2 * from.y + 2 * (1 - t) * t * my + t * t * to.y;
        const tx = 2 * (1 - t) * (mx - from.x) + 2 * t * (to.x - mx);
        const ty = 2 * (1 - t) * (my - from.y) + 2 * t * (to.y - my);
        const l = Math.hypot(tx, ty) || 1;
        const ox = (-ty / l) * 12.5 * s;
        const oy = (tx / l) * 12.5 * s;
        bands += `M${bx - ox} ${by - oy}Q${bx + (tx / l) * 5 * s} ${by + (ty / l) * 5 * s} ${bx + ox} ${by + oy}`;
      }
      stripes.setAttribute('d', bands);
      stripes.setAttribute('stroke-width', 6 * s);
      const angle = (Math.atan2(to.y - my, to.x - mx) * 180) / Math.PI;
      paw.setAttribute('transform', `translate(${to.x} ${to.y}) rotate(${angle}) scale(${s})`);
    }

    return {
      draw,
      show(visible) { svg.style.display = visible ? '' : 'none'; },
    };
  }

  return { portrait, arm };
})();
