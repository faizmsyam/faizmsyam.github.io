'use strict';

/** The app folders: a scanner that turns each sheet into its app, and one small control per folder. */
const Folders = (() => {
  const $ = (selector, scope = document) => scope.querySelector(selector);
  const $$ = (selector, scope = document) => [...scope.querySelectorAll(selector)];
  const dot = (date) => `${Papers.two(date.getHours())}.${Papers.two(date.getMinutes())}`;

  /** Ragged column of squares used as the edge between paper and app. */
  function pixelEdge() {
    const random = seeded(9);
    let squares = '';
    for (let column = 0; column < 4; column++) {
      for (let row = 0; row < 16; row++) {
        if (random() < [0.92, 0.68, 0.4, 0.16][column]) squares += `M${column * 7} ${row * 7}h7v7h-7z`;
      }
    }
    const svg = `<svg xmlns='http://www.w3.org/2000/svg' width='28' height='112'><path d='${squares}'/></svg>`;
    document.documentElement.style.setProperty('--pixels', `url("data:image/svg+xml,${encodeURIComponent(svg)}")`);
  }

  class Scanner {
    constructor(figure) {
      this.figure = figure;
      this.canvas = $('.scan__paper', figure);
      this.name = figure.dataset.paper;
      this.data = {};
      this.scale = 0;
      this.touched = false;
      figure.insertAdjacentHTML('beforeend', `
        <div class="scan__beam"><span class="scan__grip"><svg viewBox="0 0 26 14" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M7 1 1 7l6 6M19 1l6 6-6 6"/></svg></span></div>
        <input class="scan__range" type="range" min="0" max="100" value="0" aria-label="Pindai dari kertas ke aplikasi">`);
      this.range = $('.scan__range', figure);
      this.spring = new Spring(0, (x) => this.show(x), { stiffness: 90, damping: 17 });
      this.spring.set(0);

      this.range.addEventListener('input', () => {
        this.touched = true;
        this.spring.set(Number(this.range.value));
      });
      const follow = (point) => {
        const box = figure.getBoundingClientRect();
        this.spring.set(clamp(((point.x - box.left) / box.width) * 100, 0, 100));
      };
      bindDrag(figure, {
        axis: 'x',
        start: () => {
          this.touched = true;
          figure.dataset.scanning = '';
        },
        move: follow,
        end: ({ x, dx, released }) => {
          delete figure.dataset.scanning;
          if (!released || Math.abs(dx) > 3) return;
          const box = figure.getBoundingClientRect();
          this.spring.to(clamp(((x - box.left) / box.width) * 100, 0, 100), 0);
        },
      });
      new ResizeObserver(() => this.fit()).observe(figure);

      // One pass when the sheet first comes into view shows what the bar is for.
      const seen = new IntersectionObserver(([entry]) => {
        if (!entry.isIntersecting) return;
        seen.disconnect();
        if (!this.touched) this.spring.to(56, 0);
      }, { threshold: 0.55 });
      seen.observe(figure);
    }

    show(x) {
      const value = clamp(x, 0, 100);
      this.figure.style.setProperty('--n', (value / 100).toFixed(4));
      this.range.value = value;
      this.range.setAttribute('aria-valuetext', `${Math.round(value)} persen menjadi aplikasi`);
    }

    fit() {
      const [width] = Papers.SIZE[this.name];
      const k = this.figure.clientWidth / width;
      this.figure.style.setProperty('--k', k.toFixed(4));
      const scale = clamp(k * Math.min(devicePixelRatio, 2.5), 1, 4);
      if (Math.abs(scale - this.scale) < this.scale * 0.08) return;
      this.scale = scale;
      this.print();
    }

    print(data) {
      Object.assign(this.data, data);
      if (this.scale) Papers.print(this.name, this.canvas, this.data, this.scale);
    }

    nudge() {
      if (Motion.reduced) return;
      this.figure.animate(
        [{ transform: 'none' }, { transform: 'translateY(4px) scale(.994)' }, { transform: 'none' }],
        { duration: 170, easing: 'ease-out' },
      );
    }
  }

  // ---------------------------------------------------------------- Kadaku

  function kadaku(folder, scanner) {
    const day = Papers.weddingDay();
    const buttons = $$('.chip', folder);
    const guests = $('[data-guests]', folder);
    scanner.data = { date: day };
    for (const button of buttons) {
      button.addEventListener('click', () => {
        const same = button.getAttribute('aria-pressed') === 'true';
        const reply = same ? '' : button.dataset.value;
        for (const other of buttons) other.setAttribute('aria-pressed', String(other.dataset.value === reply));
        for (const mark of $$('[data-reply]', folder)) mark.toggleAttribute('data-on', mark.dataset.reply === reply);
        guests.textContent = reply ? 129 : 128;
        scanner.print({ reply });
      });
    }
    let timer = 0;
    const tick = () => {
      const left = Math.max(0, Math.floor((day - Date.now()) / 1000));
      const parts = { days: Math.floor(left / 86400), hours: Math.floor(left / 3600) % 24, minutes: Math.floor(left / 60) % 60, seconds: left % 60 };
      for (const [name, value] of Object.entries(parts)) $(`[data-count="${name}"]`, folder).textContent = Papers.two(value);
    };
    tick();
    whenVisible(folder, (visible) => {
      clearInterval(timer);
      if (visible) timer = setInterval(tick, 1000);
    });
  }

  // ---------------------------------------------------------------- e-Office

  function office(folder, scanner) {
    const HOLD = 850;
    const button = $('.hold', folder);
    const label = $('.hold__label', button);
    const note = $('.try__note', folder);
    const stamper = $('.stamper', folder);
    const now = new Date();
    const romans = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII'];
    $('[data-number]', folder).textContent = `27/MEONG/${romans[now.getMonth()]}/${now.getFullYear()}`;
    let progress = 0;
    let holding = false;
    let done = false;
    let last = 0;

    const paint = () => {
      const press = progress ** 2.2;
      button.style.setProperty('--done', progress);
      button.toggleAttribute('data-over', progress > 0.5);
      stamper.style.opacity = Math.min(1, progress * 4);
      stamper.style.transform = `translate(${(1 - press) * 14}%, ${(1 - press) * 10}%) scale(${1.7 - press * 0.7})`;
      stamper.style.filter = `drop-shadow(${26 * (1 - press) + 2}px ${34 * (1 - press) + 2}px ${16 * (1 - press) + 3}px rgb(var(--shade) / .4))`;
    };
    const sign = (state) => {
      done = state;
      note.textContent = '';
      label.textContent = done ? 'Ulangi' : 'Tahan untuk mengecap';
      button.removeAttribute('data-over');
      button.style.setProperty('--done', 0);
      const pill = $('[data-status]', folder);
      pill.textContent = done ? 'Selesai' : 'Menunggu cap';
      pill.toggleAttribute('data-done', done);
      $('.office__sign', folder).toggleAttribute('data-done', done);
      $('[data-signed]', folder).textContent = done ? 'Ditandatangani secara elektronik' : 'Belum ditandatangani';
      scanner.print({ stamped: done ? 1 : 0 });
    };
    const frame = (time) => {
      const step = (time - last) / HOLD;
      last = time;
      progress = clamp(progress + (holding ? step : -step * 2.4), 0, 1);
      paint();
      if (progress >= 1) {
        holding = false;
        progress = 0;
        delete button.dataset.holding;
        sign(true);
        note.textContent = 'Geser pemindainya untuk melihat versi digital.';
        scanner.nudge();
        navigator.vibrate?.(18);
        const lift = Motion.reduced ? 1 : 380;
        stamper.animate([
          { opacity: 1, transform: 'none', filter: 'drop-shadow(2px 2px 3px rgb(20 30 60 / .4))' },
          { opacity: 1, transform: 'translate(5%, 4%) scale(1.25)', offset: 0.45 },
          { opacity: 0, transform: 'translate(20%, 12%) scale(1.8)', filter: 'drop-shadow(30px 40px 18px rgb(20 30 60 / .3))' },
        ], { duration: lift, easing: 'ease-out' });
        stamper.style.opacity = 0;
        return;
      }
      if (holding || progress > 0) requestAnimationFrame(frame);
    };
    const press = () => {
      if (done || holding) return;
      holding = true;
      button.dataset.holding = '';
      note.textContent = '';
      // The ink lands on paper, so that part of the sheet has to be showing.
      scanner.touched = true;
      if (scanner.spring.target > 26) scanner.spring.to(24, 0);
      last = performance.now();
      requestAnimationFrame(frame);
    };
    const letGo = () => {
      if (!holding) return;
      holding = false;
      delete button.dataset.holding;
      if (progress < 0.95) note.textContent = 'Tahan sedikit lebih lama.';
    };
    let reset = false;
    button.addEventListener('pointerdown', (event) => {
      if (event.button) return;
      reset = done;
      button.setPointerCapture(event.pointerId);
      press();
    });
    for (const type of ['pointerup', 'pointercancel', 'lostpointercapture', 'blur']) button.addEventListener(type, letGo);
    button.addEventListener('keydown', (event) => {
      if (event.repeat || (event.key !== ' ' && event.key !== 'Enter')) return;
      event.preventDefault();
      if (done) sign(false);
      else press();
    });
    button.addEventListener('keyup', letGo);
    button.addEventListener('click', () => {
      if (reset && done) sign(false);
      reset = false;
    });
    button.addEventListener('contextmenu', (event) => event.preventDefault());
  }

  // ---------------------------------------------------------------- Sobat Dukcapil

  function dukcapil(folder, scanner) {
    const button = $('.chip', folder);
    const note = $('.try__note', folder);
    const steps = $$('.duk__track li', folder);
    const labels = ['Ajukan berkas', 'Verifikasi', 'Selesaikan', 'Ulangi'];
    const notes = ['', 'Mochi sudah paraf.', 'Kopi sudah memeriksa.', 'Kartu keluarga Mochi jadi.'];
    let done = 0;
    button.addEventListener('click', () => {
      done = (done + 1) % 4;
      steps.forEach((step, i) => step.toggleAttribute('data-done', i < done));
      $('.duk__step', folder).textContent = done < 3 ? `Langkah ${done + 1} dari 3` : 'Selesai';
      button.textContent = labels[done];
      note.textContent = notes[done];
      scanner.print({ done });
      if (done) scanner.nudge();
    });
    $('.duk__step', folder).textContent = 'Langkah 1 dari 3';

    const photo = $('.duk__photo', folder);
    const g = photo.getContext('2d');
    g.fillStyle = '#c8232c';
    g.fillRect(0, 0, photo.width, photo.height);
    g.scale(2, 2);
    Mochi.portrait(g, 41, 63, 1.8);
  }

  // ---------------------------------------------------------------- POS Garuda Jaya

  function pos(folder, scanner) {
    const COLORS = ['#7fb7e8', '#f3d9b1', '#f28ca8', '#c79a63'];
    const goods = Papers.GOODS.slice(0, 4);
    const list = $('[data-cart]', folder);
    const total = $('[data-total]', folder);
    const start = () => [[0, 2], [1, 1], [2, 3], [3, 1]];
    let cart = start();
    let shown = 0;
    const now = new Date();
    $('[data-clock]', folder).textContent = dot(now);
    const sum = () => cart.reduce((amount, [i, count]) => amount + goods[i][1] * count, 0);
    const roll = new Spring(sum(), (value) => {
      shown = Math.round(value / 100) * 100;
      total.textContent = Papers.rupiah(shown);
    }, { stiffness: 150, damping: 22 });

    const draw = () => {
      scanner.print({ date: now, items: cart.map(([i, count]) => [goods[i][0], count, goods[i][1]]) });
      list.replaceChildren(...cart.map(([i, count]) => {
        const [name, price] = goods[i];
        const row = document.createElement('li');
        const dotColor = document.createElement('i');
        dotColor.style.setProperty('--dot', COLORS[i]);
        const label = document.createElement('div');
        label.textContent = name;
        const detail = document.createElement('small');
        detail.textContent = `${count} × ${Papers.rupiah(price)}`;
        label.append(detail);
        const amount = document.createElement('span');
        amount.textContent = price ? Papers.rupiah(count * price) : 'gratis';
        row.append(dotColor, label, amount);
        return row;
      }));
    };
    const change = (next, feed) => {
      cart = next;
      draw();
      roll.to(sum(), 0);
      if (!feed || Motion.reduced) return;
      // Thermal printers feed in short jerks.
      scanner.canvas.animate(
        [{ transform: 'translateY(-3.4%)' }, { transform: 'none' }],
        { duration: 300, easing: 'steps(6)' },
      );
    };
    const group = $('.try', folder);
    goods.forEach(([name], i) => {
      const button = document.createElement('button');
      button.type = 'button';
      button.className = 'chip';
      button.textContent = `+ ${name}`;
      button.addEventListener('click', () => {
        const found = cart.find(([k]) => k === i);
        const next = found
          ? cart.map(([k, count]) => [k, k === i ? Math.min(99, count + 1) : count])
          : [...cart, [i, 1]];
        change(next, true);
      });
      group.append(button);
    });
    const clear = document.createElement('button');
    clear.type = 'button';
    clear.className = 'chip chip--quiet';
    clear.textContent = 'Struk baru';
    clear.addEventListener('click', () => change(start(), true));
    group.append(clear);
    roll.set(sum());
    draw();
  }

  // ---------------------------------------------------------------- Pos Jaga

  // The twelve moods, times and lines come from the wallpaper itself.
  const MOODS = [
    ['larut-malam', 'Larut malam', '23:30', ['Sudah larut.', 'Istirahat juga tugas.']],
    ['dini-hari', 'Dini hari', '03:00', ['Sudah larut.', 'Satu hal kecil saja.']],
    ['subuh', 'Menjelang subuh', '05:15', ['Hampir pagi.', 'Pelan-pelan saja.']],
    ['fajar', 'Fajar', '06:05', ['Fajar datang pelan.', 'Satu tugas dulu.']],
    ['pagi', 'Pagi', '08:00', ['Pelan-pelan.', 'Satu tugas dulu.']],
    ['jelang-siang', 'Menjelang siang', '10:20', ['Masih segar.', 'Kerjakan yang berat.']],
    ['siang', 'Siang', '12:30', ['Tarik napas.', 'Lanjut satu lagi.']],
    ['sore', 'Sore', '15:45', ['Sisa tenaga.', 'Selesaikan satu lagi.']],
    ['golden-hour', 'Golden hour', '17:15', ['Cahaya menghangat.', 'Rapikan sisanya.']],
    ['senja', 'Senja', '18:10', ['Senja turun.', 'Tutup yang penting.']],
    ['jam-biru', 'Jam biru', '19:00', ['Hari melambat.', 'Catat untuk besok.']],
    ['malam', 'Malam', '21:00', ['Malam tenang.', 'Saatnya melambat.']],
  ];

  function jaga(folder, scanner) {
    const dial = $('.dial', folder);
    const knob = $('.dial__knob', dial);
    const [time, mood] = $('.dial__label', folder).children;
    const layers = $$('.app--jaga img', folder);
    const source = (i) => `assets/pos-jaga/${MOODS[i][0]}.webp`;
    let index = -1;
    let front = 0;
    let turn = 0;
    let loaded = false;

    $('.dial__ticks', dial).innerHTML = MOODS.map((_, i) => `<line y1="-49" y2="-56" transform="rotate(${i * 30})"/>`).join('');
    const ticks = $$('.dial__ticks line', dial);
    const spring = new Spring(0, (angle) => knob.style.setProperty('--turn', `${angle}deg`), { stiffness: 320, damping: 22 });

    const show = async (i) => {
      const next = layers[1 - front];
      next.src = source(i);
      try { await next.decode(); } catch { return; }
      if (i !== index) return;
      layers[front].style.opacity = 0;
      next.style.opacity = 1;
      front = 1 - front;
    };
    const set = (next, direct) => {
      const wrapped = ((next % 12) + 12) % 12;
      turn += ((wrapped * 30 - turn + 540) % 360 + 360) % 360 - 180;
      if (direct) spring.set(turn);
      else spring.to(turn);
      if (wrapped === index) return;
      index = wrapped;
      const [, name, clock, title] = MOODS[index];
      time.textContent = clock;
      mood.textContent = name;
      ticks.forEach((tick, i) => tick.toggleAttribute('data-on', i === index));
      dial.setAttribute('aria-valuenow', index);
      dial.setAttribute('aria-valuetext', `${name}, ${clock}`);
      scanner.print({ clock, title });
      if (loaded) show(index);
    };
    const preload = () => MOODS.forEach((_, i) => { new Image().src = source(i); });

    layers[1].style.opacity = 0;
    layers[0].removeAttribute('data-src');
    whenVisible(folder, (visible) => {
      if (!visible || loaded) return;
      loaded = true;
      show(index);
    }, '600px');

    const point = ({ x, y }) => {
      const box = dial.getBoundingClientRect();
      const angle = (Math.atan2(y - box.top - box.height / 2, x - box.left - box.width / 2) * 180) / Math.PI + 90;
      set(Math.round(angle / 30));
    };
    dial.addEventListener('pointerenter', preload, { once: true });
    dial.addEventListener('focus', preload, { once: true });
    bindDrag(dial, { start: ({ x, y }) => { dial.focus({ preventScroll: true }); point({ x, y }); }, move: point });
    dial.addEventListener('keydown', (event) => {
      const step = { ArrowRight: 1, ArrowUp: 1, ArrowLeft: -1, ArrowDown: -1 }[event.key];
      if (event.key === 'Home') set(0);
      else if (event.key === 'End') set(11);
      else if (step) set(index + step);
      else return;
      event.preventDefault();
    });

    // Starts at the mood that matches the visitor's own clock, like the wallpaper does.
    const hour = new Date().getHours() + new Date().getMinutes() / 60;
    const limits = [4.5, 5.6, 6.6, 9.5, 11, 14.5, 16.6, 17.7, 18.6, 19.4, 22.5, 24.01];
    set((limits.findIndex((limit) => hour < limit) + 1) % 12, true);
  }

  // ---------------------------------------------------------------- tabs

  /** Stuck folders report the wrong position to the browser, so the target is added up from heights. */
  function topOf(folder, folders, tabs) {
    let top = tabs.parentElement.offsetTop;
    for (const other of folders) {
      if (other === folder) return top;
      top += other.offsetHeight;
    }
    return top;
  }

  function bindTabs() {
    const tabs = $('.tabs');
    const folders = $$('.folder');
    const links = $$('.tab');
    const cat = $('.mochi');
    const go = (id, behavior) => {
      const folder = folders.find((item) => item.id === id);
      if (!folder) return false;
      window.scrollTo({ top: topOf(folder, folders, tabs), behavior });
      return true;
    };
    for (const link of links) {
      link.addEventListener('click', (event) => {
        if (event.metaKey || event.ctrlKey || event.shiftKey) return;
        const id = link.hash.slice(1);
        if (!go(id, Motion.reduced ? 'auto' : 'smooth')) return;
        event.preventDefault();
        history.replaceState(null, '', link.hash);
      });
    }
    const mark = () => {
      const line = tabs.offsetHeight + innerHeight * 0.35;
      let current = null;
      for (const folder of folders) if (folder.getBoundingClientRect().top <= line) current = folder;
      if (folders[folders.length - 1].getBoundingClientRect().bottom < line) current = null;
      const stuck = folders[0].getBoundingClientRect().top <= tabs.offsetHeight + 1;
      tabs.toggleAttribute('data-stuck', stuck);
      cat.toggleAttribute('data-away', stuck); // or his paws would stay behind on the tab without him
      for (const link of links) {
        if (current && link.hash === `#${current.id}`) link.setAttribute('aria-current', 'true');
        else link.removeAttribute('aria-current');
      }
    };
    let queued = false;
    addEventListener('scroll', () => {
      if (queued) return;
      queued = true;
      requestAnimationFrame(() => { queued = false; mark(); });
    }, { passive: true });
    mark();
    // A folder taller than the screen sticks later, once its last line has been in view.
    const measure = () => {
      for (const folder of folders) folder.style.setProperty('--stop', `${innerHeight - folder.offsetHeight}px`);
    };
    const watch = new ResizeObserver(measure);
    for (const folder of folders) watch.observe(folder);
    addEventListener('resize', measure);
    if (location.hash) requestAnimationFrame(() => go(location.hash.slice(1), 'auto'));
  }

  const SETUP = { invitation: kadaku, letter: office, form: dukcapil, receipt: pos, notebook: jaga };

  function start() {
    pixelEdge();
    for (const figure of $$('.scan')) {
      const scanner = new Scanner(figure);
      SETUP[figure.dataset.paper](figure.closest('.folder'), scanner);
      scanner.fit();
    }
    bindTabs();
  }

  return { start };
})();
