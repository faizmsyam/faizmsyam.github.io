'use strict';

/**
 * Folds the letter into a paper dart and throws it off the screen.
 *
 * The creases are the ones a person makes: both corners to the middle, both edges to the middle,
 * then the keel and the wings. Everything is plain geometry on a 2D canvas, painted back to front.
 * The nose points right, along the long side of the sheet.
 */
const Plane = (() => {
  const EYE = 1500;
  const LIGHT = [-0.36, -0.52, 0.78];

  const ease = (t) => (t < 0.5 ? 4 * t ** 3 : 1 - (-2 * t + 2) ** 3 / 2);
  const part = (time, from, length) => clamp((time - from) / length, 0, 1);

  /** Twice the signed area: the sign tells which way round the corners run. */
  const winding = (points) => points.reduce((sum, [px, py], i) => {
    const [qx, qy] = points[(i + 1) % points.length];
    return sum + px * qy - qx * py;
  }, 0);

  /** Turns a point around the line from a to b. */
  function turn(p, a, b, angle) {
    const k = [b[0] - a[0], b[1] - a[1], b[2] - a[2]];
    const l = Math.hypot(...k) || 1;
    const [x, y, z] = k.map((value) => value / l);
    const [px, py, pz] = [p[0] - a[0], p[1] - a[1], p[2] - a[2]];
    const c = Math.cos(angle);
    const s = Math.sin(angle);
    const d = (x * px + y * py + z * pz) * (1 - c);
    return [
      a[0] + px * c + (y * pz - z * py) * s + x * d,
      a[1] + py * c + (z * px - x * pz) * s + y * d,
      a[2] + pz * c + (x * py - y * px) * s + z * d,
    ];
  }

  /** Cuts a flat polygon along a line through the nose. Every corner keeps its place on the sheet. */
  function cut(polygon, side, slope) {
    const inner = [];
    const outer = [];
    const distance = ({ at }) => at[1] * side - slope * at[0];
    polygon.forEach((corner, i) => {
      const next = polygon[(i + 1) % polygon.length];
      const d = distance(corner);
      const e = distance(next);
      if (d < 1e-6) inner.push(corner);
      if (d > -1e-6) outer.push(corner); // the nose lies on the line and belongs to both
      if (d * e > -1e-6) return;
      const t = d / (d - e);
      const middle = {
        at: corner.at.map((value, k) => lerp(value, next.at[k], t)),
        on: corner.on.map((value, k) => lerp(value, next.on[k], t)),
      };
      inner.push(middle);
      outer.push(middle);
    });
    return [inner, outer].map((points) => (points.length > 2 ? points : null));
  }

  /**
   * The folded sheet at one moment: polygons with 3D corners, measured from the nose, in the order
   * they are stacked. The second crease runs across the corner that was folded first, so that
   * corner is two pieces: one stays down, the other goes over with the edge.
   */
  function shape(w, h, first, second, third) {
    const half = h / 2;
    const reach = Math.min(half * 2.414, w * 0.94);
    const split = (half * half) / reach;
    const wing = 0.13;
    const faces = [];
    for (const side of [-1, 1]) {
      const corner = (x, y) => ({ at: [x, y * side, 0], on: [w - x, half + y * side] });
      const over = (points, x, z, amount) => points.map((point) => ({ ...point, at: turn(point.at, [0, 0, z], [x, side * half, z], -side * amount * Math.PI) }));
      const rest = [corner(0, 0), corner(reach, half), corner(w, half), corner(w, 0)];
      const down = over([corner(0, 0), corner(split, half), corner(0, half)], half, 0.4, first);
      const tip = over(over([corner(0, 0), corner(half, half), corner(split, half)], half, 0.4, first), reach, 1.2, second);
      const edge = over([corner(0, 0), corner(half, half), corner(reach, half)], reach, 1.2, second);
      const stack = [rest, down, ...(second < 0.5 ? [edge, tip] : [tip, edge])];
      if (third <= 0) {
        stack.forEach((points, layer) => faces.push({ points, order: layer }));
        continue;
      }
      // Keel and wings: the walls of the keel drop away, the wings turn back to almost level.
      const drop = side * third * 1.32;
      const hinge = turn([w, side * wing * w, 0], [0, 0, 0], [1, 0, 0], drop);
      stack.forEach((points, layer) => {
        const [keel, plate] = cut(points, side, wing);
        const lower = (point) => ({ ...point, at: turn(point.at, [0, 0, 0], [1, 0, 0], drop) });
        const level = (point) => ({ ...point, at: turn(point.at, [0, 0, 0], hinge, -drop * 1.1) });
        if (keel) faces.push({ points: keel.map(lower), order: layer - 10 });
        if (plate) faces.push({ points: plate.map(lower).map(level), order: layer });
      });
    }
    return faces;
  }

  /** The sheet as it looks in the page: ruled lines and whatever the visitor wrote. */
  function print(sheet, text, ratio) {
    const { offsetWidth: w, offsetHeight: h } = sheet;
    const canvas = document.createElement('canvas');
    canvas.width = Math.round(w * ratio);
    canvas.height = Math.round(h * ratio);
    const g = canvas.getContext('2d');
    g.scale(ratio, ratio);
    const style = getComputedStyle(text);
    g.fillStyle = getComputedStyle(sheet).backgroundColor;
    g.fillRect(0, 0, w, h);
    const leading = parseFloat(style.lineHeight);
    g.fillStyle = 'rgb(76 140 214 / .5)';
    for (let y = 29 + leading; y < h; y += leading) g.fillRect(0, y, w, 1);
    g.fillStyle = '#e2495f';
    g.fillRect(45, 0, 1.5, h);
    g.font = style.font;
    g.fillStyle = style.color;
    const metrics = g.measureText('M');
    const rise = (leading - metrics.fontBoundingBoxAscent - metrics.fontBoundingBoxDescent) / 2 + metrics.fontBoundingBoxAscent;
    const left = parseFloat(style.paddingLeft);
    const room = w - left - parseFloat(style.paddingRight);
    let y = parseFloat(style.paddingTop) + rise - text.scrollTop;
    for (const paragraph of text.value.split('\n')) {
      let row = '';
      for (const word of paragraph.split(' ')) {
        const next = row ? `${row} ${word}` : word;
        if (row && g.measureText(next).width > room) {
          g.fillText(row, left, y);
          y += leading;
          row = word;
        } else row = next;
      }
      g.fillText(row, left, y);
      y += leading;
    }
    return canvas;
  }

  function fly(sheet, text) {
    const box = sheet.getBoundingClientRect();
    const { width: w, height: h } = box;
    const ratio = Math.min(devicePixelRatio || 1, 2);
    const picture = print(sheet, text, ratio);
    const canvas = document.createElement('canvas');
    canvas.className = 'plane';
    canvas.width = innerWidth * ratio;
    canvas.height = innerHeight * ratio;
    document.body.append(canvas);
    const g = canvas.getContext('2d');
    const night = document.documentElement.classList.contains('night');
    const paper = night ? [240, 235, 224] : [252, 253, 255];

    const CREASE = 330;
    const FOLDED = CREASE * 2 + 60 + 380;
    const FLIGHT = 1700;
    // Off to the right first, then a long banking turn back across the page.
    const W = innerWidth;
    const H = innerHeight;
    const from = [box.left + w / 2, box.top + h / 2];
    const path = [from, [from[0] + Math.min(460, W * 0.42), from[1] + 10], [W * 1.02, -H * 0.02], [W * 0.1, -190]];
    const along = (t) => path[0].map((_, k) => (1 - t) ** 3 * path[0][k] + 3 * (1 - t) ** 2 * t * path[1][k] + 3 * (1 - t) * t * t * path[2][k] + t ** 3 * path[3][k]);

    const draw = (time) => {
      const first = ease(part(time, 40, CREASE));
      const second = ease(part(time, 90 + CREASE, CREASE));
      const third = ease(part(time, 140 + CREASE * 2, 340));
      const tip = ease(part(time, 60 + CREASE * 2, 480)); // from flat on the desk to held in the air
      const wind = ease(part(time, FOLDED + 60, 240)); // the arm goes back
      const gone = part(time, FOLDED + 260, FLIGHT);
      const t = gone ** 1.45;
      const [bx, by] = along(t);
      const [cx, cy] = along(Math.min(1, t + 0.004));
      const course = Math.atan2(cy - by, cx - bx || 1e-6);
      const x = bx - wind * (1 - gone) ** 3 * 56;
      const y = by + wind * (1 - gone) ** 3 * 20;
      const heading = gone > 0 ? course : -0.05 * tip;
      const pitch = tip * 0.92;
      const roll = tip * 0.16 - Math.sin(Math.min(1, gone * 1.25) * Math.PI) * 0.62;
      const size = lerp(1, 0.66, tip) * lerp(1, 0.6, t);

      const place = ([px, py, pz]) => {
        // The nose looks right: x runs backwards from it, and the sheet turns around its centre.
        let [ax, ay, az] = [w / 2 - px, py, pz];
        [ay, az] = [ay * Math.cos(roll) - az * Math.sin(roll), ay * Math.sin(roll) + az * Math.cos(roll)];
        [ax, ay] = [ax * Math.cos(heading) - ay * Math.sin(heading), ax * Math.sin(heading) + ay * Math.cos(heading)];
        [ay, az] = [ay * Math.cos(pitch) - az * Math.sin(pitch), ay * Math.sin(pitch) + az * Math.cos(pitch)];
        return [ax * size, ay * size, az * size];
      };
      const project = ([px, py, pz]) => {
        const scale = EYE / (EYE - pz);
        return [x + px * scale, y + py * scale];
      };

      g.setTransform(ratio, 0, 0, ratio, 0, 0);
      g.clearRect(0, 0, innerWidth, innerHeight);
      const faces = shape(w, h, first, second, third).map((face) => {
        const space = face.points.map((point) => place(point.at));
        const [p, q, r] = space;
        const u = q.map((value, k) => value - p[k]);
        const v = r.map((value, k) => value - p[k]);
        const normal = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]];
        const length = Math.hypot(...normal) || 1;
        return { ...face, space, normal: normal.map((value) => value / length) };
      }).sort((p, q) => p.order - q.order);

      // One soft shadow for the whole thing, falling away as it rises. The shape itself is drawn far
      // outside the canvas: Safari has no blur filter for canvas, but it does blur shadows.
      const height = tip * 60 + t * 620;
      if (height < 420) {
        const aside = 3 * W;
        g.save();
        g.shadowColor = `rgb(20 30 60 / ${(0.34 * (1 - height / 420)).toFixed(3)})`;
        g.shadowBlur = (12 + height * 0.18) * ratio;
        g.shadowOffsetX = (aside + height * 0.32) * ratio;
        g.shadowOffsetY = (8 + height * 0.5) * ratio;
        g.beginPath();
        for (const { space } of faces) {
          const flat = space.map(project);
          if (winding(flat) < 0) flat.reverse(); // opposite windings would cancel out where faces overlap
          flat.forEach(([px, py], i) => (i ? g.lineTo(px - aside, py) : g.moveTo(px - aside, py)));
          g.closePath();
        }
        g.fill();
        g.restore();
      }

      for (const { points, space, normal } of faces) {
        const flat = space.map(project);
        const area = winding(flat);
        const front = area * winding(points.map((point) => point.on)) > 0; // as on the sheet: the written side
        const facing = Math.abs(normal[0] * LIGHT[0] + normal[1] * LIGHT[1] + normal[2] * LIGHT[2]);
        const light = 0.66 + 0.34 * Math.min(1, facing * 1.28);
        g.save();
        g.beginPath();
        flat.forEach(([px, py], i) => (i ? g.lineTo(px, py) : g.moveTo(px, py)));
        g.closePath();
        const shade = `rgb(${paper.map((value) => Math.round(value * light * (front ? 1 : 0.975))).join(' ')})`;
        g.fillStyle = shade;
        g.fill();
        g.lineWidth = 0.8;
        g.strokeStyle = shade; // closes the hairline gaps between neighbours
        g.stroke();
        if (front && Math.abs(area) > 40) {
          g.clip();
          const [[x0, y0], [x1, y1], [x2, y2]] = [points[0].on, points[1].on, points[points.length - 1].on];
          const [[X0, Y0], [X1, Y1], [X2, Y2]] = [flat[0], flat[1], flat[flat.length - 1]];
          const det = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0);
          if (Math.abs(det) > 1) {
            const m11 = ((X1 - X0) * (y2 - y0) - (X2 - X0) * (y1 - y0)) / det;
            const m12 = ((Y1 - Y0) * (y2 - y0) - (Y2 - Y0) * (y1 - y0)) / det;
            const m21 = ((X2 - X0) * (x1 - x0) - (X1 - X0) * (x2 - x0)) / det;
            const m22 = ((Y2 - Y0) * (x1 - x0) - (Y1 - Y0) * (x2 - x0)) / det;
            g.transform(m11, m12, m21, m22, X0 - m11 * x0 - m21 * y0, Y0 - m12 * x0 - m22 * y0);
            g.globalCompositeOperation = 'multiply';
            g.drawImage(picture, 0, 0, w, h);
          }
        }
        g.restore();
      }
      return gone < 1;
    };

    return new Promise((resolve) => {
      const began = performance.now();
      const tick = (now) => {
        if (draw(now - began)) return requestAnimationFrame(tick);
        canvas.remove();
        return resolve();
      };
      requestAnimationFrame(tick);
    });
  }

  return { fly };
})();
