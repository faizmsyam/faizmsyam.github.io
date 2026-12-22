'use strict';

/** The desk at the top of the page: sheets to throw around, and a cat who wants them too. */
const Hero = (() => {
  // Home positions are measured from the middle of the free area, in units of the layout scale.
  const SHEETS = [
    { paper: 'form', width: 290, height: 406, seed: 4, wide: [188, 74, 0.085], narrow: [128, 26, 0.09] },
    { paper: 'letter', width: 300, height: 420, seed: 3, data: { stamped: 1 }, wide: [-62, -52, -0.115], narrow: [-52, -26, -0.1] },
    { paper: 'receipt', width: 184, height: 368, seed: 6, wide: [112, -128, -0.2], narrow: [262, -18, -0.13] },
    { paper: 'invitation', width: 252, height: 353, seed: 5, data: { reply: 'hadir' }, wide: [-246, 86, 0.14], narrow: [-226, 34, 0.12] },
    { paper: 'notebook', width: 384, height: 240, seed: 8, wide: [2, 206, -0.05], narrow: [16, 150, -0.05] },
  ];
  const STILL = { x: 0, y: 0, z: 0 };
  // The sheets lie beside the title on wide screens and on phones held sideways, and below it otherwise.
  const beside = matchMedia('(min-width: 900px), (min-width: 640px) and (max-height: 520px)');
  const BAR = 62; // height of the navigation above the desk, and of the folder tabs below it
  const ABOVE = 326; // how far the pile reaches up and down from its middle, in layout units
  const BELOW = 336;

  /** Without WebGL the sheets still lie on the desk, they just cannot be picked up. */
  function flat(hero, canvas) {
    canvas.remove();
    hero.querySelector('.hero__hint').remove();
    const desk = document.createElement('div');
    desk.className = 'hero__flat';
    desk.setAttribute('aria-hidden', 'true');
    for (const spec of SHEETS) {
      const [x, y, angle] = spec.wide;
      const sheet = Papers.image(spec.paper, spec.data, 1.6);
      sheet.style.cssText = `width: ${spec.width}px; transform: translate(-50%, -50%) translate(${x}px, ${y}px) rotate(${angle}rad)`;
      desk.append(sheet);
    }
    hero.append(desk);
  }

  function start() {
    const hero = document.querySelector('.hero');
    const canvas = hero.querySelector('.hero__desk');
    if (!Stage.supported()) return void flat(hero, canvas);

    const copy = hero.querySelector('.hero__copy');
    const stage = new Stage(canvas);
    let width = 0;
    let height = 0;
    let order = [];
    let holding = null;
    let visible = false;
    let frame = 0;
    let last = 0;
    let dirty = true;
    let slow = 0;
    let quality = Math.min(devicePixelRatio || 1, 2);
    const pointer = { x: 0, y: 0, time: 0, inside: false };

    const homes = () => {
      const wide = beside.matches;
      const top = wide ? 0 : copy.offsetTop + copy.offsetHeight;
      const scale = wide
        ? clamp(Math.min(width / 1440, height / 820, (height - 2 * BAR) / (ABOVE + BELOW)), 0.44, 1.75)
        : clamp(Math.min(width / 690, (height - top) / 400), 0.4, 0.95);
      const x = wide ? width * 0.735 : width / 2;
      const y = wide ? Math.max(height * 0.46, BAR + ABOVE * scale) : (top + height) / 2;
      return SHEETS.map((spec) => {
        const [dx, dy, angle] = wide ? spec.wide : spec.narrow;
        return { x: x + dx * scale, y: y + dy * scale, angle, scale };
      });
    };

    /** Works out who lies on whom, but only after something has really moved. */
    const settle = () => {
      const still = order.every(({ pose, seen }) => seen && Math.abs(pose.x - seen.x) + Math.abs(pose.y - seen.y) + Math.abs(pose.angle - seen.angle) * 90 < 0.6);
      if (still) return;
      for (const sheet of order) sheet.seen = { ...sheet.pose };
      order.forEach((sheet, i) => sheet.settleOn(order.slice(0, i), order.slice(i + 1)));
    };

    const build = (toss) => {
      for (const item of [...stage.items]) stage.remove(item);
      order = homes().map((home, i) => {
        const spec = SHEETS[i];
        const sheet = new Sheet({
          width: spec.width * home.scale,
          height: spec.height * home.scale,
          cell: 17 * Math.max(0.62, home.scale),
          seed: spec.seed,
        });
        const [paperWidth] = Papers.SIZE[spec.paper];
        const sharp = clamp((spec.width * home.scale * quality * 1.15) / paperWidth, 0.8, 3);
        stage.add(sheet, Papers.image(spec.paper, spec.data, sharp));
        sheet.place(home.x, home.y, home.angle);
        sheet.resting = home;
        return sheet;
      });
      settle();
      order.forEach((sheet, i) => {
        const { x, y, angle } = sheet.resting;
        if (!toss) return sheet.place(x, y, angle);
        // Tossed onto the desk from the top right, one after the other.
        const flight = 0.62;
        const { scale } = sheet.resting;
        const far = (620 + i * 260) * scale;
        sheet.place(x + 420 * scale, y - far, angle - 0.7 + i * 0.12, (210 + i * 26) * scale);
        sheet.tilt(0.2, -0.1);
        sheet.push((-420 * scale) / flight, far / (flight + i * 0.11), 0);
        sheet.home = { x, y, angle, strength: 34, upright: 1.8 };
        sheet.arriving = true;
        return undefined;
      });
      dirty = true;
      wake();
    };

    const front = (sheet) => {
      sheet.arriving = false;
      order.splice(order.indexOf(sheet), 1);
      order.push(sheet);
      for (const other of order) {
        other.seen = null;
        other.wake();
      }
    };

    /** Sheets that slide off the desk are blown back by a draught. */
    const keepInside = (sheet) => {
      if (sheet.held) return;
      const { x, y, angle } = sheet.pose;
      if (sheet.arriving) {
        if (Math.hypot(sheet.home.x - x, sheet.home.y - y) > 7 || sheet.pose.z > 26) return;
        sheet.arriving = false;
        sheet.home = null;
      }
      const top = Math.min(height * 0.2, beside.matches ? 90 : 70);
      const inX = clamp(x, width * 0.06, width * 0.94);
      const inY = clamp(y, top, height - 50);
      if (Math.abs(inX - x) + Math.abs(inY - y) > 1) {
        const goalX = clamp(x, width * 0.16, width * 0.84);
        const goalY = clamp(y, height * 0.24, height * 0.8);
        if (!sheet.home) sheet.push(0, 0, 260);
        sheet.home = { x: goalX, y: goalY, angle, strength: 22 };
        sheet.wake();
      } else if (sheet.home && Math.hypot(sheet.home.x - x, sheet.home.y - y) < 26) {
        sheet.home = null;
      }
    };

    const cat = Cat(hero, {
      get size() { return { width, height }; },
      nearest(x, y, reach) {
        let best = null;
        for (const item of stage.items) {
          const p = item.sheet.position;
          for (let i = 0; i < item.sheet.count; i += 3) {
            const d = Math.hypot(p[i * 3] - x, p[i * 3 + 1] - y);
            if (d > reach[0] && d < reach[1] && p[i * 3 + 1] < y - 40 && (!best || d < best.d)) best = { sheet: item.sheet, i, d };
          }
        }
        if (!best) return null;
        // The paw lands on whatever lies on top there.
        const p = best.sheet.position;
        const hit = stage.pick(p[best.i * 3], p[best.i * 3 + 1]);
        return hit ? { sheet: hit.item.sheet, index: hit.index } : null;
      },
      take(sheet) { front(sheet); wake(); },
      busy: () => Boolean(holding),
      wake: () => wake(),
    });

    const tick = (time) => {
      frame = 0;
      if (!visible) return;
      const seconds = clamp((time - last) / 1000, 1 / 240, 1 / 12);
      last = time;
      if (holding) {
        const [x, y] = stage.unproject(pointer.x, pointer.y, holding.held?.z ?? 0);
        holding.drag(x, y);
      }
      let moving = false;
      if (order.some((sheet) => !sheet.asleep)) {
        settle();
        for (const sheet of order) {
          if (sheet.step(seconds, STILL)) moving = true;
          keepInside(sheet);
        }
      }
      const busy = cat.step(seconds, order);
      if (moving || dirty) {
        stage.render();
        dirty = false;
        adapt(time);
      }
      if (moving || busy || dirty) wake();
    };

    /** Lowers the resolution step by step if the device cannot keep up. */
    let previous = 0;
    const adapt = (time) => {
      const gap = time - previous;
      previous = time;
      if (gap > 400) return;
      slow = gap > 30 ? slow + 1 : Math.max(0, slow - 0.5);
      if (slow < 12 || quality <= 0.7) return;
      slow = 0;
      quality = Math.max(0.7, quality * 0.75);
      stage.resize(width, height, quality);
      dirty = true;
    };

    function wake() {
      if (frame || !visible) return;
      last = last && performance.now() - last < 100 ? last : performance.now() - 8;
      frame = requestAnimationFrame(tick);
    }

    const resize = (toss) => {
      width = canvas.clientWidth;
      height = canvas.clientHeight;
      stage.resize(width, height, quality);
      stage.lampX = document.querySelector('.cord').offsetLeft + 140;
      build(toss);
    };

    const local = (x, y) => {
      const box = hero.getBoundingClientRect();
      return [x - box.left, y - box.top];
    };

    let swallow = false;
    bindDrag(hero, {
      axis: 'x',
      start: ({ x, y, target }) => {
        if (target.closest('.mochi')) return false;
        const [px, py] = local(x, y);
        const hit = stage.pick(px, py);
        if (!hit) return false;
        holding = hit.item.sheet;
        front(holding);
        holding.grab(hit.index, px, py);
        Object.assign(pointer, { x: px, y: py });
        hero.dataset.holding = '';
        swallow = true;
        wake();
        return true;
      },
      move: ({ x, y }) => {
        [pointer.x, pointer.y] = local(x, y);
        wake();
      },
      end: ({ vx, vy }) => {
        const limit = 3200 / Math.max(3200, Math.hypot(vx, vy));
        holding?.release(vx * limit, vy * limit);
        holding = null;
        delete hero.dataset.holding;
        setTimeout(() => { swallow = false; });
        wake();
      },
    });
    // A sheet covers what is underneath: letting go of it must not press the link below.
    hero.addEventListener('click', (event) => {
      if (!swallow) return;
      event.preventDefault();
      event.stopPropagation();
    }, true);

    hero.addEventListener('pointermove', (event) => {
      if (event.pointerType !== 'mouse') return;
      const [x, y] = local(event.clientX, event.clientY);
      const seconds = (event.timeStamp - pointer.time) / 1000;
      if (!holding) {
        if (pointer.inside && seconds > 0 && seconds < 0.1 && !Motion.reduced) {
          const vx = (x - pointer.x) / seconds;
          const vy = (y - pointer.y) / seconds;
          if (Math.hypot(vx, vy) > 500) {
            for (const sheet of order) sheet.blow(x, y, vx, vy, 120);
            wake();
          }
        }
        hero.toggleAttribute('data-over', Boolean(stage.pick(x, y)));
        Object.assign(pointer, { x, y });
      }
      Object.assign(pointer, { time: event.timeStamp, inside: true });
      cat.look(x, y);
    });
    hero.addEventListener('pointerleave', () => { pointer.inside = false; });

    Lamp.onChange((night) => {
      stage.night = clamp(night, 0, 1);
      dirty = true;
      wake();
    });
    stage.night = Lamp.night;
    stage.onRestore = () => { dirty = true; wake(); };

    let started = false;
    whenVisible(hero, (now) => {
      visible = now;
      if (!now) return;
      if (!started) {
        started = true;
        resize(!Motion.reduced && scrollY < innerHeight * 0.4);
        new ResizeObserver(() => {
          // Mobile browsers change the height whenever the address bar slides away.
          if (canvas.clientWidth === width && Math.abs(canvas.clientHeight - height) < 120) return;
          resize(false);
        }).observe(canvas);
      }
      dirty = true;
      wake();
    });
  }

  // ---------------------------------------------------------------- Mochi

  /** Eyes follow the pointer. Now and then a paw comes up and steals a sheet. */
  function Cat(hero, desk) {
    const body = hero.querySelector('.mochi');
    const head = body.querySelector('.mochi__head');
    const face = body.querySelector('.mochi__face');
    const pupils = body.querySelectorAll('.mochi__pupil');
    const [left, right] = body.querySelectorAll('.mochi__ear');
    const arm = Mochi.arm(hero.querySelector('.hero__arm'));

    let steal = null;
    let rest = 7;
    let gaze = 0;

    const look = (x, y) => {
      const scale = body.offsetWidth / 178;
      const cx = body.offsetLeft + body.offsetWidth / 2;
      const cy = body.offsetTop - 34 * scale;
      const dx = x - cx;
      const dy = y - cy;
      const far = Math.hypot(dx, dy) || 1;
      const amount = clamp(far / 260, 0, 1);
      const nx = (dx / far) * amount;
      const ny = (dy / far) * amount;
      for (const pupil of pupils) pupil.style.transform = `translate(${(nx * 9).toFixed(1)}px, ${(ny * 5.5).toFixed(1)}px)`;
      face.style.transform = `translate(${(nx * 5).toFixed(1)}px, ${(ny * 4).toFixed(1)}px) rotate(${(nx * 4).toFixed(1)}deg)`;
      left.style.transform = `rotate(${(nx * 7 - amount * 2).toFixed(1)}deg)`;
      right.style.transform = `rotate(${(nx * 7 + amount * 2).toFixed(1)}deg)`;
      gaze = 1.6;
    };

    const shoulder = () => {
      const scale = body.offsetWidth / 178;
      return { x: body.offsetLeft + body.offsetWidth / 2 + 58 * scale, y: body.offsetTop + 26 * scale, scale };
    };

    const begin = () => {
      if (steal || desk.busy()) return false;
      const from = shoulder();
      const target = desk.nearest(from.x, from.y, [70 * from.scale, 430 * Math.max(from.scale, 0.8)]);
      if (!target) return false;
      steal = { ...target, phase: 'reach', time: 0, from, x: from.x, y: from.y };
      arm.show(true);
      body.dataset.reaching = '';
      return true;
    };

    const easeOut = (t) => 1 - (1 - t) ** 3;
    const easeInOut = (t) => (t < 0.5 ? 4 * t ** 3 : 1 - (-2 * t + 2) ** 3 / 2);

    const step = (seconds, order) => {
      gaze -= seconds;
      if (!steal) {
        // Nobody is pointing at anything: watch whatever moves.
        if (gaze < 0) {
          const fastest = order.reduce((best, sheet) => (Math.hypot(sheet.pose.vx, sheet.pose.vy) > Math.hypot(best.pose.vx, best.pose.vy) ? sheet : best), order[0]);
          if (fastest && Math.hypot(fastest.pose.vx, fastest.pose.vy) > 60) look(fastest.pose.x, fastest.pose.y);
        }
        return false;
      }
      steal.time += seconds;
      const { sheet, index, from, phase } = steal;
      const p = sheet.position;
      if (phase === 'reach') {
        const t = clamp(steal.time / 0.42, 0, 1);
        steal.toX = p[index * 3];
        steal.toY = p[index * 3 + 1];
        steal.x = lerp(from.x, steal.toX, easeOut(t));
        steal.y = lerp(from.y, steal.toY, easeOut(t));
        if (t === 1) {
          if (desk.busy()) return retreat();
          Object.assign(steal, { phase: 'pull', time: -0.16 });
          desk.take(sheet);
          sheet.grab(index, steal.x, steal.y, 7);
        }
      } else if (phase === 'pull') {
        const t = easeInOut(clamp(steal.time / 0.75, 0, 1));
        steal.x = lerp(steal.toX, from.x + (steal.toX - from.x) * 0.42, t);
        steal.y = lerp(steal.toY, from.y + (steal.toY - from.y) * 0.42, t);
        if (!sheet.held) return retreat();
        sheet.drag(steal.x, steal.y);
        if (steal.time >= 0.75) {
          sheet.release(0, 160);
          return retreat();
        }
      } else {
        const t = easeInOut(clamp(steal.time / 0.5, 0, 1));
        steal.x = lerp(steal.toX, from.x, t);
        steal.y = lerp(steal.toY, from.y + 30, t);
        if (steal.time >= 0.5) {
          steal = null;
          arm.show(false);
          delete body.dataset.reaching;
          return false;
        }
      }
      look(steal.x, steal.y);
      arm.draw(from, steal, from.scale);
      return true;
    };
    const retreat = () => {
      Object.assign(steal, { phase: 'back', time: 0, toX: steal.x, toY: steal.y });
      return true;
    };

    head.addEventListener('click', () => { if (begin()) desk.wake(); });
    // Left alone for a while, he helps himself. Only a few times: it should stay a surprise.
    let turns = 0;
    setInterval(() => {
      if (Motion.reduced || document.hidden || scrollY > innerHeight * 0.5 || turns >= 3) return;
      rest -= 1;
      if (rest > 0) return;
      if (begin()) {
        turns += 1;
        desk.wake();
      }
      rest = 16 + turns * 8;
    }, 1000);
    for (const type of ['pointerdown', 'keydown']) addEventListener(type, () => { rest = Math.max(rest, 10); }, { passive: true });

    return { step, look };
  }

  return { start };
})();
