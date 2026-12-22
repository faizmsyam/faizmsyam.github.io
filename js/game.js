'use strict';

/**
 * Loket Mochi: sort the papers into the app that replaced them.
 *
 * Swipe, press an arrow key or click a folder. Flyers belong nowhere and have to be crumpled.
 * Sometimes a paw holds a sheet down.
 */
const Game = (() => {
  const LIVES = 3;
  const PILE = 3;
  const FIRST_LIMIT = 3.9; // seconds for the first paper
  const SHORTEST = 1.15;
  const QUICKER = 0.968;
  const PAW_TAPS = 3;
  const STILL = { x: 0, y: 0, z: 0 };

  const WAYS = {
    left: { paper: 'invitation', label: 'Undangan', move: [-1, 0] },
    up: { paper: 'letter', label: 'Surat dinas', move: [0, -1] },
    right: { paper: 'receipt', label: 'Struk', move: [1, 0] },
    down: { paper: 'form', label: 'Formulir', move: [0, 1] },
  };
  const KEYS = { ArrowLeft: 'left', ArrowUp: 'up', ArrowRight: 'right', ArrowDown: 'down' };

  // ---------------------------------------------------------------- papers with random contents

  const NAMES = ['Mochi', 'Kopi', 'Klepon', 'Onde', 'Cilok', 'Serabi', 'Dodol', 'Lemper', 'Cendol', 'Kastengel'];
  const PLACES = ['Kolong meja', 'Atas lemari', 'Garasi', 'Tangerang', 'Balik gorden'];
  const LETTERS = [
    ['Permohonan tambahan ikan', 'Sehubungan dengan mangkuk yang kosong sejak pukul 05.00, bersama ini kami mengajukan permohonan tambahan ikan sebanyak 1 (satu) ekor.'],
    ['Izin tidur siang', 'Bersama ini kami mohon izin tidur siang di atas papan ketik mulai pukul 09.00 sampai dengan selesai.'],
    ['Peminjaman kardus', 'Dalam rangka peningkatan mutu istirahat, kami bermaksud meminjam kardus bekas paket selama 7 (tujuh) hari kerja.'],
    ['Laporan cicak masuk', 'Kami laporkan bahwa telah masuk 1 (satu) ekor cicak melalui ventilasi. Situasi aman dan terkendali.'],
  ];

  function contents(paper) {
    const first = pick(NAMES);
    const second = pick(NAMES.filter((name) => name !== first));
    if (paper === 'invitation') return { first, second, hour: pick(['08.00', '10.00', '13.00', '19.00']) };
    if (paper === 'letter') {
      const [subject, body] = pick(LETTERS);
      return { from: first, to: pick(['Kepala Dapur', 'Ketua RT', 'Penghuni Rumah']), subject, body, number: 1 + Math.floor(Math.random() * 98), stamped: 1 };
    }
    if (paper === 'form') {
      return {
        name: first,
        place: pick(PLACES),
        family: [[first, 'Kepala keluarga'], [second, 'Istri'], [pick(NAMES), 'Anak']],
        coat: Math.floor(Math.random() * 3),
        queue: 1 + Math.floor(Math.random() * 180),
        done: Math.floor(Math.random() * 3),
      };
    }
    if (paper === 'receipt') {
      const goods = [...Papers.GOODS].sort(() => Math.random() - 0.5).slice(0, 3 + Math.floor(Math.random() * 3));
      return { cashier: first, seed: Math.floor(Math.random() * 99), items: goods.map(([name, price]) => [name, 1 + Math.floor(Math.random() * 3), price]) };
    }
    return pick(Papers.FLYERS);
  }

  // ---------------------------------------------------------------- game

  function start() {
    const counter = document.querySelector('.counter');
    const $ = (selector) => counter.querySelector(selector);
    const card = $('.counter__card');
    const button = $('.counter__start');
    const canvas = $('.counter__desk');
    const slip = $('.counter__slip');
    const say = $('.counter__say');
    if (!Stage.supported()) {
      $('.counter__rules').textContent = 'Game ini butuh WebGL 2, yang belum didukung browser Anda.';
      button.remove();
      return;
    }

    const stage = new Stage(canvas, { shadowSize: 1024 });
    stage.blinds = 0;
    const arm = Mochi.arm($('.counter__arm'));
    const trays = Object.fromEntries(Object.keys(WAYS).map((way) => [way, $(`.tray[data-way="${way}"]`)]));
    const timer = $('.counter__timer');
    const score = $('.counter__score b');
    const roll = new Spring(0, (value) => { score.textContent = Math.round(value); }, { stiffness: 220, damping: 28 });

    let state = 'ready';
    let width = 0;
    let height = 0;
    let tall = 300; // height of a sheet on the desk
    let pile = []; // bottom to top: the last one is being served
    let flying = [];
    let paw = null;
    let holding = null;
    let game = null;
    let visible = false;
    let frame = 0;
    let last = 0;
    let dirty = true;
    const seen = new Set(Memory.read('tips', []));
    const pointer = { x: 0, y: 0 };

    const current = () => pile[pile.length - 1];
    const middle = () => ({ x: width / 2, y: height / 2 - (width < 720 ? 6 : 4) });
    const local = (x, y) => {
      const box = counter.getBoundingClientRect();
      return [x - box.left, y - box.top];
    };

    // -------------------------------------------------------------- pile

    function next() {
      if (game?.lesson.length) return game.lesson.pop();
      if (game && game.filed >= 4 && game.sinceFlyer > 2 && Math.random() < 0.2) return null;
      return pick(Object.keys(WAYS));
    }

    /** New papers slide in at the bottom, so the next one always shows around the edges. */
    function deal() {
      const way = next();
      const paper = way ? WAYS[way].paper : 'flyer';
      if (game) game.sinceFlyer = way ? game.sinceFlyer + 1 : 0;
      const [w, h] = Papers.SIZE[paper];
      const scale = (tall / 504) * (paper === 'flyer' ? 1.12 : 1);
      const ratio = Math.min(devicePixelRatio || 1, 2);
      const sheet = new Sheet({ width: w * scale, height: h * scale, cell: Math.max(11, 17 * (tall / 320)), seed: 1 + Math.floor(Math.random() * 999), curl: 5 });
      const item = stage.add(sheet, Papers.image(paper, contents(paper), clamp(scale * ratio * 1.1, 0.8, 2.4)));
      const { x, y } = middle();
      sheet.place(x + (Math.random() - 0.5) * 34, y + (Math.random() - 0.5) * 22, (Math.random() - 0.5) * 0.26);
      pile.unshift({ way, paper, sheet, item, age: 0 });
    }

    function clear() {
      for (const doc of [...pile, ...flying]) stage.remove(doc.item);
      pile = [];
      flying = [];
      paw = null;
      holding = null;
      arm.show(false);
    }

    function settle() {
      const all = [...pile, ...flying].map((doc) => doc.sheet);
      all.forEach((sheet, i) => sheet.settleOn(all.slice(0, i), all.slice(i + 1)));
    }

    // -------------------------------------------------------------- turns

    function serve() {
      while (pile.length < PILE) deal();
      const doc = current();
      doc.limit = Math.max(SHORTEST, FIRST_LIMIT * QUICKER ** game.filed) + (game.filed === 0 ? 2 : 0);
      doc.left = doc.limit += game.grace;
      game.grace = 0;
      doc.sheet.push(0, 0, 230);
      settle();
      if (doc.way && game.filed >= 7 && game.sincePaw > 4 && Math.random() < 0.22) {
        const side = Math.random() < 0.5 ? -1 : 1;
        const { x, y } = middle();
        game.sincePaw = 0;
        doc.left = doc.limit += 1.7;
        paw = {
          phase: 'in', time: 0, taps: PAW_TAPS, shake: 0, scale: clamp(tall / 230, 0.9, 1.5),
          from: { x: x + side * Math.min(width * 0.42, 420), y: height + 40 },
          to: { x: x + side * tall * 0.06, y: y + tall * 0.05 },
        };
        arm.show(true);
        tip('paw', 'Mochi menahan kertasnya. Ketuk cakarnya sampai lepas.');
      } else {
        game.sincePaw += 1;
        if (!doc.way) tip('flyer', 'Ini brosur. Ketuk untuk meremas.');
      }
      say.textContent = doc.way ? WAYS[doc.way].label : 'Brosur';
    }

    function tip(name, message) {
      if (seen.has(name)) return;
      seen.add(name);
      Memory.write('tips', [...seen]);
      const note = $('.counter__tip');
      note.textContent = message;
      note.dataset.show = '';
      setTimeout(() => { delete note.dataset.show; }, 3400);
    }

    function points(way, amount) {
      const tray = way ? trays[way].getBoundingClientRect() : null;
      const box = counter.getBoundingClientRect();
      const label = document.createElement('b');
      label.className = 'counter__points';
      label.textContent = `+${amount}`;
      label.style.left = `${tray ? clamp(tray.left + tray.width / 2 - box.left, 34, width - 34) : width / 2}px`;
      label.style.top = `${tray ? clamp(tray.top + tray.height / 2 - box.top, 40, height - 40) : height / 2}px`;
      counter.append(label);
      label.animate(
        [{ opacity: 0, transform: 'translate(-50%, 0) scale(.6)' }, { opacity: 1, transform: 'translate(-50%, -26px) scale(1)', offset: 0.35 }, { opacity: 0, transform: 'translate(-50%, -64px) scale(1)' }],
        { duration: 760, easing: 'ease-out' },
      ).onfinish = () => label.remove();
    }

    function right(doc, way) {
      game.filed += 1;
      game.combo += 1;
      game.counts[doc.paper] = (game.counts[doc.paper] ?? 0) + 1;
      const times = Math.min(5, 1 + Math.floor(game.combo / 5));
      const amount = 10 * times + Math.round((doc.left / doc.limit) * 10);
      game.score += amount;
      roll.to(game.score, 0);
      points(way, amount);
      const badge = $('.counter__combo');
      const label = times > 1 ? `x${times}` : '';
      if (badge.textContent !== label) {
        badge.textContent = label;
        if (label) {
          badge.animate([{ transform: 'scale(1.9)' }, { transform: 'none' }], { duration: 300, easing: 'ease-out' });
          Sound.level();
        }
      }
    }

    function wrong(message) {
      game.combo = 0;
      game.lives -= 1;
      game.grace = 0.6; // time to look up again
      $('.counter__combo').textContent = '';
      lives();
      Sound.wrong();
      navigator.vibrate?.(60);
      const mark = $('.counter__stamp');
      mark.textContent = message;
      mark.getAnimations().forEach((animation) => animation.cancel());
      mark.animate(
        [
          { opacity: 0, transform: 'translate(-50%, -50%) rotate(-11deg) scale(2.1)' },
          { opacity: 1, transform: 'translate(-50%, -50%) rotate(-11deg) scale(1)', offset: 0.16 },
          { opacity: 1, transform: 'translate(-50%, -50%) rotate(-11deg) scale(1)', offset: 0.72 },
          { opacity: 0, transform: 'translate(-50%, -50%) rotate(-11deg) scale(1)' },
        ],
        { duration: 820, easing: 'ease-out' },
      );
      if (!Motion.reduced) counter.animate([{ transform: 'none' }, { transform: 'translateX(-7px)' }, { transform: 'translateX(5px)' }, { transform: 'none' }], { duration: 220 });
    }

    function lives() {
      [...$('.counter__lives').children].forEach((mark, i) => mark.toggleAttribute('data-gone', i >= game.lives));
      $('.counter__lives').setAttribute('aria-label', `Sisa kesempatan ${game.lives}`);
    }

    /** Takes the served paper off the pile and brings up the next one. */
    function leave(doc, how) {
      pile.pop();
      Object.assign(doc, { ...how, age: 0 });
      flying.push(doc);
      holding = null;
      delete counter.dataset.holding;
      aim(null);
      if (game.lives <= 0) return void setTimeout(over, 700);
      serve();
      return undefined;
    }

    function trayPoint(way) {
      const box = counter.getBoundingClientRect();
      const tray = trays[way].getBoundingClientRect();
      return { x: tray.left + tray.width / 2 - box.left, y: tray.top + tray.height / 2 - box.top };
    }

    function file(way) {
      const doc = current();
      if (state !== 'playing' || !doc || game.lives <= 0) return;
      if (paw && paw.phase !== 'out') return void (paw.shake = 1);
      const { x, y } = trayPoint(way);
      const [mx, my] = WAYS[way].move;
      const good = doc.way === way;
      const { sheet } = doc;
      sheet.release();
      sheet.push(mx * 1500, my * 1500, 330, 0.8);
      sheet.home = { x, y, angle: sheet.pose.angle + (Math.random() - 0.5) * 0.9, strength: 110 };
      Sound.swish();
      if (good) {
        right(doc, way);
        Sound.filed();
        trays[way].animate([{ transform: 'none' }, { transform: `translate(${-mx * 9}px, ${-my * 9}px) scale(1.05)`, offset: 0.55 }, { transform: 'none' }], { duration: 420, easing: 'ease-out' });
      } else {
        wrong('Salah map');
        trays[way].animate([{ transform: 'none' }, { transform: `translate(${mx * 10}px, ${my * 10}px)` }, { transform: 'none' }], { duration: 260 });
      }
      leave(doc, { exit: good ? 'filed' : 'refused', way });
    }

    function crumple() {
      const doc = current();
      if (doc.way) return;
      doc.sheet.release();
      doc.sheet.crumple(Math.floor(Math.random() * 999));
      Sound.crumple();
      right(doc, null);
      leave(doc, { exit: 'crumpled' });
    }

    function late(doc) {
      doc.sheet.release();
      wrong('Telat');
      if (paw) paw.phase = 'out';
      if (paw) paw.time = 0;
      doc.sheet.push((Math.random() - 0.5) * 700, -900, 420, 1);
      doc.sheet.spin(3);
      leave(doc, { exit: 'late' });
    }

    /** One tap means different things, depending on what lies on the counter. */
    function tap() {
      if (state !== 'playing' || !current()) return;
      if (paw && paw.phase !== 'out') {
        paw.taps -= 1;
        paw.shake = 1;
        Sound.tap();
        if (paw.taps <= 0) Object.assign(paw, { phase: 'out', time: 0 });
        return;
      }
      crumple();
    }

    // -------------------------------------------------------------- states

    /** During a round a swipe on the counter files a paper instead of scrolling, so all of it has to be on screen. */
    function bringIntoView() {
      const { top, bottom } = counter.getBoundingClientRect();
      if (top >= 0 && bottom <= innerHeight) return;
      scrollBy({ top: (top + bottom - innerHeight) / 2, behavior: Motion.reduced ? 'instant' : 'smooth' });
    }

    function begin() {
      clear();
      const lesson = Object.keys(WAYS).sort(() => Math.random() - 0.5);
      game = { score: 0, combo: 0, filed: 0, lives: LIVES, counts: {}, lesson, sinceFlyer: 0, sincePaw: 0, grace: 0 };
      roll.set(0);
      lives();
      $('.counter__combo').textContent = '';
      Sound.swish();
      enter('playing');
      serve();
      counter.focus({ preventScroll: true });
      bringIntoView();
    }

    function enter(to) {
      state = to;
      counter.dataset.state = to;
      card.inert = to === 'playing';
      slip.hidden = to !== 'over';
      $('.counter__rules').hidden = to === 'over';
      button.textContent = { ready: 'Mulai', paused: 'Lanjut', over: 'Main lagi' }[to] ?? '';
      wake();
    }

    function over() {
      const best = Memory.read('best', 0);
      const record = game.score > best;
      if (record) Memory.write('best', game.score);
      const rows = [...Object.values(WAYS).map(({ paper, label }) => [label, game.counts[paper] ?? 0]), ['Brosur diremas', game.counts.flyer ?? 0]];
      Papers.print('result', slip, { rows, score: game.score, best: Math.max(best, game.score), record }, 2.5);
      slip.setAttribute('aria-label', `Skor ${game.score}, ${record ? 'rekor baru' : `rekor ${best}`}`);
      Sound.over();
      enter('over');
      if (!Motion.reduced) slip.animate([{ clipPath: 'inset(100% 0 0)', transform: 'translateY(-100%)' }, { clipPath: 'inset(0)', transform: 'none' }], { duration: 900, easing: 'steps(14)' });
      button.focus({ preventScroll: true });
      say.textContent = `Loket tutup. Skor ${game.score}.`;
      clear();
      while (pile.length < PILE) deal();
      settle();
    }

    const pause = () => {
      if (state !== 'playing' || game.lives <= 0) return;
      if (holding) cancelHold();
      enter('paused');
    };

    button.addEventListener('click', () => {
      if (state !== 'paused') return begin();
      enter('playing');
      counter.focus({ preventScroll: true });
      bringIntoView();
      return undefined;
    });
    document.addEventListener('visibilitychange', () => { if (document.hidden) pause(); });

    // -------------------------------------------------------------- input

    function aim(way) {
      for (const [name, tray] of Object.entries(trays)) tray.toggleAttribute('data-aim', name === way);
    }
    const heading = (dx, dy) => (Math.abs(dx) > Math.abs(dy) ? (dx > 0 ? 'right' : 'left') : (dy > 0 ? 'down' : 'up'));

    function cancelHold() {
      const { sheet } = holding;
      sheet.release();
      sheet.home = { ...middle(), angle: 0, strength: 90 };
      holding = null;
      delete counter.dataset.holding;
      aim(null);
    }

    bindDrag(counter, {
      start: ({ x, y, target }) => {
        if (state !== 'playing' || target.closest('button')) return false;
        const [px, py] = local(x, y);
        const { x: cx, y: cy } = middle();
        if (paw && paw.phase !== 'out') {
          if (Math.hypot(px - cx, py - cy) < tall * 0.75) tap();
          return false;
        }
        const doc = current();
        const hit = stage.pick(px, py);
        if (!doc || !hit || hit.item !== doc.item) return false;
        holding = doc;
        doc.sheet.grab(hit.index, px, py, 62);
        Object.assign(pointer, { x: px, y: py });
        counter.dataset.holding = '';
        wake();
        return true;
      },
      move: ({ x, y, dx, dy }) => {
        if (!holding) return;
        [pointer.x, pointer.y] = local(x, y);
        aim(Math.hypot(dx, dy) > 34 ? heading(dx, dy) : null);
        wake();
      },
      end: ({ dx, dy, vx, vy, released }) => {
        if (!holding) return;
        if (released && Math.hypot(dx, dy) < 7) {
          const flyer = !holding.way;
          cancelHold();
          if (flyer) tap();
          return;
        }
        const x = dx + vx * 0.14;
        const y = dy + vy * 0.14;
        if (released && Math.hypot(x, y) > 74) file(heading(x, y));
        else cancelHold();
      },
    });
    for (const [way, tray] of Object.entries(trays)) tray.addEventListener('click', () => file(way));

    addEventListener('keydown', (event) => {
      if (state !== 'playing' || event.metaKey || event.ctrlKey || event.altKey) return;
      if (KEYS[event.key]) file(KEYS[event.key]);
      else if (event.key === ' ' || event.key === 'Enter') {
        if (event.target.closest('.counter__sound')) return;
        if (!event.repeat) tap();
      } else if (event.key === 'Escape') pause();
      else return;
      event.preventDefault();
    });

    const sound = $('.counter__sound');
    const label = () => sound.setAttribute('aria-pressed', String(Sound.on));
    sound.addEventListener('click', () => { Sound.toggle(); label(); });
    label();

    // -------------------------------------------------------------- frame

    function advance(doc, seconds) {
      const { sheet, item } = doc;
      doc.age += seconds;
      if (doc.exit === 'filed') {
        item.dissolve = clamp((doc.age - 0.12) / 0.34, 0, 1);
        return item.dissolve < 1;
      }
      if (doc.exit === 'crumpled') {
        if (doc.age > 0.34 && !sheet.home) {
          sheet.push(620, 260, 760, 1);
          sheet.home = { x: width + tall, y: height + tall * 0.4, angle: 2, strength: 40 };
        }
        item.fade = clamp((0.95 - doc.age) / 0.2, 0, 1);
        return doc.age < 0.95;
      }
      if (doc.exit === 'refused' && doc.age > 0.2 && !doc.bounced) {
        doc.bounced = true;
        sheet.home = null;
        const [mx, my] = WAYS[doc.way].move;
        sheet.push(-mx * 700 + my * 500, -my * 700 + 420, 420, 1);
        sheet.spin(5);
      }
      item.fade = clamp((0.85 - doc.age) / 0.25, 0, 1);
      return doc.age < 0.85;
    }

    function movePaw(seconds) {
      paw.time += seconds;
      paw.shake = Math.max(0, paw.shake - seconds * 4);
      const ease = (t) => 1 - (1 - t) ** 3;
      let reach = 1;
      if (paw.phase === 'in') {
        reach = ease(clamp(paw.time / 0.3, 0, 1));
        if (reach === 1) paw.phase = 'hold';
      } else if (paw.phase === 'out') {
        reach = 1 - ease(clamp(paw.time / 0.35, 0, 1));
      }
      if (paw.phase === 'out' && reach === 0) {
        paw = null;
        arm.show(false);
        return;
      }
      const flinch = 1 - (PAW_TAPS - paw.taps) * 0.05;
      const jolt = Math.sin(paw.time * 60) * paw.shake * 7;
      arm.draw(paw.from, {
        x: lerp(paw.from.x, paw.to.x, reach * flinch) + jolt,
        y: lerp(paw.from.y, paw.to.y, reach * flinch) + jolt * 0.4,
      }, paw.scale);
    }

    function tick(time) {
      frame = 0;
      if (!visible) return;
      const seconds = clamp((time - last) / 1000, 1 / 240, 1 / 12);
      last = time;
      const playing = state === 'playing';
      if (playing && game.lives > 0) {
        const doc = current();
        doc.left -= seconds;
        const share = clamp(doc.left / doc.limit, 0, 1);
        timer.style.setProperty('--left', share.toFixed(3));
        timer.toggleAttribute('data-low', share < 0.32);
        if (doc.left <= 0) late(doc);
      }
      if (holding) {
        const [x, y] = stage.unproject(pointer.x, pointer.y, holding.sheet.held?.z ?? 0);
        holding.sheet.drag(x, y);
      }
      let moving = false;
      if (state !== 'paused') {
        for (const doc of [...pile, ...flying]) {
          if (doc.sheet.step(seconds, STILL)) moving = true;
          if (doc.sheet.home && !doc.exit && Math.hypot(doc.sheet.home.x - doc.sheet.pose.x, doc.sheet.home.y - doc.sheet.pose.y) < 9) doc.sheet.home = null;
        }
        flying = flying.filter((doc) => {
          if (advance(doc, seconds)) return true;
          stage.remove(doc.item);
          dirty = true;
          return false;
        });
        if (paw) movePaw(seconds);
      }
      if (moving || dirty || flying.length) {
        stage.render();
        dirty = false;
      }
      if (playing || moving || flying.length || paw) wake();
    }

    function wake() {
      if (frame || !visible) return;
      last = last && performance.now() - last < 100 ? last : performance.now() - 8;
      frame = requestAnimationFrame(tick);
    }

    function resize() {
      width = counter.clientWidth;
      height = counter.clientHeight;
      const room = width - trays.left.offsetWidth - trays.right.offsetWidth;
      tall = clamp(Math.min(height * 0.5, room * 1.02), 170, 350);
      counter.style.setProperty('--tall', `${tall}px`);
      stage.lampX = width / 2;
      stage.resize(width, height, Math.min(devicePixelRatio || 1, 2));
      if (state === 'playing') pause();
      clear();
      while (pile.length < PILE) deal();
      settle();
      if (state === 'paused') enter('ready');
      dirty = true;
      wake();
    }

    let started = false;
    whenVisible(counter, (now) => {
      visible = now;
      if (!now) return pause();
      if (!started) {
        started = true;
        resize();
        new ResizeObserver(() => {
          if (counter.clientWidth === width && Math.abs(counter.clientHeight - height) < 90) return;
          resize();
        }).observe(counter);
      }
      dirty = true;
      wake();
      return undefined;
    });
    Lamp.onChange((night) => {
      stage.night = clamp(night, 0, 1);
      dirty = true;
      wake();
    });
    stage.night = Lamp.night;
    stage.onRestore = () => { dirty = true; wake(); };
    const best = Memory.read('best', 0);
    if (best) $('.counter__best').textContent = `Rekor Anda ${best}`;
    enter('ready');
  }

  return { start };
})();
