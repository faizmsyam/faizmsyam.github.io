'use strict';

/**
 * One sheet of paper: a grid of points held together by distance constraints.
 *
 * Units are CSS pixels. x and y lie on the desk, z rises from the desk towards the viewer.
 * Position-based dynamics keep it stable at any frame rate: the caller passes the elapsed time
 * and the sheet advances in fixed substeps.
 */
const Sheet = (() => {
  const SUBSTEP = 1 / 240;
  const MAX_SUBSTEPS = 20; // a slow screen drops frames, not speed
  const ITERATIONS = 3;
  const GRAVITY = 3800;
  const AIR_BROADSIDE = 9; // drag against the face of the sheet, per second
  const AIR_EDGEWISE = 0.5; // drag along the sheet: this difference is what makes paper glide
  const FRICTION = 0.055; // share of the sliding speed lost per substep while touching the desk
  const STACK_GAP = 3.4; // visual thickness of one sheet
  const LIFT = 96; // how high a held point is raised
  const SLEEP_SPEED = 5;
  const SLEEP_AFTER = 0.35;

  class Sheet {
    constructor({ width, height, cell = 18, stiffness = 0.42, curl = 7, seed = 1 }) {
      this.width = width;
      this.height = height;
      this.columns = Math.max(6, Math.round(width / cell)) + 1;
      this.rows = Math.max(6, Math.round(height / cell)) + 1;
      this.count = this.columns * this.rows;
      this.position = new Float32Array(this.count * 3);
      this.previous = new Float32Array(this.count * 3);
      this.normal = new Float32Array(this.count * 3);
      this.rest = new Float32Array(this.count * 2);
      this.floor = new Float32Array(this.count);
      this.level = new Float32Array(this.count); // where the floor is heading
      this.bend = new Float32Array(this.count);
      this.held = null;
      this.home = null;
      this.idle = 0;
      this.asleep = false;
      this.pose = { x: 0, y: 0, z: 0, angle: 0, vx: 0, vy: 0 };

      const rand = seeded(seed * 7919);
      const { columns, rows } = this;
      for (let r = 0; r < rows; r++) {
        for (let c = 0; c < columns; c++) {
          const i = r * columns + c;
          this.rest[i * 2] = (c / (columns - 1) - 0.5) * width;
          this.rest[i * 2 + 1] = (r / (rows - 1) - 0.5) * height;
        }
      }

      // Real paper never lies perfectly flat: two corners rise a little, by different amounts.
      const corners = [0, 1, 2, 3].map(() => rand());
      const top = Math.max(...corners);
      for (let i = 0; i < this.count; i++) {
        // Clamped: 32-bit rounding can push a corner just past 1, and a negative base gives NaN below.
        const u = clamp(this.rest[i * 2] / width + 0.5, 0, 1);
        const v = clamp(this.rest[i * 2 + 1] / height + 0.5, 0, 1);
        const near = [(1 - u) * (1 - v), u * (1 - v), (1 - u) * v, u * v];
        let rise = 0;
        for (let k = 0; k < 4; k++) rise += Math.pow(near[k], 3.2) * (corners[k] / top) ** 2;
        this.bend[i] = rise * curl;
      }

      const constraints = [];
      const link = (c0, r0, c1, r1, k) => {
        if (c1 < 0 || c1 >= columns || r1 >= rows) return;
        const a = r0 * columns + c0;
        const b = r1 * columns + c1;
        const dx = this.rest[a * 2] - this.rest[b * 2];
        const dy = this.rest[a * 2 + 1] - this.rest[b * 2 + 1];
        constraints.push([a, b, Math.hypot(dx, dy), k, rand()]);
      };
      for (let r = 0; r < rows; r++) {
        for (let c = 0; c < columns; c++) {
          link(c, r, c + 1, r, 1);
          link(c, r, c, r + 1, 1);
          link(c, r, c + 1, r + 1, 0.9);
          link(c, r, c - 1, r + 1, 0.9);
          link(c, r, c + 2, r, stiffness);
          link(c, r, c, r + 2, stiffness);
          link(c, r, c + 4, r, stiffness * 0.7);
          link(c, r, c, r + 4, stiffness * 0.7);
        }
      }
      // A fixed order would push every sheet to bend in the same direction.
      constraints.sort((p, q) => p[4] - q[4]);
      this.a = Uint16Array.from(constraints, (k) => k[0]);
      this.b = Uint16Array.from(constraints, (k) => k[1]);
      this.length = Float32Array.from(constraints, (k) => k[2]);
      this.strength = Float32Array.from(constraints, (k) => k[3]);
      this.place(0, 0, 0);
    }

    /** Lays the sheet down at rest, or hangs it above the desk when z is given. */
    place(x, y, angle, z = 0) {
      this.floor.set(this.level);
      const cos = Math.cos(angle);
      const sin = Math.sin(angle);
      for (let i = 0; i < this.count; i++) {
        const u = this.rest[i * 2];
        const v = this.rest[i * 2 + 1];
        this.position[i * 3] = x + u * cos - v * sin;
        this.position[i * 3 + 1] = y + u * sin + v * cos;
        this.position[i * 3 + 2] = z + this.floor[i];
      }
      this.previous.set(this.position);
      this.held = null;
      this.measure();
      this.updateNormals();
      this.wake();
    }

    wake() {
      this.asleep = false;
      this.idle = 0;
    }

    /** Best rigid fit of the sheet: used for stacking, homing and hit areas. */
    measure() {
      const { position, columns, rows, count, pose } = this;
      let x = 0;
      let y = 0;
      let z = 0;
      for (let i = 0; i < count; i++) {
        x += position[i * 3];
        y += position[i * 3 + 1];
        z += position[i * 3 + 2];
      }
      const middle = Math.floor(rows / 2) * columns;
      const left = middle * 3;
      const right = (middle + columns - 1) * 3;
      pose.x = x / count;
      pose.y = y / count;
      pose.z = z / count;
      pose.angle = Math.atan2(position[right + 1] - position[left + 1], position[right] - position[left]);
      return pose;
    }

    /** Whether a desk position lies under this sheet, with some margin around its edge. */
    covers(x, y, margin) {
      const { pose } = this;
      const dx = x - pose.x;
      const dy = y - pose.y;
      const cos = Math.cos(pose.angle);
      const sin = Math.sin(pose.angle);
      return (
        Math.abs(dx * cos + dy * sin) < this.width / 2 + margin &&
        Math.abs(dy * cos - dx * sin) < this.height / 2 + margin
      );
    }

    /** Rests every point on the sheets below it. Corners stay flat while another sheet is on top. */
    settleOn(below, above) {
      const { position, level, bend, count } = this;
      for (let i = 0; i < count; i++) {
        const x = position[i * 3];
        const y = position[i * 3 + 1];
        let height = 0;
        for (const other of below) if (other.covers(x, y, 22)) height += STACK_GAP;
        let free = 1;
        for (const other of above) if (!other.held && other.covers(x, y, 26)) free = 0;
        level[i] = height + bend[i] * free;
      }
    }

    grab(index, x, y, lift = LIFT) {
      const p = this.position;
      this.held = {
        index,
        x: p[index * 3],
        y: p[index * 3 + 1],
        z: p[index * 3 + 2],
        toX: x,
        toY: y,
        lift,
        reach: this.reachFrom(index),
      };
      this.home = null;
      this.wake();
    }

    /** Distance from one point to every other: a held sheet must never look stretched. */
    reachFrom(index) {
      const reach = new Float32Array(this.count);
      for (let i = 0; i < this.count; i++) {
        reach[i] = Math.hypot(
          this.rest[i * 2] - this.rest[index * 2],
          this.rest[i * 2 + 1] - this.rest[index * 2 + 1],
        );
      }
      return reach;
    }

    drag(x, y) {
      if (!this.held) return;
      this.held.toX = x;
      this.held.toY = y;
      this.wake();
    }

    release(vx = 0, vy = 0) {
      if (!this.held) return;
      this.held = null;
      const speed = Math.hypot(vx, vy);
      if (speed > 60) this.push(vx, vy, 0, clamp(2200 / speed, 0, 1) * 0.55);
      this.wake();
    }

    /** Adds velocity in px/s to the whole sheet. */
    push(vx, vy, vz, share = 1) {
      const { position, previous, count } = this;
      for (let i = 0; i < count; i++) {
        const k = i * 3;
        const keep = 1 - share;
        previous[k] = position[k] - ((position[k] - previous[k]) * keep + vx * share * SUBSTEP);
        previous[k + 1] = position[k + 1] - ((position[k + 1] - previous[k + 1]) * keep + vy * share * SUBSTEP);
        previous[k + 2] = position[k + 2] - ((position[k + 2] - previous[k + 2]) * keep + vz * SUBSTEP);
      }
      this.wake();
    }

    spin(rate) {
      const { position, previous, count, pose } = this;
      for (let i = 0; i < count; i++) {
        const k = i * 3;
        previous[k] += (position[k + 1] - pose.y) * rate * SUBSTEP;
        previous[k + 1] -= (position[k] - pose.x) * rate * SUBSTEP;
      }
      this.wake();
    }

    /** Tilts the sheet in the air, so it catches the wind on its way down. */
    tilt(alongX, alongY) {
      const { position, previous, rest, count } = this;
      for (let i = 0; i < count; i++) position[i * 3 + 2] += rest[i * 2] * alongX + rest[i * 2 + 1] * alongY;
      previous.set(position);
    }

    /** A gust from a passing hand. Edges lift easily, the middle hardly at all. */
    blow(x, y, vx, vy, radius) {
      const { position, previous, rest, count, width, height } = this;
      const speed = Math.min(Math.hypot(vx, vy), 2600);
      let touched = false;
      for (let i = 0; i < count; i++) {
        const k = i * 3;
        const d = Math.hypot(position[k] - x, position[k + 1] - y);
        if (d > radius) continue;
        const near = (1 - d / radius) ** 2;
        const edge = Math.max(Math.abs(rest[i * 2]) / width, Math.abs(rest[i * 2 + 1]) / height) * 2;
        previous[k + 2] -= speed * 0.16 * near * edge ** 4 * SUBSTEP;
        previous[k] -= vx * 0.02 * near * edge * SUBSTEP;
        previous[k + 1] -= vy * 0.02 * near * edge * SUBSTEP;
        touched = true;
      }
      if (touched) this.wake();
    }

    /** Squeezes the sheet into a ball: every fibre shortens by a different amount. */
    crumple(seed = 1) {
      const random = seeded(seed * 101);
      const { count, previous, length, strength } = this;
      this.squeeze = { amount: 0, from: length.slice(), fold: Float32Array.from(length, () => 0.42 + random() * 0.5) };
      for (let c = 0; c < strength.length; c++) if (strength[c] < 0.5) strength[c] = 0.02;
      for (let i = 0; i < count; i++) {
        previous[i * 3] -= (random() - 0.5) * 2.4;
        previous[i * 3 + 1] -= (random() - 0.5) * 2.4;
        previous[i * 3 + 2] -= random() * 3.4;
      }
      this.wake();
    }

    /** Advances the simulation. Returns true while the sheet still moves. */
    step(seconds, wind) {
      if (this.asleep) return false;
      const steps = clamp(Math.round(seconds / SUBSTEP), 1, MAX_SUBSTEPS);
      const { x: fromX, y: fromY } = this.pose;
      const { floor, level, squeeze } = this;
      if (squeeze && squeeze.amount < 1) {
        squeeze.amount = Math.min(1, squeeze.amount + seconds / 0.3);
        for (let c = 0; c < squeeze.from.length; c++) this.length[c] = squeeze.from[c] * (1 - squeeze.amount * squeeze.fold[c]);
      }
      for (let i = 0; i < floor.length; i++) floor[i] += (level[i] - floor[i]) * 0.3;
      for (let s = 0; s < steps; s++) this.substep(wind, 1 - s / steps);
      this.measure();
      this.pose.vx = (this.pose.x - fromX) / (steps * SUBSTEP);
      this.pose.vy = (this.pose.y - fromY) / (steps * SUBSTEP);
      this.updateNormals();

      let fastest = 0;
      const { position, previous, count } = this;
      for (let i = 0; i < count; i++) {
        const k = i * 3;
        const d =
          (position[k] - previous[k]) ** 2 +
          (position[k + 1] - previous[k + 1]) ** 2 +
          (position[k + 2] - previous[k + 2]) ** 2;
        if (d > fastest) fastest = d;
      }
      const speed = Math.sqrt(fastest) / SUBSTEP;
      this.idle = speed < SLEEP_SPEED && !this.held ? this.idle + seconds : 0;
      if (this.idle > SLEEP_AFTER) {
        this.previous.set(this.position);
        this.asleep = true;
      }
      return !this.asleep;
    }

    substep(wind, left) {
      const { position, previous, normal, floor, count, held, home, pose } = this;
      const h = SUBSTEP;
      const fall = GRAVITY * h * h;
      const slip = 1 - Math.exp(-AIR_EDGEWISE * h);

      let pullX = 0;
      let pullY = 0;
      let turn = 0;
      if (home) {
        const ease = home.strength * h * h;
        const brake = 2 * Math.sqrt(home.strength) * h * h;
        pullX = (home.x - pose.x) * ease - pose.vx * brake;
        pullY = (home.y - pose.y) * ease - pose.vy * brake;
        turn = Math.atan2(Math.sin(home.angle - pose.angle), Math.cos(home.angle - pose.angle)) * ease;
        if (home.upright) this.steady(1 - Math.exp(-home.upright * h));
      }

      for (let i = 0; i < count; i++) {
        const k = i * 3;
        let dx = position[k] - previous[k];
        let dy = position[k + 1] - previous[k + 1];
        let dz = position[k + 2] - previous[k + 2];
        const nx = normal[k];
        const ny = normal[k + 1];
        const nz = normal[k + 2];
        // Close to the desk the trapped air carries the sheet: it settles instead of slapping down.
        const height = position[k + 2] - floor[i];
        const cushion = height < 60 ? 1 + 5 * (1 - height / 60) : 1;
        const resist = 1 - Math.exp(-AIR_BROADSIDE * cushion * h);
        const rx = dx - wind.x * h;
        const ry = dy - wind.y * h;
        const rz = dz - wind.z * h;
        const across = rx * nx + ry * ny + rz * nz;
        dx -= nx * across * resist + (rx - nx * across) * slip;
        dy -= ny * across * resist + (ry - ny * across) * slip;
        dz -= nz * across * resist + (rz - nz * across) * slip;
        previous[k] = position[k];
        previous[k + 1] = position[k + 1];
        previous[k + 2] = position[k + 2];
        position[k] += dx + pullX - (position[k + 1] - pose.y) * turn;
        position[k + 1] += dy + pullY + (position[k] - pose.x) * turn;
        position[k + 2] += dz - fall;
      }

      if (held) {
        const ease = 1 / Math.max(1, left * 6);
        held.x += (held.toX - held.x) * ease;
        held.y += (held.toY - held.y) * ease;
        held.z += (floor[held.index] + held.lift - held.z) * 0.06;
      }

      for (let n = 0; n < ITERATIONS; n++) {
        this.solve();
        if (held) this.hold();
      }

      for (let i = 0; i < count; i++) {
        const k = i * 3;
        if (position[k + 2] > floor[i]) continue;
        position[k + 2] = floor[i];
        previous[k + 2] = floor[i];
        previous[k] += (position[k] - previous[k]) * FRICTION;
        previous[k + 1] += (position[k + 1] - previous[k + 1]) * FRICTION;
      }
      if (held) this.pin();
    }

    /** Pulls a flying sheet gently towards flat and face up. It may flap, but never lands on its face. */
    steady(share) {
      const { position, previous, rest, count, pose } = this;
      const cos = Math.cos(pose.angle);
      const sin = Math.sin(pose.angle);
      for (let i = 0; i < count; i++) {
        const k = i * 3;
        const u = rest[i * 2];
        const v = rest[i * 2 + 1];
        const x = (pose.x + u * cos - v * sin - position[k]) * share;
        const y = (pose.y + u * sin + v * cos - position[k + 1]) * share;
        const z = (pose.z - position[k + 2]) * share;
        position[k] += x;
        position[k + 1] += y;
        position[k + 2] += z;
        previous[k] += x * 0.6;
        previous[k + 1] += y * 0.6;
        previous[k + 2] += z * 0.6;
      }
    }

    solve() {
      const { position, a, b, length, strength } = this;
      for (let c = 0; c < a.length; c++) {
        const i = a[c] * 3;
        const j = b[c] * 3;
        const dx = position[j] - position[i];
        const dy = position[j + 1] - position[i + 1];
        const dz = position[j + 2] - position[i + 2];
        const d = Math.sqrt(dx * dx + dy * dy + dz * dz) || 1e-6;
        const share = ((d - length[c]) / d) * 0.5 * strength[c];
        position[i] += dx * share;
        position[i + 1] += dy * share;
        position[i + 2] += dz * share;
        position[j] -= dx * share;
        position[j + 1] -= dy * share;
        position[j + 2] -= dz * share;
      }
    }

    pin() {
      const { position, held } = this;
      const k = held.index * 3;
      position[k] = held.x;
      position[k + 1] = held.y;
      position[k + 2] = held.z;
    }

    hold() {
      this.pin();
      const { position, held, count } = this;
      for (let i = 0; i < count; i++) {
        const k = i * 3;
        const dx = position[k] - held.x;
        const dy = position[k + 1] - held.y;
        const dz = position[k + 2] - held.z;
        const d = Math.sqrt(dx * dx + dy * dy + dz * dz);
        const most = held.reach[i];
        if (d <= most || !most) continue;
        const scale = most / d;
        position[k] = held.x + dx * scale;
        position[k + 1] = held.y + dy * scale;
        position[k + 2] = held.z + dz * scale;
      }
    }

    updateNormals() {
      const { position: p, normal, columns, rows } = this;
      for (let r = 0; r < rows; r++) {
        const up = (r ? r - 1 : r) * columns;
        const down = (r < rows - 1 ? r + 1 : r) * columns;
        for (let c = 0; c < columns; c++) {
          const row = r * columns;
          const w = (row + (c ? c - 1 : c)) * 3;
          const e = (row + (c < columns - 1 ? c + 1 : c)) * 3;
          const n = (up + c) * 3;
          const s = (down + c) * 3;
          const ux = p[e] - p[w];
          const uy = p[e + 1] - p[w + 1];
          const uz = p[e + 2] - p[w + 2];
          const vx = p[s] - p[n];
          const vy = p[s + 1] - p[n + 1];
          const vz = p[s + 2] - p[n + 2];
          const x = uy * vz - uz * vy;
          const y = uz * vx - ux * vz;
          const z = ux * vy - uy * vx;
          const scale = 1 / (Math.sqrt(x * x + y * y + z * z) || 1);
          const k = (row + c) * 3;
          normal[k] = x * scale;
          normal[k + 1] = y * scale;
          normal[k + 2] = z * scale;
        }
      }
    }
  }

  return Sheet;
})();
