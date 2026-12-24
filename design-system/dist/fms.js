/*! FMS Design System v2.0.0-beta.2 | MIT License | (c) 2026 FMS Projects */
/* Starts every component on the page. After adding elements, call FMS.mount() or FMS.mount(element). */
(() => {
const parts = {

/* Button */
'button': document => {
for (const button of document.querySelectorAll('.fms-button')) {
  button.addEventListener('pointerdown', event => {
    const box = button.getBoundingClientRect();
    button.style.setProperty('--x', `${event.clientX - box.left}px`);
    button.style.setProperty('--y', `${event.clientY - box.top}px`);
    button.classList.remove('is-rippling');
    void button.offsetWidth; // restart the animation
    button.classList.add('is-rippling');
  });
}
},

/* Tombol proses */
'button-async': document => {
const wait = ms => new Promise(done => setTimeout(done, ms));

for (const button of document.querySelectorAll('.fms-async')) {
  const label = button.querySelector('.fms-async-label');
  const idle = label.textContent;
  let turn = 0;

  button.addEventListener('click', async () => {
    // After a failure the next press counts right away. Only a running or finished job ignores it.
    if (['busy', 'done'].includes(button.dataset.state)) return;
    const mine = ++turn;
    // Demo job. Real one: button.addEventListener('fms:run', e => e.detail.until(fetch(...)))
    let job = wait(1400);
    button.dispatchEvent(new CustomEvent('fms:run', { bubbles: true, detail: { until: promise => (job = promise) } }));
    button.dataset.state = 'busy';
    label.textContent = idle;
    button.setAttribute('aria-busy', 'true');
    try {
      await job;
      button.dataset.state = 'done';
      label.textContent = button.dataset.done;
    } catch {
      button.dataset.state = 'failed';
      label.textContent = button.dataset.failed;
    }
    button.removeAttribute('aria-busy');
    await wait(1800);
    if (mine !== turn) return;
    delete button.dataset.state;
    label.textContent = idle;
  });
}
},

/* Tahan untuk hapus */
'hold-confirm': document => {
for (const button of document.querySelectorAll('.fms-hold')) {
  const [label, fill] = button.children;
  const idle = label.textContent;
  const setText = text => (label.textContent = fill.textContent = text);
  const start = () => button.dataset.state !== 'done' && button.classList.add('is-holding');
  const stop = () => button.classList.remove('is-holding');

  button.addEventListener('pointerdown', start);
  for (const type of ['pointerup', 'pointerleave', 'pointercancel', 'blur', 'keyup']) button.addEventListener(type, stop);
  button.addEventListener('keydown', event => {
    if ((event.key === ' ' || event.key === 'Enter') && !event.repeat) start();
  });
  button.addEventListener('contextmenu', event => event.preventDefault());

  // The fill only finishes its transition when the press lasted long enough.
  fill.addEventListener('transitionend', () => {
    if (!button.classList.contains('is-holding')) return;
    stop();
    button.dataset.state = 'done';
    setText(button.dataset.done);
    button.dispatchEvent(new CustomEvent('fms:confirm', { bubbles: true }));
    if (!button.dataset.reset) return;
    setTimeout(() => {
      delete button.dataset.state;
      setText(idle);
    }, +button.dataset.reset);
  });
}
},

/* Geser untuk bayar */
'swipe-confirm': document => {
for (const track of document.querySelectorAll('.fms-swipe')) {
  const label = track.querySelector('.fms-swipe-label');
  const thumb = track.querySelector('.fms-swipe-thumb');
  const idle = label.textContent;
  const limit = () => track.clientWidth - thumb.offsetWidth - 12;
  let origin = null;
  let x = 0;

  const move = value => {
    x = Math.min(limit(), Math.max(0, value));
    track.style.setProperty('--x', `${x}px`);
    track.style.setProperty('--p', x / limit());
  };
  const finish = () => {
    track.dataset.state = 'done';
    move(limit());
    label.textContent = track.dataset.done;
    track.dispatchEvent(new CustomEvent('fms:confirm', { bubbles: true }));
    if (!track.dataset.reset) return;
    setTimeout(() => {
      delete track.dataset.state;
      label.textContent = idle;
      move(0);
    }, +track.dataset.reset);
  };
  const release = () => {
    if (origin === null) return;
    origin = null;
    track.classList.remove('is-dragging');
    if (x > limit() * 0.82) finish();
    else move(0);
  };

  thumb.addEventListener('pointerdown', event => {
    if (track.dataset.state) return;
    origin = event.clientX - x;
    thumb.setPointerCapture(event.pointerId);
    track.classList.add('is-dragging');
  });
  thumb.addEventListener('pointermove', event => origin !== null && move(event.clientX - origin));
  thumb.addEventListener('pointerup', release);
  thumb.addEventListener('pointercancel', release);
  thumb.addEventListener('keydown', event => {
    if (event.key === 'Enter' && !track.dataset.state) finish();
  });
}
},

/* Tombol suka */
'like': document => {
const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const button of document.querySelectorAll('.fms-like')) {
  const heart = button.querySelector('.fms-like-heart');
  const count = button.querySelector('.fms-like-count');
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(button).getPropertyValue('--motion') > 0;

  const burst = () => {
    const colors = ['var(--bad)', 'var(--tone)', 'var(--ink)'];
    for (let i = 0; i < 12; i++) {
      const bit = document.createElement('i');
      const angle = (i / 12) * Math.PI * 2;
      const reach = i % 2 ? 46 : 32;
      bit.style.setProperty('--c', colors[i % 3]);
      heart.append(bit);
      const end = `translate(${Math.cos(angle) * reach}px, ${Math.sin(angle) * reach}px)`;
      bit.animate([{ transform: 'none' }, { transform: `${end} scale(1)`, offset: 0.6 }, { transform: `${end} scale(0)` }], { duration: 620, easing: 'cubic-bezier(.2, .8, .3, 1)' }).onfinish = () => bit.remove();
    }
  };

  const roll = (value, dir) => {
    const old = count.lastElementChild;
    const next = document.createElement('b');
    next.textContent = value;
    button.setAttribute('aria-label', `Suka, ${value}`);
    count.append(next);
    if (calm) return old.remove();
    const timing = { duration: lively() ? 320 : 150, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    next.animate([{ transform: `translateY(${dir * 100}%)` }, { transform: 'none' }], timing);
    old.animate([{ transform: 'none' }, { transform: `translateY(${dir * -100}%)` }], timing).onfinish = () => old.remove();
  };

  button.addEventListener('click', () => {
    const on = button.getAttribute('aria-pressed') !== 'true';
    button.setAttribute('aria-pressed', on);
    roll(+count.lastElementChild.textContent + (on ? 1 : -1), on ? 1 : -1);
    if (on && !calm && lively()) burst();
    button.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: on }));
  });
}
},

/* Menu FAB */
'fab-menu': document => {
for (const menu of document.querySelectorAll('.fms-fab')) {
  const main = menu.querySelector('.fms-fab-main');
  const toggle = open => {
    menu.classList.toggle('is-open', open);
    main.setAttribute('aria-expanded', open);
  };
  main.addEventListener('click', () => toggle(!menu.classList.contains('is-open')));
  menu.addEventListener('click', event => event.target.closest('.fms-fab-item') && toggle(false));
  menu.addEventListener('keydown', event => {
    if (event.key !== 'Escape') return;
    toggle(false);
    main.focus();
  });
}
},

/* Kontrol segmen */
'segmented': document => {
for (const group of document.querySelectorAll('.fms-segment')) {
  const items = [...group.querySelectorAll('[role="radio"]')];
  // data-name sends the value along with a normal form.
  const field = Object.assign(document.createElement('input'), { type: 'hidden', name: group.dataset.name ?? '' });
  if (field.name) group.append(field);
  const keep = item => (field.value = item.value || item.textContent.trim());

  const place = item => {
    group.style.setProperty('--left', `${item.offsetLeft}px`);
    group.style.setProperty('--right', `${group.clientWidth - item.offsetLeft - item.offsetWidth}px`);
  };
  const select = next => {
    const from = items.findIndex(item => item.getAttribute('aria-checked') === 'true');
    const forward = items.indexOf(next) >= from;
    group.style.setProperty('--trail', forward ? '.5s' : '.28s');
    group.style.setProperty('--lead', forward ? '.28s' : '.5s');
    for (const item of items) {
      item.setAttribute('aria-checked', item === next);
      item.tabIndex = item === next ? 0 : -1;
    }
    place(next);
    keep(next);
    group.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: items.indexOf(next) }));
  };

  group.addEventListener('click', event => {
    const item = event.target.closest('[role="radio"]');
    if (item) select(item);
  });
  group.addEventListener('keydown', event => {
    const step = { ArrowRight: 1, ArrowLeft: -1 }[event.key];
    if (!step) return;
    const next = items[(items.indexOf(event.target) + step + items.length) % items.length];
    next.focus();
    select(next);
  });
  const current = () => items.find(item => item.getAttribute('aria-checked') === 'true');
  keep(current());
  new ResizeObserver(() => place(current())).observe(group);
}
},

/* Salin kode */
'copy-button': document => {
for (const box of document.querySelectorAll('.fms-copy')) {
  const button = box.querySelector('button');
  const label = button.querySelector('span');
  let timer;

  button.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(box.querySelector('code').textContent);
    } catch {
      return; // clipboard blocked: keep the idle state so nobody is misled
    }
    button.classList.add('is-done');
    label.textContent = label.dataset.done;
    clearTimeout(timer);
    timer = setTimeout(() => {
      button.classList.remove('is-done');
      label.textContent = label.dataset.idle;
    }, 1800);
  });
}
},

/* Input teks */
'text-field': document => {
for (const field of document.querySelectorAll('.fms-field')) {
  const input = field.querySelector('input');
  const note = field.querySelector('p');
  const help = note?.textContent;

  const check = () => {
    const bad = !input.validity.valid && input.value !== '';
    field.classList.toggle('is-error', bad);
    input.setAttribute('aria-invalid', bad);
    if (note) note.textContent = bad ? note.dataset.error : help;
  };

  field.addEventListener('pointerdown', event => {
    const box = input.getBoundingClientRect();
    input.style.setProperty('--x', `${((event.clientX - box.left) / box.width) * 100}%`);
  });
  input.addEventListener('blur', check);
  // Clear the error as soon as the value becomes valid, not on every key.
  input.addEventListener('input', () => input.validity.valid && check());
}
},

/* Area teks */
'textarea': document => {
for (const area of document.querySelectorAll('.fms-area')) {
  const text = area.querySelector('textarea');
  const left = area.querySelector('.fms-area-count span');

  const update = () => {
    const used = text.value.length / text.maxLength;
    left.textContent = text.maxLength - text.value.length;
    area.style.setProperty('--p', used);
    area.style.setProperty('--on', used ? 1 : 0);
    area.classList.toggle('is-near', used >= 0.8 && used < 1);
    area.classList.toggle('is-full', used >= 1);
    const before = text.offsetHeight;
    text.style.height = 'auto';
    const after = text.scrollHeight;
    text.style.height = `${before}px`;
    void text.offsetHeight; // lets the height animate from its old value
    text.style.height = `${after}px`;
  };
  text.addEventListener('input', update);
}
},

/* Kata sandi */
'password': document => {
const LEVELS = ['Minimal 8 karakter.', 'Lemah. Minimal 8 karakter, campur huruf dan angka.', 'Sedang. Tambah huruf besar atau simbol.', 'Kuat.', 'Sangat kuat.'];

for (const box of document.querySelectorAll('.fms-pass')) {
  const input = box.querySelector('input');
  const eye = box.querySelector('button');
  const note = box.querySelector('p');

  // A hint for people, not a security check: always validate on the server.
  const score = value => {
    if (!value) return 0;
    if (value.length < 8) return 1;
    const kinds = [/[a-z]/, /[A-Z]/, /\d/, /[^\w\s]/].filter(rule => rule.test(value)).length;
    return Math.min(4, Math.max(1, kinds + (value.length >= 14 ? 1 : 0)));
  };

  input.addEventListener('input', () => {
    const level = score(input.value);
    box.dataset.level = level;
    note.textContent = LEVELS[level];
  });
  eye.addEventListener('click', () => {
    const show = input.type === 'password';
    input.type = show ? 'text' : 'password';
    eye.setAttribute('aria-pressed', show);
    eye.setAttribute('aria-label', show ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi');
    input.focus();
  });
}
},

/* Input OTP */
'otp': document => {
for (const otp of document.querySelectorAll('.fms-otp')) {
  const input = otp.querySelector('input');
  const cells = [...otp.querySelectorAll('i')];
  const note = otp.querySelector('p');
  const help = note.textContent;
  cells.forEach((cell, i) => cell.style.setProperty('--i', i));

  // Call these from your own check: otp.finish(true) or otp.finish(false, 'Kode sudah kedaluwarsa.')
  otp.finish = (ok, message) => {
    otp.dataset.state = ok ? 'ok' : 'error';
    note.textContent = message || (ok ? 'Kode cocok.' : 'Kode salah. Periksa lagi pesan terakhir.');
    if (!ok) setTimeout(() => {
      input.value = '';
      draw();
    }, 700);
  };

  const draw = () => {
    cells.forEach((cell, i) => {
      const digit = input.value[i] || '';
      if (cell.textContent !== digit) {
        cell.replaceChildren();
        if (digit) cell.append(Object.assign(document.createElement('b'), { textContent: digit }));
      }
      cell.classList.toggle('is-active', i === Math.min(input.value.length, cells.length - 1));
    });
  };

  input.addEventListener('input', () => {
    input.value = input.value.replace(/\D/g, '').slice(0, cells.length);
    if (input.value) {
      delete otp.dataset.state;
      note.textContent = help;
    }
    draw();
    if (input.value.length < cells.length) return;
    otp.dispatchEvent(new CustomEvent('fms:complete', { bubbles: true, detail: input.value }));
    if (otp.dataset.demo) otp.finish(input.value === otp.dataset.demo);
  });
  draw();
}
},

/* Input Rupiah */
'rupiah': document => {
const rupiah = new Intl.NumberFormat('id-ID');

for (const field of document.querySelectorAll('.fms-rupiah')) {
  const input = field.querySelector('input');
  const box = field.querySelector('.fms-rupiah-box');
  const MAX = 999999999;
  // data-name sends the plain number (50000) along with a normal form, not the dotted text.
  const hidden = Object.assign(document.createElement('input'), { type: 'hidden', name: field.dataset.name ?? '' });
  if (hidden.name) field.append(hidden);

  const read = () => +input.value.replace(/\D/g, '').slice(0, 9);
  const write = value => {
    // Keep the caret next to the same digit while the dots move around it.
    const tail = input.value.slice(input.selectionEnd ?? input.value.length).replace(/\D/g, '').length;
    input.value = value ? rupiah.format(value) : '';
    let caret = input.value.length;
    for (let seen = 0; caret > 0 && seen < tail; caret--) if (/\d/.test(input.value[caret - 1])) seen++;
    if (input.matches(':focus')) input.setSelectionRange(caret, caret);
    hidden.value = value || '';
    field.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value }));
  };
  const bump = () => {
    input.classList.remove('is-bumped');
    void input.offsetWidth;
    input.classList.add('is-bumped');
  };

  hidden.value = read() || '';
  input.addEventListener('input', () => write(read()));
  field.addEventListener('click', event => {
    const chip = event.target.closest('button');
    if (!chip) return;
    const { add, set } = chip.dataset;
    write(Math.min(MAX, add ? read() + +add : +set));
    bump();
    if (!add) return;
    const fly = Object.assign(document.createElement('span'), { className: 'fms-rupiah-fly', textContent: `+${rupiah.format(+add)}` });
    fly.setAttribute('aria-hidden', 'true');
    fly.addEventListener('animationend', () => fly.remove());
    box.append(fly);
  });
}
},

/* Checklist */
'checklist': document => {
for (const list of document.querySelectorAll('.fms-check')) {
  const boxes = [...list.querySelectorAll('input')];
  const output = list.querySelector('output');
  const update = () => {
    const done = boxes.filter(box => box.checked).length;
    list.style.setProperty('--p', done / boxes.length);
    output.textContent = done === boxes.length ? 'Selesai' : `${done} dari ${boxes.length}`;
  };
  list.addEventListener('change', update);
  update();
}
},

/* Kartu pilihan */
'radio-card': document => {
for (const group of document.querySelectorAll('.fms-plans')) {
  const marker = Object.assign(document.createElement('i'), { className: 'fms-plans-marker' });
  group.append(marker);

  const place = () => {
    const card = group.querySelector('input:checked')?.closest('label');
    if (!card) return;
    // Measured in both directions, so the cards may also sit in columns.
    for (const [name, value] of [['--x', card.offsetLeft], ['--y', card.offsetTop], ['--w', card.offsetWidth], ['--h', card.offsetHeight]]) group.style.setProperty(name, `${value}px`);
  };
  group.addEventListener('change', () => {
    group.classList.add('is-ready');
    place();
    group.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: group.querySelector('input:checked').value }));
  });
  new ResizeObserver(place).observe(group);
}
},

/* Slider */
'slider': document => {
for (const slider of document.querySelectorAll('.fms-slider')) {
  const input = slider.querySelector('input');
  const bubble = slider.querySelector('output');
  let last = +input.value;
  let rest;

  const update = () => {
    const value = +input.value;
    slider.style.setProperty('--p', (value - input.min) / (input.max - input.min));
    bubble.textContent = `${value.toLocaleString('id-ID')} ${slider.dataset.unit}`;
    input.setAttribute('aria-valuetext', bubble.textContent);
    // The bubble leans against the direction of travel, then swings back.
    const speed = Math.max(-1, Math.min(1, (last - value) / 3));
    slider.style.setProperty('--tilt', `${speed * 26}deg`);
    last = value;
    clearTimeout(rest);
    rest = setTimeout(() => slider.style.setProperty('--tilt', '0deg'), 70);
  };
  input.addEventListener('input', update);
  update();
}
},

/* Stepper jumlah */
'stepper': document => {
const still = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const box of document.querySelectorAll('.fms-count')) {
  const output = box.querySelector('output');
  const [less, more] = box.querySelectorAll('button');
  const min = +box.dataset.min;
  const max = +box.dataset.max;
  let value = +output.textContent;
  let timer;
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(box).getPropertyValue('--motion') > 0;
  // data-name sends the value along with a normal form.
  const field = Object.assign(document.createElement('input'), { type: 'hidden', name: box.dataset.name ?? '', value });
  if (field.name) box.append(field);
  const limits = () => {
    less.setAttribute('aria-disabled', value === min);
    more.setAttribute('aria-disabled', value === max);
  };
  limits();

  const step = dir => {
    const next = Math.min(max, Math.max(min, value + dir));
    if (next === value) {
      box.classList.remove('is-stuck');
      void box.offsetWidth;
      box.classList.add('is-stuck');
      return clearTimeout(timer);
    }
    value = next;
    const old = output.lastElementChild;
    const digit = Object.assign(document.createElement('b'), { textContent: value });
    output.append(digit);
    const timing = { duration: lively() ? 260 : 130, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    if (still) old.remove();
    else {
      digit.animate([{ transform: `translateY(${dir * 100}%)` }, { transform: 'none' }], timing);
      old.animate([{ transform: 'none' }, { transform: `translateY(${dir * -100}%)` }], timing).onfinish = () => old.remove();
    }
    field.value = value;
    limits();
    box.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value }));
  };

  for (const button of [less, more]) {
    const dir = +button.dataset.step;
    // Hold to repeat, a little faster every time.
    let held = false;
    const repeat = wait => {
      timer = setTimeout(() => {
        held = true;
        step(dir);
        repeat(Math.max(60, wait * 0.85));
      }, wait);
    };
    button.addEventListener('pointerdown', () => {
      held = false;
      repeat(420);
    });
    for (const type of ['pointerup', 'pointerleave', 'pointercancel']) button.addEventListener(type, () => clearTimeout(timer));
    button.addEventListener('click', () => held || step(dir));
  }
}
},

/* Rating bintang */
'rating': document => {
const WORDS = ['', 'Kecewa', 'Kurang', 'Cukup', 'Puas', 'Sangat puas'];

for (const rate of document.querySelectorAll('.fms-rate')) {
  const stars = [...rate.querySelectorAll('label')];
  const word = rate.querySelector('p');
  const picked = () => +(rate.querySelector('input:checked')?.value ?? 0);
  const draw = value => {
    stars.forEach((star, i) => {
      star.style.setProperty('--i', i);
      star.classList.toggle('is-on', i < value);
    });
    word.textContent = WORDS[value] || 'Ketuk bintangnya';
  };

  stars.forEach((star, i) => star.addEventListener('pointerenter', event => {
    if (event.pointerType !== 'mouse') return;
    rate.classList.remove('is-picked');
    draw(i + 1);
  }));
  rate.addEventListener('pointerleave', () => draw(picked()));
  rate.addEventListener('change', () => {
    rate.classList.remove('is-picked');
    void rate.offsetWidth;
    rate.classList.add('is-picked');
    draw(picked());
    rate.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: picked() }));
  });
  draw(picked());
}
},

/* Dropdown */
'select': document => {
for (const select of document.querySelectorAll('.fms-select')) {
  const button = select.querySelector('button');
  const value = select.querySelector('b');
  const options = [...select.querySelectorAll('[role="option"]')];
  const chosen = () => options.findIndex(option => option.getAttribute('aria-selected') === 'true');
  let active = chosen();
  let typed = '';
  let typing;
  // data-name sends the value along with a normal form.
  const field = Object.assign(document.createElement('input'), { type: 'hidden', name: select.dataset.name ?? '' });
  if (field.name) select.append(field);
  const keep = option => (field.value = option ? option.dataset.value ?? option.textContent.trim() : '');
  keep(options[active]);

  const highlight = index => {
    active = (index + options.length) % options.length;
    options.forEach((option, i) => option.classList.toggle('is-active', i === active));
    button.setAttribute('aria-activedescendant', options[active].id);
  };
  const toggle = open => {
    select.classList.toggle('is-open', open);
    button.setAttribute('aria-expanded', open);
    if (open) highlight(Math.max(0, chosen()));
    else button.removeAttribute('aria-activedescendant');
  };
  const pick = index => {
    options.forEach((option, i) => option.setAttribute('aria-selected', i === index));
    value.textContent = options[index].textContent;
    keep(options[index]);
    toggle(false);
    select.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value.textContent }));
  };

  options.forEach((option, i) => {
    option.style.setProperty('--i', i);
    option.addEventListener('pointermove', () => active !== i && highlight(i));
    option.addEventListener('click', () => pick(i));
  });
  button.addEventListener('click', () => toggle(!select.classList.contains('is-open')));
  button.addEventListener('keydown', event => {
    const open = select.classList.contains('is-open');
    if (event.key === 'Escape') return toggle(false);
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      return open ? highlight(active + (event.key === 'ArrowDown' ? 1 : -1)) : toggle(true);
    }
    if (open && (event.key === 'Home' || event.key === 'End')) {
      event.preventDefault();
      return highlight(event.key === 'Home' ? 0 : options.length - 1);
    }
    if (open && (event.key === 'Enter' || (event.key === ' ' && !typed))) {
      event.preventDefault();
      typed = '';
      return pick(active);
    }
    // Typing jumps to the first option that starts with those letters.
    if (event.key.length !== 1 || event.ctrlKey || event.metaKey) return;
    event.preventDefault();
    typed += event.key.toLowerCase();
    clearTimeout(typing);
    typing = setTimeout(() => (typed = ''), 600);
    const hit = options.findIndex(option => option.textContent.trim().toLowerCase().startsWith(typed));
    if (hit < 0) return;
    if (!open) toggle(true);
    highlight(hit);
  });
  addEventListener('pointerdown', event => event.composedPath().includes(select) || toggle(false));
}
},

/* Chip filter */
'chips': document => {
for (const group of document.querySelectorAll('.fms-chips')) {
  const chips = [...group.querySelectorAll('button')];
  for (const chip of chips) chip.insertAdjacentHTML('afterbegin', '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5" pathLength="1" /></svg>');

  const chosen = () => chips.filter(item => item.getAttribute('aria-pressed') === 'true');
  // data-name sends the value along with a normal form.
  const keep = () => {
    for (const field of group.querySelectorAll('input[type="hidden"]')) field.remove();
    if (group.dataset.name) group.append(...chosen().map(chip => Object.assign(document.createElement('input'), { type: 'hidden', name: group.dataset.name, value: chip.value || chip.textContent.trim() })));
  };
  keep();

  group.addEventListener('click', event => {
    const chip = event.target.closest('button');
    if (!chip) return;
    chip.setAttribute('aria-pressed', chip.getAttribute('aria-pressed') !== 'true');
    keep();
    const detail = chosen().map(item => item.textContent.trim());
    group.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail }));
  });
}
},

/* Pencarian */
'search': document => {
for (const search of document.querySelectorAll('.fms-search')) {
  const [opener, closer] = search.querySelectorAll('button');
  const input = search.querySelector('input');
  const items = [...search.querySelectorAll('li')].map(el => ({ el, text: el.textContent }));
  const none = Object.assign(document.createElement('p'), { className: 'fms-search-none', hidden: true });
  search.append(none);
  let active = -1;

  const shown = () => items.filter(item => !item.el.hidden);
  const mark = index => {
    active = index;
    shown().forEach((item, i) => item.el.setAttribute('aria-selected', i === index));
  };
  const filter = () => {
    const query = input.value.trim().toLowerCase();
    let n = 0;
    for (const { el, text } of items) {
      const at = text.toLowerCase().indexOf(query);
      el.hidden = at < 0;
      if (at < 0) continue;
      el.style.setProperty('--n', n++);
      const line = document.createElement('span');
      const hit = Object.assign(document.createElement('mark'), { textContent: text.slice(at, at + query.length) });
      line.append(text.slice(0, at), ...(query ? [hit] : []), text.slice(at + query.length));
      el.replaceChildren(line);
    }
    none.hidden = n > 0;
    none.textContent = `Tidak ada "${input.value}". Coba kata lain.`;
    mark(-1);
  };
  const toggle = open => {
    search.classList.toggle('is-open', open);
    for (const el of [opener, input]) el.setAttribute('aria-expanded', open);
    input.tabIndex = closer.tabIndex = open ? 0 : -1;
    if (open) {
      filter();
      input.focus();
    } else {
      input.value = '';
      none.hidden = true;
      opener.focus();
    }
  };
  const pick = text => {
    input.value = text;
    filter();
    search.dispatchEvent(new CustomEvent('fms:pick', { bubbles: true, detail: text }));
  };

  opener.addEventListener('click', () => toggle(true));
  input.addEventListener('focus', () => search.classList.contains('is-open') || toggle(true)); // the clean style shows the field right away
  closer.addEventListener('click', () => toggle(false));
  input.addEventListener('input', filter);
  input.addEventListener('keydown', event => {
    const list = shown();
    if (event.key === 'Escape') toggle(false);
    if (event.key === 'Enter' && list[active]) pick(list[active].text);
    const dir = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (!dir || !list.length) return;
    event.preventDefault();
    mark((active + dir + list.length) % list.length);
  });
  for (const { el, text } of items) el.addEventListener('click', () => pick(text));
}
},

/* Kalender */
'date-picker': document => {
const title = new Intl.DateTimeFormat('id-ID', { month: 'long', year: 'numeric' });
const spoken = new Intl.DateTimeFormat('id-ID', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
const slow = !matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const picker of document.querySelectorAll('.fms-date')) {
  const heading = picker.querySelector('h3');
  const view = picker.querySelector('.fms-date-view');
  const today = new Date();
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(picker).getPropertyValue('--motion') > 0;
  const iso = date => [date.getFullYear(), date.getMonth() + 1, date.getDate()].map(n => String(n).padStart(2, '0')).join('-');
  let selected = today.toDateString();
  // data-name sends the date as 2026-12-24 along with a normal form.
  const field = Object.assign(document.createElement('input'), { type: 'hidden', name: picker.dataset.name ?? '', value: iso(today) });
  if (field.name) picker.append(field);
  let month = new Date(today.getFullYear(), today.getMonth(), 1);

  const build = () => {
    const grid = Object.assign(document.createElement('div'), { className: 'fms-date-grid' });
    const days = new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate();
    for (let d = 1; d <= days; d++) {
      const date = new Date(month.getFullYear(), month.getMonth(), d);
      const day = Object.assign(document.createElement('button'), { type: 'button', textContent: d });
      day.dataset.date = date.toDateString();
      day.setAttribute('aria-label', spoken.format(date));
      day.setAttribute('aria-pressed', day.dataset.date === selected);
      if (day.dataset.date === today.toDateString()) day.classList.add('is-today');
      if (d === 1) day.style.gridColumnStart = ((date.getDay() + 6) % 7) + 1; // weeks start on Monday
      grid.append(day);
    }
    heading.textContent = title.format(month);
    return grid;
  };
  const move = dir => {
    month = new Date(month.getFullYear(), month.getMonth() + dir, 1);
    const old = view.lastElementChild;
    const next = build();
    view.append(next);
    if (!slow) return old.remove();
    const timing = { duration: lively() ? 340 : 160, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    next.animate([{ transform: `translateX(${dir * 100}%)` }, { transform: 'none' }], timing);
    old.animate([{ transform: 'none' }, { transform: `translateX(${dir * -100}%)`, opacity: 0 }], timing).onfinish = () => old.remove();
  };

  picker.addEventListener('click', event => {
    const button = event.target.closest('button');
    if (button?.dataset.move) return move(+button.dataset.move);
    if (!button?.dataset.date) return;
    selected = button.dataset.date;
    field.value = iso(new Date(selected));
    for (const day of view.querySelectorAll('button')) day.setAttribute('aria-pressed', day === button);
    picker.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: new Date(selected) }));
  });
  view.addEventListener('keydown', event => {
    const step = { ArrowRight: 1, ArrowLeft: -1, ArrowDown: 7, ArrowUp: -7 }[event.key];
    if (!step) return;
    event.preventDefault();
    const days = [...view.lastElementChild.children];
    days[days.indexOf(event.target) + step]?.focus();
  });
  view.append(build());
}
},

/* Unggah berkas */
'upload': document => {
const LIMIT = 5 * 1024 * 1024;
const size = bytes => (bytes < 1048576 ? `${Math.ceil(bytes / 1024)} KB` : `${(bytes / 1048576).toFixed(1).replace('.', ',')} MB`);

for (const box of document.querySelectorAll('.fms-upload')) {
  const input = box.querySelector('input');
  const list = box.querySelector('ul');

  const add = file => {
    const row = document.createElement('li');
    const name = Object.assign(document.createElement('b'), { textContent: file.name });
    const note = Object.assign(document.createElement('small'), { textContent: `${size(file.size)}, mengunggah` });
    const remove = Object.assign(document.createElement('button'), { type: 'button', innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18" /></svg>' });
    remove.setAttribute('aria-label', `Hapus ${file.name}`);
    remove.addEventListener('click', () => row.remove());
    row.append(name, note, remove);
    list.append(row);

    if (file.size > LIMIT) {
      row.classList.add('is-bad');
      note.textContent = `${size(file.size)}, lebih dari 5 MB. Kecilkan dulu.`;
      return;
    }
    const progress = value => {
      row.style.setProperty('--p', value);
      if (value < 1) return;
      row.classList.add('is-done');
      note.textContent = `${size(file.size)}, selesai`;
    };
    // Real upload: listen to fms:file and call event.detail.progress(0..1).
    const taken = !box.dispatchEvent(new CustomEvent('fms:file', { bubbles: true, cancelable: true, detail: { file, progress } }));
    if (taken) return;
    let p = 0;
    const demo = setInterval(() => {
      p = Math.min(1, p + 0.08 + Math.random() * 0.14);
      progress(p);
      if (p === 1) clearInterval(demo);
    }, 160);
  };

  input.addEventListener('change', () => {
    [...input.files].forEach(add);
    input.value = '';
  });
  for (const type of ['dragenter', 'dragover', 'dragleave', 'drop']) {
    box.addEventListener(type, event => {
      event.preventDefault();
      box.classList.toggle('is-over', type === 'dragenter' || type === 'dragover');
      if (type === 'drop') [...event.dataTransfer.files].forEach(add);
    });
  }
}
},

/* Date picker */
'date-input': document => {
for (const root of document.querySelectorAll('.fms-datepick')) {
  const value = root.querySelector('input[type="date"]');
  const label = root.querySelector('label');
  const note = root.querySelector('p');
  const lang = root.closest('[lang]')?.lang || 'id';
  const words = lang.startsWith('en')
    ? { hint: 'dd/mm/yyyy', open: 'Open calendar', prev: 'Previous month', next: 'Next month', month: 'Month', year: 'Year', today: 'Today', clear: 'Clear', bad: 'Date not recognized. Example: 24/12/2026.', out: (a, b) => `Choose a date from ${a} to ${b}.` }
    : { hint: 'hh/bb/tttt', open: 'Buka kalender', prev: 'Bulan sebelumnya', next: 'Bulan berikutnya', month: 'Bulan', year: 'Tahun', today: 'Hari ini', clear: 'Kosongkan', bad: 'Tanggal tidak dikenali. Contoh: 24/12/2026.', out: (a, b) => `Pilih tanggal dari ${a} sampai ${b}.` };
  const long = new Intl.DateTimeFormat(lang, { day: 'numeric', month: 'long', year: 'numeric' });
  const spoken = new Intl.DateTimeFormat(lang, { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
  const months = Array.from({ length: 12 }, (_, m) => new Date(2026, m).toLocaleDateString(lang, { month: 'long' }));
  const lively = () => +getComputedStyle(root).getPropertyValue('--motion') > 0;

  const iso = date => [date.getFullYear(), date.getMonth() + 1, date.getDate()].map(n => String(n).padStart(2, '0')).join('-');
  const read = text => (text ? new Date(...text.split('-').map((n, i) => +n - (i === 1))) : null);
  const now = new Date();
  const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  const shift = days => new Date(today.getFullYear(), today.getMonth(), today.getDate() + days);
  const min = read(value.min) ?? new Date(today.getFullYear() - 100, 0, 1);
  const max = read(value.max) ?? new Date(today.getFullYear() + 20, 11, 31);
  const inside = date => date >= min && date <= max;
  const holidays = new Map((value.dataset.holidays ?? '').split(',').filter(Boolean).map(row => [row.trim().slice(0, 10), row.trim().slice(11)]));
  const help = note?.textContent;
  let picked = read(value.value);
  let view = picked ?? (inside(today) ? today : min);

  /* The native input stays as the value that is sent; this text field is what people use. */
  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const icon = path => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${path}"/></svg>`;
  const text = make('input', { type: 'text', id: value.id, autocomplete: 'off', placeholder: words.hint, required: value.required, disabled: value.disabled });
  const opener = make('button', { type: 'button', ariaLabel: words.open, innerHTML: icon('M4.5 6.5h15v13h-15zM4.5 10.5h15M8.5 4v4M15.5 4v4') });
  const box = make('div', { className: 'fms-datepick-box' }, text, opener);
  value.type = 'hidden';
  value.removeAttribute('id');
  value.after(box);
  opener.setAttribute('aria-expanded', false);
  if (note) {
    note.id ||= `${text.id}-note`;
    text.setAttribute('aria-describedby', note.id);
  }

  const prev = make('button', { type: 'button', ariaLabel: words.prev, innerHTML: icon('m14.5 6-6 6 6 6') });
  const next = make('button', { type: 'button', ariaLabel: words.next, innerHTML: icon('m9.5 6 6 6-6 6') });
  const monthBox = make('select', { ariaLabel: words.month }, ...months.map((name, m) => new Option(name, m)));
  const yearBox = make('select', { ariaLabel: words.year }, ...Array.from({ length: max.getFullYear() - min.getFullYear() + 1 }, (_, i) => new Option(min.getFullYear() + i)));
  const week = make('div', { className: 'fms-datepick-week', ariaHidden: true }, ...Array.from({ length: 7 }, (_, i) => make('span', { textContent: new Date(2026, 5, 1 + i).toLocaleDateString(lang, { weekday: 'short' }) })));
  const days = make('div', { className: 'fms-datepick-view' });
  const about = make('span');
  const clear = make('button', { type: 'button', textContent: words.clear, hidden: value.required });
  const jump = make('button', { type: 'button', textContent: words.today, hidden: !inside(today) });
  const panel = make('div', { className: 'fms-datepick-pop', role: 'dialog', ariaLabel: words.open, tabIndex: -1 }, make('div', { className: 'fms-datepick-head' }, prev, monthBox, yearBox, next), week, days, make('div', { className: 'fms-datepick-foot' }, about, clear, jump));
  box.append(panel);

  const grid = () => {
    const [y, m] = [view.getFullYear(), view.getMonth()];
    const list = make('div', { className: 'fms-datepick-days' });
    for (let d = 1; d <= new Date(y, m + 1, 0).getDate(); d++) {
      const date = new Date(y, m, d);
      const key = iso(date);
      const day = make('button', { type: 'button', textContent: d, disabled: !inside(date), tabIndex: -1 });
      day.dataset.date = key;
      day.setAttribute('aria-label', [spoken.format(date), holidays.get(key)].filter(Boolean).join(', '));
      day.setAttribute('aria-pressed', key === value.value);
      day.classList.toggle('is-today', key === iso(today));
      day.classList.toggle('is-holiday', holidays.has(key) || date.getDay() === 0);
      if (d === 1) day.style.gridColumnStart = ((date.getDay() + 6) % 7) + 1; // weeks start on Monday
      list.append(day);
    }
    (list.querySelector('[aria-pressed="true"]') ?? list.querySelector('.is-today:enabled') ?? list.querySelector(':enabled'))?.setAttribute('tabindex', 0);
    return list;
  };
  const draw = dir => {
    monthBox.value = view.getMonth();
    yearBox.value = view.getFullYear();
    prev.disabled = new Date(view.getFullYear(), view.getMonth(), 0) < min;
    next.disabled = new Date(view.getFullYear(), view.getMonth() + 1, 1) > max;
    about.textContent = [...holidays].filter(([key]) => key.startsWith(iso(view).slice(0, 7))).map(([key, name]) => `${+key.slice(8)} ${name}`).join(', ');
    const old = days.lastElementChild;
    const fresh = grid();
    days.append(fresh);
    if (!old || !dir || matchMedia('(prefers-reduced-motion: reduce)').matches) return days.replaceChildren(fresh);
    const timing = { duration: lively() ? 340 : 160, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    fresh.animate([{ transform: `translateX(${dir * 100}%)` }, { transform: 'none' }], timing);
    old.animate([{ transform: 'none' }, { transform: `translateX(${dir * -100}%)`, opacity: 0 }], timing).onfinish = () => old.remove();
  };
  const go = (y, m, dir = Math.sign((y - view.getFullYear()) * 12 + m - view.getMonth())) => {
    view = new Date(y, m, 1);
    if (view < min) view = min;
    if (view > max) view = max;
    draw(dir);
  };

  const say = message => {
    box.classList.toggle('is-error', !!message);
    text.setCustomValidity(message);
    text.setAttribute('aria-invalid', !!message);
    if (!note) return;
    note.classList.toggle('is-error', !!message);
    note.textContent = message || help;
  };
  const set = (date, quiet) => {
    picked = date;
    value.value = date ? iso(date) : '';
    text.value = date ? long.format(date) : '';
    if (date) view = date;
    say('');
    if (quiet) return;
    value.dispatchEvent(new Event('change', { bubbles: true }));
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value.value }));
  };
  const toggle = open => {
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    if (!open) return;
    draw();
    const at = box.getBoundingClientRect();
    root.classList.toggle('is-up', innerHeight - at.bottom < panel.offsetHeight + 12 && at.top > panel.offsetHeight);
  };
  const focusDay = () => days.lastElementChild.querySelector('[tabindex="0"]')?.focus({ preventScroll: true });

  /* Reads 24/12/2026, 24-12-26, 241226, 24 des, 2026-12-24, besok. */
  const parse = input => {
    const t = input.trim().toLowerCase();
    const near = { 'hari ini': 0, besok: 1, lusa: 2, kemarin: -1, today: 0, tomorrow: 1, yesterday: -1 }[t];
    if (near !== undefined) return shift(near);
    const word = t.match(/^(\d{1,2})\s*([a-z]{3,})\.?\s*(\d{2,4})?$/);
    const named = word ? months.findIndex(name => name.toLowerCase().startsWith(word[2].slice(0, 3))) + 1 : 0;
    const [, a, b, c] = (named && [0, word[1], named, word[3]]) || t.match(/^(\d{1,2})[/.\- ](\d{1,2})(?:[/.\- ](\d{2,4}))?$/) || t.match(/^(\d\d)(\d\d)(\d{4}|\d\d)?$/) || [];
    const [y, m, d] = t.match(/^\d{4}-\d{1,2}-\d{1,2}$/) ? t.split('-').map(Number) : [c ? +c + (c.length < 3 ? 2000 : 0) : today.getFullYear(), +b, +a];
    const date = new Date(y, m - 1, d);
    return date.getMonth() === m - 1 && date.getDate() === d ? date : null;
  };
  const accept = () => {
    if (!text.value.trim()) return picked && set(null);
    if (picked && text.value === long.format(picked)) return say('');
    const date = parse(text.value);
    if (!date) return say(words.bad);
    if (!inside(date)) return say(words.out(long.format(min), long.format(max)));
    set(date);
  };

  text.addEventListener('change', accept);
  text.addEventListener('keydown', event => {
    // The first Enter reads a new date; only the next one sends the form.
    if (event.key === 'Enter' && text.value !== (picked ? long.format(picked) : '')) {
      event.preventDefault();
      accept();
    }
    if (event.key !== 'ArrowDown') return;
    event.preventDefault();
    accept();
    toggle(true);
    focusDay();
  });
  opener.addEventListener('click', () => {
    const open = !root.classList.contains('is-open');
    toggle(open);
    if (open) focusDay();
  });
  prev.addEventListener('click', () => go(view.getFullYear(), view.getMonth() - 1, -1));
  next.addEventListener('click', () => go(view.getFullYear(), view.getMonth() + 1, 1));
  for (const pick of [monthBox, yearBox]) pick.addEventListener('change', () => go(+yearBox.value, +monthBox.value));
  const done = date => {
    set(date);
    toggle(false);
    text.focus({ preventScroll: true });
  };
  clear.addEventListener('click', () => done(null));
  jump.addEventListener('click', () => done(today));
  days.addEventListener('click', event => {
    const day = event.target.closest('button');
    if (day) done(read(day.dataset.date));
  });
  days.addEventListener('keydown', event => {
    const day = event.target.closest('button');
    const at = read(day.dataset.date);
    const move = { ArrowRight: [0, 1], ArrowLeft: [0, -1], ArrowDown: [0, 7], ArrowUp: [0, -7], PageDown: [event.shiftKey ? 12 : 1, 0], PageUp: [event.shiftKey ? -12 : -1, 0], Home: [0, -((at.getDay() + 6) % 7)], End: [0, 6 - ((at.getDay() + 6) % 7)] }[event.key];
    if (!move) return;
    event.preventDefault();
    let to = new Date(at.getFullYear(), at.getMonth() + move[0], at.getDate() + move[1]);
    if (to < min) to = min;
    if (to > max) to = max;
    if (to.getMonth() !== view.getMonth() || to.getFullYear() !== view.getFullYear()) go(to.getFullYear(), to.getMonth());
    const target = days.lastElementChild.querySelector(`[data-date="${iso(to)}"]`);
    for (const other of days.lastElementChild.children) other.tabIndex = other === target ? 0 : -1;
    target.focus({ preventScroll: true });
  });
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    event.stopPropagation();
    toggle(false);
    text.focus({ preventScroll: true });
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  label?.setAttribute('for', text.id);
  set(picked, true);
}
},

/* Rentang tanggal */
'date-range': document => {
for (const root of document.querySelectorAll('.fms-period')) {
  const [fromInput, toInput] = root.querySelectorAll('input[type="date"]');
  const title = root.querySelector('span');
  const lang = root.closest('[lang]')?.lang || 'id';
  const words = lang.startsWith('en')
    ? { empty: 'Pick a period', prev: 'Previous month', next: 'Next month', days: n => `${n} day${n > 1 ? 's' : ''}`, first: 'Pick the first day.', last: 'Now pick the last day.', quick: ['Today', 'Last 7 days', 'Last 30 days', 'This month', 'Last month', 'This year'] }
    : { empty: 'Pilih periode', prev: 'Bulan sebelumnya', next: 'Bulan berikutnya', days: n => `${n} hari`, first: 'Pilih hari pertama.', last: 'Sekarang pilih hari terakhir.', quick: ['Hari ini', '7 hari terakhir', '30 hari terakhir', 'Bulan ini', 'Bulan lalu', 'Tahun ini'] };
  const short = new Intl.DateTimeFormat(lang, { day: 'numeric', month: 'short', year: 'numeric' });
  const spoken = new Intl.DateTimeFormat(lang, { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
  const heading = new Intl.DateTimeFormat(lang, { month: 'long', year: 'numeric' });

  const iso = date => [date.getFullYear(), date.getMonth() + 1, date.getDate()].map(n => String(n).padStart(2, '0')).join('-');
  const read = text => (text ? new Date(...text.split('-').map((n, i) => +n - (i === 1))) : null);
  const add = (date, months, days) => new Date(date.getFullYear(), date.getMonth() + months, date.getDate() + days);
  const now = new Date();
  const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  const [y, m] = [today.getFullYear(), today.getMonth()];
  const quick = [[today, today], [add(today, 0, -6), today], [add(today, 0, -29), today], [new Date(y, m, 1), new Date(y, m + 1, 0)], [new Date(y, m - 1, 1), new Date(y, m, 0)], [new Date(y, 0, 1), new Date(y, 11, 31)]];
  const min = read(fromInput.min);
  const max = read(toInput.max || fromInput.max);
  let from = read(fromInput.value);
  let to = read(toInput.value);
  let start = null; // the first click, while the second one is awaited
  let view = new Date((to ?? today).getFullYear(), (to ?? today).getMonth(), 1);

  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const icon = path => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${path}"/></svg>`;
  const value = make('b');
  const count = make('small');
  const opener = make('button', { type: 'button', className: 'fms-period-open' });
  opener.innerHTML = icon('M4.5 6.5h15v13h-15zM4.5 10.5h15M8.5 4v4M15.5 4v4');
  opener.append(value, count);
  opener.setAttribute('aria-haspopup', 'dialog');
  opener.setAttribute('aria-expanded', false);
  if (title) {
    title.id ||= 'fms-period-label';
    opener.id = `${title.id}-open`;
    opener.setAttribute('aria-labelledby', `${title.id} ${opener.id}`);
  }
  const prev = make('button', { type: 'button', ariaLabel: words.prev, innerHTML: icon('m14.5 6-6 6 6 6') });
  const next = make('button', { type: 'button', ariaLabel: words.next, innerHTML: icon('m9.5 6 6 6-6 6') });
  const name = make('strong');
  const months = make('div', { className: 'fms-period-months' });
  const chips = make('div', { className: 'fms-period-quick' }, ...words.quick.map(text => make('button', { type: 'button', textContent: text })));
  const tip = make('p', { ariaLive: 'polite' });
  const panel = make('div', { className: 'fms-period-pop', role: 'dialog', ariaLabel: title?.textContent ?? words.empty, tabIndex: -1 }, chips, make('div', { className: 'fms-period-head' }, prev, name, next), months, tip);
  const box = make('div', { className: 'fms-period-box' }, opener, panel);
  for (const input of [fromInput, toInput]) input.type = 'hidden';
  toInput.after(box);

  const paint = hover => {
    const [a, b] = start ? [start, hover ?? start].sort((p, q) => p - q) : [from, to];
    for (const day of months.querySelectorAll('button')) {
      const date = read(day.dataset.date);
      day.classList.toggle('is-from', +date === +a);
      day.classList.toggle('is-to', +date === +b);
      day.classList.toggle('is-in', date > a && date < b);
      day.setAttribute('aria-pressed', date >= a && date <= b);
    }
  };
  const draw = () => {
    name.textContent = heading.format(view);
    const list = make('div', { className: 'fms-period-days' });
    for (let d = 1; d <= new Date(view.getFullYear(), view.getMonth() + 1, 0).getDate(); d++) {
      const date = new Date(view.getFullYear(), view.getMonth(), d);
      const day = make('button', { type: 'button', textContent: d, ariaLabel: spoken.format(date), disabled: (min && date < min) || (max && date > max), tabIndex: -1 });
      day.dataset.date = iso(date);
      if (d === 1) day.style.gridColumnStart = ((date.getDay() + 6) % 7) + 1;
      list.append(day);
    }
    const week = make('div', { className: 'fms-period-week', ariaHidden: true }, ...Array.from({ length: 7 }, (_, i) => make('span', { textContent: new Date(2026, 5, 1 + i).toLocaleDateString(lang, { weekday: 'short' }) })));
    months.replaceChildren(make('div', { className: 'fms-period-month' }, week, list));
    const edge = [to, from, today].find(date => date && iso(date).slice(0, 7) === iso(view).slice(0, 7));
    (list.querySelector(`[data-date="${edge && iso(edge)}"]:enabled`) ?? list.querySelector(':enabled'))?.setAttribute('tabindex', 0);
    tip.textContent = start ? words.last : words.first;
    paint();
  };
  const show = () => {
    value.textContent = from && to ? (+from === +to ? short.format(from) : short.formatRange(from, to)) : words.empty;
    count.hidden = !(from && to);
    if (from && to) count.textContent = words.days(Math.round((to - from) / 864e5) + 1);
    [...chips.children].forEach((chip, i) => chip.setAttribute('aria-pressed', !!from && !!to && +quick[i][0] === +from && +quick[i][1] === +to));
  };
  const toggle = open => {
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    start = null;
    if (!open) return;
    draw();
    const at = box.getBoundingClientRect();
    root.classList.toggle('is-up', innerHeight - at.bottom < panel.offsetHeight + 12 && at.top > panel.offsetHeight);
  };
  const set = (a, b) => {
    [from, to] = [a, b];
    fromInput.value = iso(a);
    toInput.value = iso(b);
    show();
    toggle(false);
    opener.focus({ preventScroll: true });
    toInput.dispatchEvent(new Event('change', { bubbles: true }));
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: { from: fromInput.value, to: toInput.value } }));
  };
  const go = step => {
    view = add(view, step, 0);
    draw();
  };

  opener.addEventListener('click', () => {
    const open = !root.classList.contains('is-open');
    toggle(open);
    if (open) months.querySelector('[tabindex="0"]')?.focus({ preventScroll: true });
  });
  prev.addEventListener('click', () => go(-1));
  next.addEventListener('click', () => go(1));
  chips.addEventListener('click', event => {
    const i = [...chips.children].indexOf(event.target.closest('button'));
    if (i < 0) return;
    view = new Date(quick[i][1].getFullYear(), quick[i][1].getMonth(), 1);
    set(...quick[i]);
  });
  months.addEventListener('click', event => {
    const date = read(event.target.closest('button')?.dataset.date);
    if (!date) return;
    if (start) return set(...[start, date].sort((p, q) => p - q));
    start = date;
    tip.textContent = words.last;
    paint();
  });
  for (const type of ['pointerover', 'focusin'])
    months.addEventListener(type, event => {
      const date = read(event.target.closest('button')?.dataset.date);
      if (start && date) paint(date);
    });
  months.addEventListener('keydown', event => {
    const at = read(event.target.closest('button')?.dataset.date);
    const move = { ArrowRight: [0, 1], ArrowLeft: [0, -1], ArrowDown: [0, 7], ArrowUp: [0, -7], PageDown: [event.shiftKey ? 12 : 1, 0], PageUp: [event.shiftKey ? -12 : -1, 0] }[event.key];
    if (!at || !move) return;
    event.preventDefault();
    let date = add(at, ...move);
    if (min && date < min) date = min;
    if (max && date > max) date = max;
    if (iso(date).slice(0, 7) !== iso(view).slice(0, 7)) {
      view = new Date(date.getFullYear(), date.getMonth(), 1);
      draw();
    }
    const target = months.querySelector(`[data-date="${iso(date)}"]`);
    for (const day of months.querySelectorAll('button')) day.tabIndex = day === target ? 0 : -1;
    target.focus({ preventScroll: true });
  });
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    event.stopPropagation();
    toggle(false);
    opener.focus({ preventScroll: true });
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  show();
}
},

/* Input jam */
'time-input': document => {
for (const root of document.querySelectorAll('.fms-time')) {
  const value = root.querySelector('input[type="time"]');
  const label = root.querySelector('label');
  const note = root.querySelector('p');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { open: 'Open time list', hour: 'Hour', minute: 'Minute', bad: 'Time not recognized. Example: 14:30.', out: (a, b) => `Choose a time from ${a} to ${b}.` } : { open: 'Buka daftar jam', hour: 'Jam', minute: 'Menit', bad: 'Jam tidak dikenali. Contoh: 14.30.', out: (a, b) => `Pilih jam dari ${a} sampai ${b}.` };
  const help = note?.textContent;
  const read = text => (text ? +text.slice(0, 2) * 60 + +text.slice(3, 5) : null); // minutes since midnight
  const two = n => String(n).padStart(2, '0');
  const show = at => `${two(Math.floor(at / 60))}${english ? ':' : '.'}${two(at % 60)}`;
  const min = read(value.min) ?? 0;
  const max = read(value.max) ?? 1439;
  const step = Math.max(1, Math.round((+value.step || 300) / 60));
  let picked = read(value.value);

  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  /* The native input stays as the value that is sent; this text field is what people use. */
  const text = make('input', { type: 'text', id: value.id, inputMode: 'numeric', autocomplete: 'off', placeholder: english ? '14:30' : '14.30', required: value.required, disabled: value.disabled });
  const opener = make('button', { type: 'button', ariaLabel: words.open, innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="8.5"/><path class="fms-time-hand" d="M12 12V7.6"/><path class="fms-time-hand" d="M12 12V6"/></svg>' });
  opener.setAttribute('aria-expanded', false);
  const hands = opener.querySelectorAll('.fms-time-hand');
  const list = (name, items) => make('div', { role: 'listbox', ariaLabel: name, tabIndex: 0 }, ...items.map(n => Object.assign(make('div', { role: 'option', textContent: two(n) }), { value: n })));
  const hours = list(words.hour, Array.from({ length: 24 }, (_, h) => h).filter(h => h * 60 + 59 >= min && h * 60 <= max));
  const minutes = list(words.minute, Array.from({ length: Math.ceil(60 / step) }, (_, i) => i * step));
  const panel = make('div', { className: 'fms-time-pop' }, hours, minutes);
  const box = make('div', { className: 'fms-time-box' }, text, opener, panel);
  value.type = 'hidden';
  value.removeAttribute('id');
  value.after(box);
  label?.setAttribute('for', text.id);

  const say = message => {
    box.classList.toggle('is-error', !!message);
    text.setCustomValidity(message);
    text.setAttribute('aria-invalid', !!message);
    if (!note) return;
    note.classList.toggle('is-error', !!message);
    note.textContent = message || help;
  };
  const paint = () => {
    const at = picked ?? min;
    const [h, m] = [Math.floor(at / 60), at % 60];
    hands[0].style.rotate = `${h * 30 + m / 2}deg`;
    hands[1].style.rotate = `${m * 6}deg`;
    for (const item of hours.children) item.setAttribute('aria-selected', picked !== null && item.value === h);
    for (const item of minutes.children) {
      item.setAttribute('aria-selected', picked !== null && item.value === m);
      item.setAttribute('aria-disabled', h * 60 + item.value < min || h * 60 + item.value > max);
    }
  };
  const set = (at, quiet) => {
    picked = at;
    value.value = at === null ? '' : `${two(Math.floor(at / 60))}:${two(at % 60)}`;
    text.value = at === null ? '' : show(at);
    say('');
    paint();
    if (quiet) return;
    value.dispatchEvent(new Event('change', { bubbles: true }));
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value.value }));
  };
  const centre = smooth => {
    for (const box of [hours, minutes]) {
      const item = box.querySelector('[aria-selected="true"]');
      if (item) box.scrollTo({ top: item.offsetTop - (box.clientHeight - item.offsetHeight) / 2, behavior: smooth ? 'smooth' : 'instant' });
    }
  };
  const toggle = open => {
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    if (!open) return;
    const at = box.getBoundingClientRect();
    root.classList.toggle('is-up', innerHeight - at.bottom < panel.offsetHeight + 12 && at.top > panel.offsetHeight);
    centre();
  };
  /* Reads 14.30, 14:30, 1430, 9, 2 pm. */
  const accept = () => {
    const t = text.value.trim().toLowerCase();
    if (!t) return picked !== null && set(null);
    const [, a, b = 0, half] = t.match(/^(\d{1,2})(?:[.:]?(\d{2}))?\s*(am|pm)?$/) ?? [];
    const at = a === undefined ? NaN : ((+a % (half ? 12 : 24)) + (half === 'pm' ? 12 : 0)) * 60 + +b;
    if (!(at < 1440) || b > 59 || a > 24) return say(words.bad);
    if (at < min || at > max) return say(words.out(show(min), show(max)));
    if (at !== picked) set(at);
    else text.value = show(at);
  };
  const choose = (h, m) => {
    let at = h * 60 + m;
    if (at > max) at = max - ((max - h * 60) % step);
    if (at < min) at = min;
    set(at);
    centre(true);
  };

  text.addEventListener('change', accept);
  text.addEventListener('keydown', event => {
    // The first Enter reads a new time; only the next one sends the form.
    if (event.key === 'Enter' && text.value !== (picked === null ? '' : show(picked))) {
      event.preventDefault();
      accept();
    }
    const dir = { ArrowUp: 1, ArrowDown: -1 }[event.key];
    if (!dir) return;
    event.preventDefault();
    accept();
    const from = picked ?? min - dir * step;
    set(Math.min(max, Math.max(min, from + dir * step)));
  });
  opener.addEventListener('click', () => {
    const open = !root.classList.contains('is-open');
    toggle(open);
    if (open) hours.focus({ preventScroll: true });
  });
  hours.addEventListener('click', event => event.target.role === 'option' && choose(event.target.value, (picked ?? 0) % 60));
  minutes.addEventListener('click', event => {
    if (event.target.role !== 'option') return;
    choose(Math.floor((picked ?? min) / 60), event.target.value);
    toggle(false);
    text.focus({ preventScroll: true });
  });
  for (const part of [hours, minutes])
    part.addEventListener('keydown', event => {
      const dir = { ArrowDown: 1, ArrowUp: -1 }[event.key];
      if (event.key === 'Enter') {
        toggle(false);
        return text.focus({ preventScroll: true });
      }
      if (!dir) return;
      event.preventDefault();
      const size = part === hours ? 60 : step;
      const at = (picked ?? min) + dir * size;
      if (at >= min && at <= max) set(at);
      centre(true);
    });
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    event.stopPropagation();
    toggle(false);
    text.focus({ preventScroll: true });
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  set(picked, true);
}
},

/* Bulan dan tahun */
'month-input': document => {
for (const root of document.querySelectorAll('.fms-month')) {
  const input = root.querySelector('input');
  const label = root.querySelector('label');
  const lang = root.closest('[lang]')?.lang || 'id';
  const words = lang.startsWith('en') ? { empty: 'Pick a month', prev: 'Previous year', next: 'Next year' } : { empty: 'Pilih bulan', prev: 'Tahun sebelumnya', next: 'Tahun berikutnya' };
  const [min, max] = [input.min || '1900-01', input.max || '2100-12'];
  const now = new Date();
  const name = (m, style) => new Date(2026, m).toLocaleDateString(lang, { month: style });
  const lively = () => +getComputedStyle(root).getPropertyValue('--motion') > 0;
  const code = (y, m) => `${y}-${String(m + 1).padStart(2, '0')}`;
  let year = +(input.value || code(now.getFullYear(), 0)).slice(0, 4);

  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const icon = path => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${path}"/></svg>`;
  const value = make('b');
  const opener = make('button', { type: 'button', id: input.id, className: 'fms-month-open' }, value);
  opener.insertAdjacentHTML('beforeend', icon('M4.5 6.5h15v13h-15zM4.5 10.5h15M8.5 4v4M15.5 4v4M9 14h6'));
  opener.setAttribute('aria-haspopup', 'dialog');
  opener.setAttribute('aria-expanded', false);
  const prev = make('button', { type: 'button', ariaLabel: words.prev, innerHTML: icon('m14.5 6-6 6 6 6') });
  const next = make('button', { type: 'button', ariaLabel: words.next, innerHTML: icon('m9.5 6 6 6-6 6') });
  const digits = make('output', { ariaLive: 'polite' }, make('b', { textContent: year }));
  const grid = make('div', { className: 'fms-month-grid' }, ...Array.from({ length: 12 }, (_, m) => make('button', { type: 'button', textContent: name(m, 'short'), ariaLabel: name(m, 'long') })));
  const panel = make('div', { className: 'fms-month-pop', role: 'dialog', ariaLabel: label?.textContent ?? words.empty, tabIndex: -1 }, make('div', { className: 'fms-month-year' }, prev, digits, next), grid);
  const box = make('div', { className: 'fms-month-box' }, opener, panel);
  input.type = 'hidden';
  input.removeAttribute('id');
  input.after(box);
  if (label) {
    label.id ||= `${opener.id}-label`;
    value.id = `${opener.id}-value`;
    opener.setAttribute('aria-labelledby', `${label.id} ${value.id}`);
  }

  const draw = dir => {
    prev.disabled = code(year - 1, 11) < min;
    next.disabled = code(year + 1, 0) > max;
    [...grid.children].forEach((button, m) => {
      const key = code(year, m);
      button.disabled = key < min || key > max;
      button.setAttribute('aria-pressed', key === input.value);
      button.classList.toggle('is-now', key === code(now.getFullYear(), now.getMonth()));
      button.tabIndex = key === input.value ? 0 : -1;
    });
    if (!grid.querySelector('[tabindex="0"]:enabled')) grid.querySelector(':enabled').tabIndex = 0;
    const old = digits.lastElementChild;
    if (+old.textContent === year) return;
    const fresh = make('b', { textContent: year });
    digits.append(fresh);
    if (!dir || matchMedia('(prefers-reduced-motion: reduce)').matches) return digits.replaceChildren(fresh);
    const timing = { duration: lively() ? 280 : 140, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    fresh.animate([{ transform: `translateY(${dir * 100}%)` }, { transform: 'none' }], timing);
    old.animate([{ transform: 'none' }, { transform: `translateY(${dir * -100}%)` }], timing).onfinish = () => old.remove();
  };
  const show = () => (value.textContent = input.value ? new Date(+input.value.slice(0, 4), +input.value.slice(5) - 1).toLocaleDateString(lang, { month: 'long', year: 'numeric' }) : words.empty);
  const toggle = open => {
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    if (!open) return;
    if (input.value) year = +input.value.slice(0, 4);
    draw();
    const at = box.getBoundingClientRect();
    root.classList.toggle('is-up', innerHeight - at.bottom < panel.offsetHeight + 12 && at.top > panel.offsetHeight);
  };
  const turn = dir => {
    year += dir;
    draw(dir);
  };

  opener.addEventListener('click', () => {
    const open = !root.classList.contains('is-open');
    toggle(open);
    if (open) grid.querySelector('[tabindex="0"]').focus({ preventScroll: true });
  });
  prev.addEventListener('click', () => turn(-1));
  next.addEventListener('click', () => turn(1));
  grid.addEventListener('click', event => {
    const m = [...grid.children].indexOf(event.target.closest('button'));
    if (m < 0) return;
    input.value = code(year, m);
    show();
    toggle(false);
    opener.focus({ preventScroll: true });
    input.dispatchEvent(new Event('change', { bubbles: true }));
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: input.value }));
  });
  grid.addEventListener('keydown', event => {
    const step = { ArrowRight: 1, ArrowLeft: -1, ArrowDown: 3, ArrowUp: -3, PageDown: 12, PageUp: -12 }[event.key];
    if (!step) return;
    event.preventDefault();
    const to = year * 12 + [...grid.children].indexOf(event.target) + step;
    const key = code(Math.floor(to / 12), to % 12);
    if (key < min || key > max) return;
    if (Math.floor(to / 12) !== year) turn(Math.sign(step));
    const target = grid.children[to % 12];
    for (const button of grid.children) button.tabIndex = button === target ? 0 : -1;
    target.focus({ preventScroll: true });
  });
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    event.stopPropagation();
    toggle(false);
    opener.focus({ preventScroll: true });
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  show();
}
},

/* Select2 */
'select2': document => {
for (const root of document.querySelectorAll('.fms-select2')) {
  const select = root.querySelector('select');
  const label = root.querySelector('label');
  const many = select.multiple;
  const { placeholder = '', src, create, max } = select.dataset;
  const words = (root.closest('[lang]')?.lang || 'id').startsWith('en')
    ? { none: text => `No match for "${text}".`, empty: 'No options yet.', wait: 'Searching...', fail: 'Could not load. Type again to retry.', add: text => `Add "${text}"`, remove: text => `Remove ${text}`, more: n => `${n} more. Keep typing to narrow it down.`, need: 'Choose one first.', full: n => `Up to ${n} choices.` }
    : { none: text => `Tidak ada yang cocok dengan "${text}".`, empty: 'Belum ada pilihan.', wait: 'Mencari...', fail: 'Gagal memuat. Ketik lagi untuk mencoba.', add: text => `Tambah "${text}"`, remove: text => `Hapus ${text}`, more: n => `${n} lagi. Ketik untuk mempersempit.`, need: 'Pilih salah satu dulu.', full: n => `Paling banyak ${n} pilihan.` };
  const uid = (select.id ||= `fms-select2-${Math.random().toString(36).slice(2, 8)}`);

  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const icon = path => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${path}"/></svg>`;
  /* The native select keeps the options and the value; everything below only draws it. */
  const input = make('input', { type: 'text', id: `${uid}-input`, role: 'combobox', autocomplete: 'off', spellcheck: false });
  const panel = make('div', { className: 'fms-select2-pop', id: `${uid}-list`, role: 'listbox', ariaMultiSelectable: many });
  const box = make('div', { className: 'fms-select2-box' }, input);
  box.insertAdjacentHTML('beforeend', icon('m6 9 6 6 6-6'));
  box.append(panel);
  input.setAttribute('aria-controls', panel.id);
  input.setAttribute('aria-expanded', false);
  input.setAttribute('aria-autocomplete', 'list');
  select.hidden = true;
  select.after(box);
  if (label) {
    label.htmlFor = input.id;
    label.id ||= `${uid}-label`;
    panel.setAttribute('aria-labelledby', label.id);
  }

  const need = select.required;
  select.required = false;
  const options = () => [...select.options].filter(option => option.value !== '');
  const chosen = () => options().filter(option => option.selected);
  const group = option => (option.parentElement.tagName === 'OPTGROUP' ? option.parentElement.label : '');
  const plain = text => text.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
  let rows = [];
  let active = -1;
  let typing = false; // false while the field shows the chosen text instead of a search
  let status = '';
  let timer;
  let request;

  const render = fresh => {
    const list = chosen();
    if (many) {
      for (const tag of box.querySelectorAll('.fms-select2-tag')) tag.remove();
      input.before(
        ...list.map(option => {
          const tag = make('span', { className: `fms-select2-tag${option === fresh ? ' is-new' : ''}` }, option.text, make('button', { type: 'button', ariaLabel: words.remove(option.text), innerHTML: icon('M6.5 6.5l11 11M17.5 6.5l-11 11') }));
          tag.lastElementChild.addEventListener('click', () => {
            toggleOption(option);
            input.focus();
          });
          return tag;
        })
      );
      box.classList.toggle('has-tags', list.length > 0);
    } else if (!typing) input.value = list[0]?.text ?? '';
    input.placeholder = many && list.length ? '' : list[0]?.text ?? placeholder;
    input.setCustomValidity(need && !list.length ? words.need : '');
  };
  const mark = (text, q) => {
    const at = q ? plain(text).indexOf(plain(q)) : -1;
    if (at < 0) return [text];
    return [text.slice(0, at), make('mark', { textContent: text.slice(at, at + q.length) }), text.slice(at + q.length)];
  };
  const draw = () => {
    const q = typing ? input.value.trim() : '';
    const found = options().filter(option => src || plain(`${option.text} ${group(option)}`).includes(plain(q)));
    const shown = found.slice(0, 100);
    const kids = [];
    let last = '';
    rows = shown.map((option, i) => {
      if (group(option) !== last) kids.push(make('h4', { textContent: (last = group(option)), role: 'presentation' }));
      const row = make('div', { role: 'option', id: `${uid}-${i}`, ariaSelected: option.selected }, make('span', {}, ...mark(option.text, q)));
      row.insertAdjacentHTML('beforeend', icon('m5 12.5 4.5 4.5L19 7.5'));
      kids.push(row);
      return { row, run: () => toggleOption(option), option };
    });
    if (create !== undefined && q && !options().some(option => plain(option.text) === plain(q))) {
      const row = make('div', { role: 'option', id: `${uid}-new`, className: 'fms-select2-new', textContent: words.add(q), ariaSelected: false });
      kids.push(row);
      rows.push({
        row,
        run() {
          const option = new Option(q, q);
          select.append(option);
          toggleOption(option);
        },
      });
    }
    const text = status || (!found.length && !rows.length ? (q ? words.none(q) : words.empty) : found.length > shown.length ? words.more(found.length - shown.length) : '');
    if (text) kids.push(make('p', { textContent: text }));
    panel.replaceChildren(...kids);
    const at = rows.findIndex(item => item.option?.selected);
    light(q || at < 0 ? 0 : at);
  };
  const light = i => {
    rows[active]?.row.classList.remove('is-active');
    active = rows.length ? (i + rows.length) % rows.length : -1;
    const row = rows[active]?.row;
    row?.classList.add('is-active');
    if (row) input.setAttribute('aria-activedescendant', row.id);
    else input.removeAttribute('aria-activedescendant');
    if (!row) return;
    // Scroll only the list, never the page.
    if (row.offsetTop < panel.scrollTop) panel.scrollTop = row.offsetTop - 30;
    else if (row.offsetTop + row.offsetHeight > panel.scrollTop + panel.clientHeight) panel.scrollTop = row.offsetTop + row.offsetHeight - panel.clientHeight + 6;
  };
  const toggle = open => {
    if (open === root.classList.contains('is-open')) return;
    root.classList.toggle('is-open', open);
    input.setAttribute('aria-expanded', open);
    if (open) {
      draw();
      const at = box.getBoundingClientRect();
      return root.classList.toggle('is-up', innerHeight - at.bottom < panel.offsetHeight + 12 && at.top > panel.offsetHeight);
    }
    typing = false;
    if (many) input.value = '';
    render();
  };
  function toggleOption(option) {
    if (many) {
      if (!option.selected && max && chosen().length >= +max) {
        status = words.full(max);
        draw();
        status = '';
        return;
      }
      option.selected = !option.selected;
      input.value = '';
      typing = false;
      render(option.selected ? option : null);
      if (root.classList.contains('is-open')) draw();
    } else {
      select.value = option.value;
      toggle(false);
      render();
    }
    select.dispatchEvent(new Event('change', { bubbles: true }));
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: many ? chosen().map(item => item.value) : select.value }));
  }

  /* data-src: asks the server for [{ value, text, group }] while keeping what is already chosen. */
  const load = q => {
    clearTimeout(timer);
    request?.abort();
    timer = setTimeout(async () => {
      request = new AbortController();
      status = words.wait;
      draw();
      try {
        const reply = await fetch(src + encodeURIComponent(q), { signal: request.signal });
        if (!reply.ok) throw new Error(reply.status);
        const list = await reply.json();
        const keep = chosen();
        select.replaceChildren(...(many ? [] : [new Option('', '')]), ...keep);
        const groups = {};
        for (const item of list) {
          if (keep.some(option => option.value === String(item.value))) continue;
          const parent = item.group ? (groups[item.group] ??= select.appendChild(make('optgroup', { label: item.group }))) : select;
          parent.append(new Option(item.text, item.value));
        }
        status = '';
      } catch (error) {
        if (error.name === 'AbortError') return;
        status = words.fail;
      }
      draw();
    }, 250);
  };

  input.addEventListener('focus', () => many || input.select());
  input.addEventListener('input', () => {
    typing = true;
    toggle(true);
    if (src) load(input.value.trim());
    draw();
  });
  input.addEventListener('keydown', event => {
    const open = root.classList.contains('is-open');
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      return open ? light(active + (event.key === 'ArrowDown' ? 1 : -1)) : toggle(true);
    }
    if (event.key === 'Enter' && open) {
      event.preventDefault();
      return rows[active]?.run();
    }
    if (event.key === 'Escape' && open) {
      event.stopPropagation();
      return toggle(false);
    }
    if (event.key === 'Tab') return toggle(false);
    if (event.key === 'Backspace' && !input.value) {
      if (many && chosen().length) return toggleOption(chosen().at(-1));
      if (!many && !need && select.value) select.value = '';
    }
  });
  box.addEventListener('pointerdown', event => {
    if (event.target.closest('button') || panel.contains(event.target)) return;
    // Focus by hand, so the chosen text ends up selected and typing replaces it.
    if (event.target !== input || input !== input.getRootNode().activeElement) event.preventDefault();
    input.focus();
    toggle(event.target === input ? true : !root.classList.contains('is-open'));
  });
  panel.addEventListener('pointerdown', event => event.preventDefault()); // keeps the focus in the field
  panel.addEventListener('pointermove', event => {
    const i = rows.findIndex(item => item.row.contains(event.target));
    if (i >= 0 && i !== active) light(i);
  });
  panel.addEventListener('click', event => rows.find(item => item.row.contains(event.target))?.run());
  select.addEventListener('change', event => event.isTrusted || render()); // also after select.value = '...' in your own code
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  render();
}
},

/* Autocomplete */
'autocomplete': document => {
for (const root of document.querySelectorAll('.fms-auto')) {
  const input = root.querySelector('input');
  const source = root.querySelector('datalist');
  const items = [...source.querySelectorAll('option')].map(option => ({ value: option.value, note: option.textContent.trim() === option.value ? '' : option.textContent.trim() }));
  const box = Object.assign(document.createElement('div'), { className: 'fms-auto-box' });
  const ghost = Object.assign(document.createElement('div'), { className: 'fms-auto-ghost', ariaHidden: true });
  const list = Object.assign(document.createElement('ul'), { className: 'fms-auto-pop', id: `${input.id}-list`, role: 'listbox', ariaLabel: root.querySelector('label')?.textContent });
  const plain = text => text.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
  let hits = [];
  let active = -1;

  /* The datalist keeps the data; its own popup is replaced. */
  input.removeAttribute('list');
  input.role = 'combobox';
  input.setAttribute('aria-autocomplete', 'both');
  input.setAttribute('aria-expanded', false);
  input.setAttribute('aria-controls', list.id);
  input.after(box);
  box.append(ghost, input, list);

  const mark = (text, q) => {
    const at = plain(text).indexOf(plain(q));
    if (at < 0) return [text];
    return [text.slice(0, at), Object.assign(document.createElement('mark'), { textContent: text.slice(at, at + q.length) }), text.slice(at + q.length)];
  };
  const light = i => {
    list.children[active]?.classList.remove('is-active');
    active = i;
    for (const [n, row] of [...list.children].entries()) row.setAttribute('aria-selected', n === i);
    const row = list.children[i];
    if (!row) return input.removeAttribute('aria-activedescendant');
    row.classList.add('is-active');
    input.setAttribute('aria-activedescendant', row.id);
    if (row.offsetTop < list.scrollTop) list.scrollTop = row.offsetTop - 6;
    else if (row.offsetTop + row.offsetHeight > list.scrollTop + list.clientHeight) list.scrollTop = row.offsetTop + row.offsetHeight - list.clientHeight + 6;
  };
  const toggle = open => {
    root.classList.toggle('is-open', open);
    input.setAttribute('aria-expanded', open);
    if (!open) {
      ghost.replaceChildren();
      return light(-1);
    }
    const at = box.getBoundingClientRect();
    root.classList.toggle('is-up', innerHeight - at.bottom < list.offsetHeight + 12 && at.top > list.offsetHeight);
  };
  const search = () => {
    const q = input.value.trim();
    // Names that start with the text come first.
    hits = q ? items.filter(item => plain(`${item.value} ${item.note}`).includes(plain(q))).sort((a, b) => plain(b.value).startsWith(plain(q)) - plain(a.value).startsWith(plain(q))).slice(0, 6) : [];
    list.replaceChildren(
      ...hits.map((item, n) => {
        const row = Object.assign(document.createElement('li'), { role: 'option', id: `${input.id}-${n}` });
        row.style.setProperty('--n', n);
        const name = document.createElement('b');
        name.append(...mark(item.value, q));
        row.append(name);
        if (item.note) row.append(Object.assign(document.createElement('small'), { textContent: item.note }));
        return row;
      })
    );
    toggle(hits.length > 0);
    const rest = hits[0] && plain(hits[0].value).startsWith(plain(input.value)) && input.selectionStart === input.value.length ? hits[0].value.slice(input.value.length) : '';
    ghost.replaceChildren();
    if (rest) ghost.append(Object.assign(document.createElement('i'), { textContent: input.value }), rest, Object.assign(document.createElement('kbd'), { textContent: 'Tab' }));
  };
  const pick = item => {
    input.value = item.value;
    toggle(false);
    input.dispatchEvent(new Event('change', { bubbles: true }));
    root.dispatchEvent(new CustomEvent('fms:pick', { bubbles: true, detail: item }));
  };

  input.addEventListener('input', search);
  input.addEventListener('blur', () => toggle(false));
  input.addEventListener('keydown', event => {
    const open = root.classList.contains('is-open');
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      if (!open) return search();
      return light((active + (event.key === 'ArrowDown' ? 1 : -1) + (active < 0 && event.key === 'ArrowUp' ? 1 : 0) + hits.length) % hits.length);
    }
    if (!open) return;
    if ((event.key === 'Tab' || event.key === 'ArrowRight') && active < 0 && ghost.childNodes.length) {
      event.preventDefault();
      pick(hits[0]);
    }
    if (event.key === 'Enter' && active >= 0) {
      event.preventDefault();
      pick(hits[active]);
    }
    if (event.key === 'Escape') {
      event.stopPropagation();
      toggle(false);
    }
  });
  list.addEventListener('pointerdown', event => event.preventDefault());
  list.addEventListener('click', event => {
    const i = [...list.children].indexOf(event.target.closest('li'));
    if (i >= 0) pick(hits[i]);
  });
}
},

/* Pilihan berjenjang */
'cascade': document => {
for (const root of document.querySelectorAll('.fms-cascade')) {
  const data = JSON.parse(root.querySelector('script').textContent);
  const split = text => (text ? text.split(',').map(part => part.trim()) : []);
  const names = split(root.dataset.names);
  const levels = split(root.dataset.levels);
  const title = root.querySelector('span');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { pick: level => `Choose ${level.toLowerCase()}`, find: level => `Search ${level.toLowerCase()}`, none: 'No match.' } : { pick: level => `Pilih ${level.toLowerCase()}`, find: level => `Cari ${level.toLowerCase()}`, none: 'Tidak ada yang cocok.' };
  let picked = split(root.dataset.value);
  let at = 0; // the level on screen

  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const icon = path => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${path}"/></svg>`;
  const fields = names.map(name => make('input', { type: 'hidden', name }));
  const value = make('b', { id: `${title.id}-value` });
  const opener = make('button', { type: 'button', className: 'fms-cascade-open' }, value);
  opener.insertAdjacentHTML('beforeend', icon('m6 9 6 6 6-6'));
  opener.setAttribute('aria-haspopup', 'dialog');
  opener.setAttribute('aria-expanded', false);
  opener.setAttribute('aria-labelledby', `${title.id} ${value.id}`);
  const path = make('div', { className: 'fms-cascade-path' }, ...levels.map(level => make('button', { type: 'button' }, make('small', { textContent: level }), make('span'))), make('i'));
  const find = make('input', { type: 'text', autocomplete: 'off', spellcheck: false });
  const view = make('div', { className: 'fms-cascade-view' });
  const panel = make('div', { className: 'fms-cascade-pop', role: 'dialog', ariaLabel: title.textContent, tabIndex: -1 }, path, find, view);
  const box = make('div', { className: 'fms-cascade-box' }, opener, panel);
  path.style.setProperty('--n', levels.length);
  root.append(...fields, box);

  /* What can be chosen at a level, given everything above it. */
  const choices = level => {
    const node = picked.slice(0, level).reduce((branch, key) => branch?.[key], data);
    return Array.isArray(node) ? node : Object.keys(node ?? {});
  };
  const list = () => {
    const q = find.value.trim().toLowerCase();
    const items = choices(at).filter(name => name.toLowerCase().includes(q));
    const rows = make('ul', {}, ...items.map(name => {
      const button = make('button', { type: 'button', textContent: name, ariaPressed: picked[at] === name });
      if (at < levels.length - 1) button.insertAdjacentHTML('beforeend', icon('m9.5 6 6 6-6 6'));
      return make('li', {}, button);
    }));
    if (!items.length) rows.append(make('li', {}, make('p', { textContent: words.none })));
    return rows;
  };
  const draw = dir => {
    [...path.querySelectorAll('button')].forEach((button, i) => {
      button.lastElementChild.textContent = picked[i] ?? '...';
      button.disabled = i > picked.length;
      button.setAttribute('aria-current', i === at);
    });
    path.style.setProperty('--at', at);
    find.placeholder = words.find(levels[at]);
    find.setAttribute('aria-label', find.placeholder);
    const old = view.lastElementChild;
    const fresh = list();
    view.append(fresh);
    const on = fresh.querySelector('[aria-pressed="true"]');
    if (on) fresh.scrollTop = on.offsetTop - fresh.clientHeight / 2;
    if (!old || !dir || matchMedia('(prefers-reduced-motion: reduce)').matches) return view.replaceChildren(fresh);
    const timing = { duration: +getComputedStyle(root).getPropertyValue('--motion') > 0 ? 300 : 150, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    fresh.animate([{ transform: `translateX(${dir * 100}%)` }, { transform: 'none' }], timing);
    old.animate([{ transform: 'none' }, { transform: `translateX(${dir * -100}%)` }], timing).onfinish = () => old.remove();
  };
  const show = () => {
    value.textContent = picked.length ? picked.join(', ') : words.pick(levels[0]);
    value.classList.toggle('is-empty', !picked.length);
    fields.forEach((field, i) => (field.value = picked[i] ?? ''));
  };
  const go = level => {
    const dir = Math.sign(level - at);
    at = level;
    find.value = '';
    draw(dir);
    find.focus({ preventScroll: true });
  };
  const toggle = open => {
    if (open === root.classList.contains('is-open')) return;
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    if (!open) return;
    const place = box.getBoundingClientRect();
    root.classList.toggle('is-up', innerHeight - place.bottom < panel.offsetHeight + 12 && place.top > panel.offsetHeight);
    at = Math.min(picked.length, levels.length - 1);
    find.value = '';
    draw();
  };

  opener.addEventListener('click', () => {
    toggle(!root.classList.contains('is-open'));
    if (root.classList.contains('is-open')) find.focus({ preventScroll: true });
  });
  path.addEventListener('click', event => {
    const i = [...path.querySelectorAll('button')].indexOf(event.target.closest('button'));
    if (i >= 0) go(i);
  });
  find.addEventListener('input', () => draw());
  view.addEventListener('click', event => {
    const name = event.target.closest('button')?.textContent;
    if (!name) return;
    if (picked[at] !== name) picked = [...picked.slice(0, at), name];
    show();
    if (at < levels.length - 1) return go(at + 1);
    toggle(false);
    opener.focus({ preventScroll: true });
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: [...picked] }));
  });
  panel.addEventListener('keydown', event => {
    const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    const items = [...view.lastElementChild.querySelectorAll('button')];
    if (step && items.length) {
      event.preventDefault();
      const i = items.indexOf(event.target);
      if (i + step < 0) return find.focus();
      items[Math.min(items.length - 1, i + step)].focus();
    }
    if (event.key === 'Enter' && event.target === find) {
      event.preventDefault();
      items[0]?.click();
    }
    if (event.key === 'Backspace' && event.target === find && !find.value && at) go(at - 1);
  });
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    event.stopPropagation();
    toggle(false);
    opener.focus({ preventScroll: true });
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  show();
}
},

/* Tree select */
'tree-select': document => {
for (const root of document.querySelectorAll('.fms-treepick')) {
  const tree = root.querySelector('ul');
  const title = root.querySelector('span');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { empty: 'Choose', fold: name => `Collapse ${name}`, unfold: name => `Expand ${name}` } : { empty: 'Pilih', fold: name => `Ciutkan ${name}`, unfold: name => `Bentangkan ${name}` };
  const box = Object.assign(document.createElement('div'), { className: 'fms-treepick-box' });
  const opener = Object.assign(document.createElement('button'), { type: 'button', className: 'fms-treepick-open', innerHTML: '<b></b><small></small><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>' });
  const panel = Object.assign(document.createElement('div'), { className: 'fms-treepick-pop', role: 'group', ariaLabel: title.textContent, tabIndex: -1 });
  const [value, count] = opener.children;
  opener.id = `${title.id}-open`;
  opener.setAttribute('aria-expanded', false);
  opener.setAttribute('aria-labelledby', `${title.id} ${opener.id}`);
  tree.replaceWith(box);
  panel.append(tree);
  box.append(opener, panel);

  const branches = [...tree.querySelectorAll('li')].filter(li => li.querySelector('ul'));
  const own = li => li.querySelector('input');
  const name = li => li.querySelector('label').textContent.trim();
  const leaves = part => [...part.querySelectorAll('input')].filter(input => !input.closest('li').querySelector('ul'));
  const fold = (li, open) => {
    li.classList.toggle('is-unfolded', open);
    const button = li.querySelector('button');
    button.setAttribute('aria-expanded', open);
    button.setAttribute('aria-label', open ? words.fold(name(li)) : words.unfold(name(li)));
  };
  for (const li of branches) {
    const inner = li.querySelector('ul');
    const wrap = Object.assign(document.createElement('div'), { className: 'fms-treepick-branch' });
    const button = Object.assign(document.createElement('button'), { type: 'button', innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>' });
    inner.replaceWith(wrap);
    wrap.append(inner);
    li.prepend(button);
    button.addEventListener('click', () => fold(li, !li.classList.contains('is-unfolded')));
  }

  /* A parent follows its children: all, some or none. */
  const sync = () => {
    for (const li of [...branches].reverse()) {
      const on = leaves(li).filter(input => input.checked).length;
      own(li).checked = on === leaves(li).length;
      own(li).indeterminate = on > 0 && !own(li).checked;
    }
    // A full branch is named once, not leaf by leaf.
    const texts = [];
    const walk = list => {
      for (const li of list.children) {
        const inner = li.querySelector('ul');
        if (own(li).checked) texts.push(name(li));
        else if (inner) walk(inner);
      }
    };
    walk(tree);
    const on = leaves(tree).filter(input => input.checked);
    value.textContent = texts.join(', ') || root.dataset.placeholder || words.empty;
    value.classList.toggle('is-empty', !texts.length);
    count.textContent = on.length;
    count.hidden = !on.length;
    return on.map(input => input.value);
  };
  const toggle = open => {
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    if (!open) return;
    const at = box.getBoundingClientRect();
    root.classList.toggle('is-up', innerHeight - at.bottom < panel.offsetHeight + 12 && at.top > panel.offsetHeight);
  };

  tree.addEventListener('change', event => {
    for (const input of leaves(event.target.closest('li'))) input.checked = event.target.checked;
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: sync() }));
  });
  tree.addEventListener('keydown', event => {
    const folded = input => {
      const branch = input.closest('.fms-treepick-branch');
      return branch && !branch.parentElement.classList.contains('is-unfolded');
    };
    const shown = [...tree.querySelectorAll('input')].filter(input => !folded(input));
    const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (step && event.target.matches('input')) {
      event.preventDefault();
      shown[shown.indexOf(event.target) + step]?.focus();
    }
    const li = event.target.closest('li');
    if ((event.key === 'ArrowRight' || event.key === 'ArrowLeft') && branches.includes(li)) fold(li, event.key === 'ArrowRight');
  });
  opener.addEventListener('click', () => {
    toggle(!root.classList.contains('is-open'));
    if (root.classList.contains('is-open')) tree.querySelector('input').focus({ preventScroll: true });
  });
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    event.stopPropagation();
    toggle(false);
    opener.focus({ preventScroll: true });
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  sync();
  for (const li of branches) fold(li, own(li).indeterminate);
}
},

/* Input tag */
'tag-input': document => {
for (const root of document.querySelectorAll('.fms-tags')) {
  const input = root.querySelector('input');
  const note = root.querySelector('p');
  const help = note?.textContent;
  const { max = Infinity, type } = root.dataset;
  const name = input.name;
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { remove: text => `Remove ${text}`, full: n => `Up to ${n}. Remove one to add another.`, email: text => `"${text}" is not a complete email address.` } : { remove: text => `Hapus ${text}`, full: n => `Paling banyak ${n}. Hapus satu untuk menambah lagi.`, email: text => `"${text}" bukan alamat email yang lengkap.` };
  const box = Object.assign(document.createElement('div'), { className: 'fms-tags-box' });
  const tags = new Map(); // lower-case text -> tag

  const say = text => {
    if (!note) return;
    note.classList.toggle('is-error', !!text);
    note.textContent = text || help;
  };
  const tell = () => root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: [...tags.values()].map(tag => tag.querySelector('input').value) }));
  const remove = key => {
    tags.get(key).remove();
    tags.delete(key);
    say('');
    input.focus();
    tell();
  };
  const add = (text, fresh) => {
    const key = text.toLowerCase();
    const twin = tags.get(key);
    if (twin) {
      // Already there: point at it instead of adding it twice.
      twin.classList.remove('is-twin');
      void twin.offsetWidth;
      twin.classList.add('is-twin');
      return true;
    }
    if (tags.size >= +max) return say(words.full(max));
    if (type === 'email' && !/^\S+@\S+\.\S{2,}$/.test(text)) return say(words.email(text));
    const tag = Object.assign(document.createElement('span'), { textContent: text, className: fresh ? 'is-new' : '' });
    const button = Object.assign(document.createElement('button'), { type: 'button', ariaLabel: words.remove(text), innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6.5 6.5l11 11M17.5 6.5l-11 11"/></svg>' });
    tag.append(button, Object.assign(document.createElement('input'), { type: 'hidden', name, value: text }));
    button.addEventListener('click', () => remove(key));
    tags.set(key, tag);
    input.before(tag);
    say('');
    if (fresh) tell();
    return true;
  };
  const take = (text, fresh = true) => {
    const left = text.split(/[,\n;]/).map(part => part.trim()).filter(Boolean).filter(part => !add(part, fresh));
    input.value = left.join(', '); // what could not be added stays in the field
  };

  input.after(box);
  box.append(input);
  input.removeAttribute('name'); // the hidden inputs carry the values
  take(input.defaultValue, false);
  input.addEventListener('keydown', event => {
    if ((event.key === 'Enter' || event.key === ',') && input.value.trim()) {
      event.preventDefault();
      take(input.value);
    }
    if (event.key === 'Backspace' && !input.value && tags.size) remove([...tags.keys()].at(-1));
  });
  input.addEventListener('input', () => say(''));
  input.addEventListener('paste', event => {
    const text = event.clipboardData.getData('text');
    if (!/[,\n;]/.test(text)) return;
    event.preventDefault();
    take(input.value + text);
  });
  input.addEventListener('blur', () => input.value.trim() && take(input.value));
  box.addEventListener('click', event => event.target === box && input.focus());
}
},

/* Input angka */
'number-input': document => {
for (const root of document.querySelectorAll('.fms-number')) {
  const value = root.querySelector('input');
  const label = root.querySelector('label');
  const lang = root.closest('[lang]')?.lang || 'id';
  const english = lang.startsWith('en');
  const min = value.min === '' ? -Infinity : +value.min;
  const max = value.max === '' ? Infinity : +value.max;
  const step = +value.step || 1;
  const decimals = (value.step.split('.')[1] ?? '').length;
  const format = new Intl.NumberFormat(lang, { maximumFractionDigits: decimals });
  const [group, point] = english ? [',', '.'] : ['.', ','];
  const show = n => (Number.isNaN(n) ? '' : format.format(n));
  const read = text => (text.trim() ? +text.replaceAll(group, '').replaceAll(' ', '').replace(point, '.') : NaN);
  let now = value.value === '' ? NaN : +value.value;
  let timer;

  /* The native input keeps the plain number that is sent; the visible one shows 1.250,5. */
  const text = Object.assign(document.createElement('input'), { type: 'text', id: value.id, inputMode: decimals ? 'decimal' : 'numeric', autocomplete: 'off', required: value.required, disabled: value.disabled, value: show(now), role: 'spinbutton' });
  const box = Object.assign(document.createElement('div'), { className: 'fms-number-box' });
  const steps = Object.assign(document.createElement('div'), { className: 'fms-number-steps', innerHTML: `<button type="button" tabindex="-1" aria-label="${english ? 'Increase' : 'Tambah'}"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 15 6-6 6 6"/></svg></button><button type="button" tabindex="-1" aria-label="${english ? 'Decrease' : 'Kurangi'}"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg></button>` });
  value.type = 'hidden';
  value.removeAttribute('id');
  value.after(box);
  box.append(text);
  if (root.dataset.unit) box.append(Object.assign(document.createElement('span'), { textContent: root.dataset.unit, ariaHidden: true }));
  box.append(steps);

  const paint = () => {
    text.setAttribute('aria-valuenow', Number.isNaN(now) ? '' : now);
    text.setAttribute('aria-valuetext', `${show(now)} ${root.dataset.unit ?? ''}`.trim());
    steps.firstElementChild.setAttribute('aria-disabled', now >= max);
    steps.lastElementChild.setAttribute('aria-disabled', now <= min);
  };
  const set = (n, typing) => {
    const next = Number.isNaN(n) ? n : Math.min(max, Math.max(min, +n.toFixed(10)));
    if (!Object.is(n, next) && !Number.isNaN(n) && !typing) {
      box.classList.remove('is-stuck');
      void box.offsetWidth;
      box.classList.add('is-stuck');
    }
    if (!typing) text.value = show(next);
    if (Object.is(next, now)) return;
    now = next;
    value.value = Number.isNaN(now) ? '' : now;
    paint();
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: now }));
  };
  const nudge = times => set((Number.isNaN(now) ? Math.max(0, min) : now) + step * times);

  text.addEventListener('input', () => {
    // Keep the caret next to the same digit while the separators move around it.
    const tail = text.value.slice(text.selectionEnd).replaceAll(group, '').length;
    const [whole, rest] = text.value.replace(/[^\d,.-]/g, '').replaceAll(group, '').split(point);
    const neat = whole.replace(/\B(?=(\d{3})+(?!\d))/g, group) + (rest === undefined || !decimals ? '' : point + rest.slice(0, decimals));
    text.value = neat;
    let caret = neat.length;
    for (let seen = 0; caret > 0 && seen < tail; caret--) if (neat[caret - 1] !== group) seen++;
    text.setSelectionRange(caret, caret);
    set(read(neat), true);
  });
  text.addEventListener('change', () => set(read(text.value)));
  text.addEventListener('keydown', event => {
    const dir = { ArrowUp: 1, ArrowDown: -1, PageUp: 10, PageDown: -10 }[event.key];
    if (!dir) return;
    event.preventDefault();
    nudge(dir * (event.shiftKey ? 10 : 1));
  });
  for (const [button, dir] of [[steps.firstElementChild, 1], [steps.lastElementChild, -1]]) {
    // Hold to repeat, a little faster every time.
    const repeat = wait => {
      timer = setTimeout(() => {
        nudge(dir);
        repeat(Math.max(50, wait * 0.85));
      }, wait);
    };
    button.addEventListener('pointerdown', event => {
      event.preventDefault();
      nudge(dir);
      repeat(400);
    });
    for (const type of ['pointerup', 'pointerleave', 'pointercancel']) button.addEventListener(type, () => clearTimeout(timer));
    button.addEventListener('click', event => event.detail || nudge(dir)); // screen readers click without a pointer
  }
  /* Dragging the label sideways changes the number, 6 pixels per step. */
  label?.addEventListener('pointerdown', event => {
    const from = event.clientX;
    const start = Number.isNaN(now) ? 0 : now;
    label.setPointerCapture(event.pointerId);
    const move = drag => set(Math.min(max, Math.max(min, start + Math.round((drag.clientX - from) / 6) * step)));
    label.addEventListener('pointermove', move);
    label.addEventListener('lostpointercapture', () => label.removeEventListener('pointermove', move), { once: true });
  });
  paint();
}
},

/* Input bermasker */
'masked-input': document => {
for (const root of document.querySelectorAll('.fms-mask')) {
  const value = root.querySelector('input');
  const note = root.querySelector('p');
  const help = note?.textContent;
  const mask = value.dataset.mask; // 0 is a digit, A is a letter, the rest is written for you
  const slots = [...mask].filter(sign => sign === '0' || sign === 'A');
  const least = +value.dataset.min || slots.length;

  /* The native input keeps the bare characters that are sent; the visible one shows the pattern. */
  const text = Object.assign(document.createElement('input'), { type: 'text', id: value.id, autocomplete: value.autocomplete || 'off', inputMode: slots.includes('A') ? 'text' : 'numeric', required: value.required });
  const rest = Object.assign(document.createElement('span'), { ariaHidden: true });
  const wrap = Object.assign(document.createElement('div'), { className: 'fms-mask-text' });
  const count = document.createElement('output');
  const box = Object.assign(document.createElement('div'), { className: 'fms-mask-box' });
  value.type = 'hidden';
  value.removeAttribute('id');
  value.after(box);
  wrap.append(rest, text);
  box.append(wrap, count);
  box.insertAdjacentHTML('beforeend', '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5" pathLength="1"/></svg>');
  if (note) {
    note.id ||= `${text.id}-note`;
    text.setAttribute('aria-describedby', note.id);
  }

  const bare = typed => {
    const out = [];
    for (const sign of typed.toUpperCase()) {
      const slot = slots[out.length];
      if (slot && (slot === '0' ? /\d/ : /[A-Z]/).test(sign)) out.push(sign);
    }
    return out.join('');
  };
  const dress = raw => {
    let out = '';
    let i = 0;
    for (const sign of mask) {
      if (i >= raw.length) break;
      out += sign === '0' || sign === 'A' ? raw[i++] : sign;
    }
    return out;
  };
  const say = error => {
    box.classList.toggle('is-error', error);
    text.setAttribute('aria-invalid', error);
    if (!note) return;
    note.classList.toggle('is-error', error);
    note.textContent = error ? note.dataset.error : help;
  };
  const set = (typed, caretTail = 0) => {
    const raw = bare(typed);
    const shown = dress(raw);
    text.value = shown;
    value.value = raw;
    const typedPart = document.createElement('i');
    typedPart.textContent = shown;
    rest.replaceChildren(typedPart, mask.slice(shown.length));
    count.textContent = raw.length ? `${raw.length}/${least}` : '';
    const full = raw.length >= least;
    box.classList.toggle('is-full', full);
    text.setCustomValidity(raw && !full ? note?.dataset.error || mask : '');
    if (full || !raw) say(false);
    // Keep the caret next to the same character while the spaces move around it.
    let caret = shown.length;
    for (let seen = 0; caret > 0 && seen < caretTail; caret--) if (/[\dA-Z]/.test(shown[caret - 1])) seen++;
    return caret;
  };

  text.addEventListener('input', () => {
    const caret = set(text.value, bare(text.value.slice(text.selectionEnd)).length);
    text.setSelectionRange(caret, caret);
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: { value: value.value, complete: value.value.length >= least } }));
  });
  text.addEventListener('blur', () => say(value.value.length > 0 && value.value.length < least));
  set(value.value);
}
},

/* Checkbox */
'checkbox': document => {
for (const group of document.querySelectorAll('.fms-tick')) {
  const all = group.querySelector('[data-all]');
  const items = [...group.querySelectorAll('input[type="checkbox"]')].filter(input => input !== all && !input.disabled);

  const sync = () => {
    const on = items.filter(input => input.checked).length;
    if (all) {
      all.checked = on === items.length;
      all.indeterminate = on > 0 && on < items.length;
    }
    return items.filter(input => input.checked).map(input => input.value);
  };
  group.addEventListener('change', event => {
    if (event.target === all) for (const input of items) input.checked = all.checked;
    group.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: sync() }));
  });
  sync();
}
},

/* Color picker */
'color-picker': document => {
for (const root of document.querySelectorAll('.fms-color')) {
  const value = root.querySelector('input[type="color"]');
  const label = root.querySelector('label');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { area: 'Saturation and brightness', hue: 'Hue', hex: 'Hex code', drop: 'Pick from the screen', say: (s, v) => `saturation ${s} percent, brightness ${v} percent` } : { area: 'Kepekatan dan kecerahan', hue: 'Rona', hex: 'Kode hex', drop: 'Ambil dari layar', say: (s, v) => `kepekatan ${s} persen, kecerahan ${v} persen` };
  const swatches = (root.dataset.swatches ?? '').split(/[\s,]+/).filter(Boolean);
  let [h, s, v] = [0, 0, 0]; // hue 0-360, saturation and value 0-1

  const toHex = () => {
    const f = n => {
      const k = (n + h / 60) % 6;
      return v - v * s * Math.max(0, Math.min(k, 4 - k, 1));
    };
    return `#${[f(5), f(3), f(1)].map(n => Math.round(n * 255).toString(16).padStart(2, '0')).join('')}`;
  };
  const fromHex = hex => {
    const [r, g, b] = [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16) / 255);
    const top = Math.max(r, g, b);
    const span = top - Math.min(r, g, b);
    if (span) h = (60 * (top === r ? (g - b) / span : top === g ? 2 + (b - r) / span : 4 + (r - g) / span) + 360) % 360;
    s = top && span / top;
    v = top;
  };
  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const code = make('code');
  const opener = make('button', { type: 'button', id: value.id }, make('span', { className: 'fms-color-chip' }), code);
  opener.setAttribute('aria-haspopup', 'dialog');
  opener.setAttribute('aria-expanded', false);
  const area = make('div', { className: 'fms-color-area', role: 'slider', tabIndex: 0, ariaLabel: words.area }, make('i'));
  const hue = make('input', { type: 'range', className: 'fms-color-hue', min: 0, max: 360, ariaLabel: words.hue });
  const hex = make('input', { type: 'text', maxLength: 7, spellcheck: false, autocomplete: 'off', ariaLabel: words.hex });
  const row = make('div', { className: 'fms-color-row' }, hex);
  const presets = make('div', { className: 'fms-color-swatches' }, ...swatches.map(color => {
    const button = make('button', { type: 'button', ariaLabel: color, value: color.toLowerCase() });
    button.style.setProperty('--c', color);
    return button;
  }));
  const panel = make('div', { className: 'fms-color-pop', role: 'dialog', ariaLabel: label?.textContent, tabIndex: -1 }, area, hue, row);
  if (swatches.length) panel.append(presets);
  const box = make('div', { className: 'fms-color-box' }, opener, panel);
  value.type = 'hidden';
  value.removeAttribute('id');
  value.after(box);
  if (label) {
    label.id ||= `${opener.id}-label`;
    code.id = `${opener.id}-value`;
    opener.setAttribute('aria-labelledby', `${label.id} ${code.id}`);
  }

  const paint = quiet => {
    const now = toHex();
    for (const [name, part] of [['now', now], ['hue', h], ['sx', s], ['sy', v]]) box.style.setProperty(`--${name}`, part);
    code.textContent = now;
    hue.value = h;
    hue.setAttribute('aria-valuetext', `${Math.round(h)}°`);
    area.setAttribute('aria-valuenow', Math.round(s * 100));
    area.setAttribute('aria-valuetext', words.say(Math.round(s * 100), Math.round(v * 100)));
    if (hex !== hex.getRootNode().activeElement) hex.value = now;
    hex.setAttribute('aria-invalid', false);
    for (const button of presets.children) button.setAttribute('aria-pressed', button.value === now);
    value.value = now;
    if (!quiet) root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: now }));
  };
  const toggle = open => {
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    if (!open) return;
    const at = box.getBoundingClientRect();
    root.classList.toggle('is-up', innerHeight - at.bottom < panel.offsetHeight + 12 && at.top > panel.offsetHeight);
  };
  const drag = event => {
    const at = area.getBoundingClientRect();
    s = Math.min(1, Math.max(0, (event.clientX - at.left) / at.width));
    v = 1 - Math.min(1, Math.max(0, (event.clientY - at.top) / at.height));
    paint();
  };

  opener.addEventListener('click', () => {
    toggle(!root.classList.contains('is-open'));
    if (root.classList.contains('is-open')) area.focus({ preventScroll: true });
  });
  area.addEventListener('pointerdown', event => {
    area.setPointerCapture(event.pointerId);
    drag(event);
    area.addEventListener('pointermove', drag);
    area.addEventListener('lostpointercapture', () => area.removeEventListener('pointermove', drag), { once: true });
  });
  area.addEventListener('keydown', event => {
    const move = { ArrowRight: [1, 0], ArrowLeft: [-1, 0], ArrowUp: [0, 1], ArrowDown: [0, -1] }[event.key];
    if (!move) return;
    event.preventDefault();
    const size = event.shiftKey ? 0.1 : 0.01;
    s = Math.min(1, Math.max(0, s + move[0] * size));
    v = Math.min(1, Math.max(0, v + move[1] * size));
    paint();
  });
  hue.addEventListener('input', () => {
    h = +hue.value;
    paint();
  });
  const take = text => {
    const full = text.trim().replace(/^#?([\da-f])([\da-f])([\da-f])$/i, '#$1$1$2$2$3$3').replace(/^(?!#)/, '#').toLowerCase();
    if (!/^#[\da-f]{6}$/.test(full)) return hex.setAttribute('aria-invalid', true);
    fromHex(full);
    paint();
  };
  hex.addEventListener('input', () => take(hex.value));
  hex.addEventListener('blur', () => paint(true));
  presets.addEventListener('click', event => event.target.value && take(event.target.value));
  if (window.EyeDropper) {
    const drop = make('button', { type: 'button', ariaLabel: words.drop, innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m13 7 4 4M4.5 19.5l1-4L14 7l3 3-8.5 8.5zM15 6l1.6-1.6a2 2 0 0 1 3 3L18 9"/></svg>' });
    drop.addEventListener('click', () => new EyeDropper().open().then(result => take(result.sRGBHex), () => {}));
    row.append(drop);
  }
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    event.stopPropagation();
    toggle(false);
    opener.focus({ preventScroll: true });
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  fromHex(value.value);
  paint(true);
}
},

/* Form dengan ringkasan galat */
'fieldset': document => {
for (const form of document.querySelectorAll('.fms-form')) {
  const box = form.querySelector('.fms-form-errors');
  const english = (form.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { title: n => `${n} thing${n > 1 ? 's' : ''} to fix before sending`, optional: '(optional)', left: 'Check this field.' } : { title: n => `${n} hal perlu diperbaiki sebelum dikirim`, optional: '(opsional)', left: 'Periksa kolom ini.' };
  const fields = [...form.querySelectorAll('input[id], textarea[id], select[id]')];
  const label = field => form.querySelector(`label[for="${field.id}"]`);
  let tried = false; // problems only show after the first attempt to send

  for (const field of fields) {
    if (field.required || !label(field)) continue;
    label(field).classList.add('is-optional');
    label(field).dataset.optional = words.optional;
  }
  const check = field => {
    const bad = !field.validity.valid;
    const id = `${field.id}-error`;
    let note = form.querySelector(`#${id}`);
    field.setAttribute('aria-invalid', bad);
    if (!bad) {
      note?.remove();
      field.removeAttribute('aria-describedby');
      return true;
    }
    if (!note) {
      note = Object.assign(document.createElement('small'), { id });
      field.after(note);
      field.setAttribute('aria-describedby', id);
    }
    note.textContent = field.dataset.error || field.validationMessage || words.left;
    return false;
  };
  const list = () => {
    const wrong = fields.filter(field => !field.validity.valid);
    box.hidden = !wrong.length;
    if (!wrong.length) return;
    const title = Object.assign(document.createElement('b'), { textContent: words.title(wrong.length) });
    const items = Object.assign(document.createElement('ul'));
    for (const field of wrong) {
      const link = Object.assign(document.createElement('a'), { href: `#${field.id}`, textContent: field.dataset.error || label(field)?.textContent });
      link.addEventListener('click', event => {
        event.preventDefault();
        field.focus();
      });
      const row = document.createElement('li');
      row.append(link);
      items.append(row);
    }
    box.replaceChildren(title, items);
  };

  form.addEventListener('submit', event => {
    tried = true;
    const good = fields.map(check).every(Boolean);
    list();
    if (!good) {
      event.preventDefault();
      return box.focus();
    }
    /* Call event.detail.wait() to stay on the page and send the data yourself. */
    let wait = !form.getAttribute('action');
    form.dispatchEvent(new CustomEvent('fms:send', { bubbles: true, detail: { data: new FormData(form), wait: () => (wait = true) } }));
    if (wait) event.preventDefault();
  });
  form.addEventListener('input', event => {
    if (!tried || !fields.includes(event.target)) return;
    check(event.target);
    list();
  });
}
},

/* Crop foto */
'image-crop': document => {
for (const root of document.querySelectorAll('.fms-crop')) {
  const frame = root.querySelector('.fms-crop-frame');
  const image = root.querySelector('img');
  const zoom = root.querySelector('input[type="range"]');
  const file = root.querySelector('input[type="file"]');
  const ratio = +root.dataset.ratio || 1;
  const size = +root.dataset.size || 512; // width of the result in pixels
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const hole = Object.assign(document.createElement('div'), { className: 'fms-crop-hole' });
  frame.append(hole);
  Object.assign(frame, { tabIndex: 0, role: 'group', ariaLabel: english ? 'Photo. Arrow keys move it, plus and minus zoom.' : 'Foto. Panah menggesernya, plus dan minus memperbesar.' });
  let cut = { x: 0, y: 0, w: 1, h: 1 }; // the hole, in frame pixels
  let at = { x: 0, y: 0 }; // top left of the picture, in frame pixels
  let base = 1; // scale at which the picture just covers the hole
  let late;

  const scale = () => base * zoom.value;
  const paint = () => {
    const [w, h] = [image.naturalWidth * scale(), image.naturalHeight * scale()];
    // The picture always covers the hole.
    at.x = Math.min(cut.x, Math.max(cut.x + cut.w - w, at.x));
    at.y = Math.min(cut.y, Math.max(cut.y + cut.h - h, at.y));
    image.style.transform = `translate(${at.x}px, ${at.y}px) scale(${scale()})`;
    clearTimeout(late);
    late = setTimeout(tell, 250);
  };
  /* Zooms around a point, so what is under it stays there. */
  const resize = (value, x = cut.x + cut.w / 2, y = cut.y + cut.h / 2) => {
    const before = scale();
    zoom.value = value;
    const k = scale() / before;
    at = { x: x - (x - at.x) * k, y: y - (y - at.y) * k };
    paint();
  };
  const fit = () => {
    if (!image.naturalWidth) return;
    const [w, h] = [frame.clientWidth, frame.clientHeight];
    const cw = Math.min(w - 32, (h - 32) * ratio);
    cut = { x: (w - cw) / 2, y: (h - cw / ratio) / 2, w: cw, h: cw / ratio };
    hole.style.cssText = `left: ${cut.x}px; top: ${cut.y}px; width: ${cut.w}px; height: ${cut.h}px`;
    base = Math.max(cut.w / image.naturalWidth, cut.h / image.naturalHeight);
    // Start with the whole frame covered; zooming out stops at the hole.
    zoom.value = zoom.dataset.last = Math.max(w / image.naturalWidth, h / image.naturalHeight) / base;
    at = { x: (w - image.naturalWidth * scale()) / 2, y: (h - image.naturalHeight * scale()) / 2 };
    paint();
  };
  const result = () => {
    const canvas = Object.assign(document.createElement('canvas'), { width: size, height: Math.round(size / ratio) });
    const k = 1 / scale();
    canvas.getContext('2d').drawImage(image, (cut.x - at.x) * k, (cut.y - at.y) * k, cut.w * k, cut.h * k, 0, 0, canvas.width, canvas.height);
    return new Promise(done => canvas.toBlob(done, 'image/jpeg', 0.9));
  };
  let changed = false;
  async function tell() {
    const blob = await result().catch(() => null); // pictures from another site cannot be read back
    if (!blob) return;
    if (changed) {
      // The cut picture replaces the chosen file, so a normal form sends it.
      const box = new DataTransfer();
      box.items.add(new File([blob], 'foto.jpg', { type: 'image/jpeg' }));
      file.files = box.files;
    }
    root.dispatchEvent(new CustomEvent('fms:crop', { bubbles: true, detail: { blob } }));
  }

  zoom.addEventListener('input', () => {
    const next = zoom.value;
    zoom.value = zoom.dataset.last ?? 1;
    resize(next);
    zoom.dataset.last = next;
  });
  file.addEventListener('change', () => {
    const picked = file.files[0];
    if (!picked?.type.startsWith('image/')) return;
    const url = URL.createObjectURL(picked);
    image.addEventListener('load', () => URL.revokeObjectURL(url), { once: true });
    changed = true;
    image.src = url;
  });
  const touches = new Map();
  frame.addEventListener('pointerdown', event => {
    frame.setPointerCapture(event.pointerId);
    touches.set(event.pointerId, event);
    root.classList.add('is-held');
  });
  frame.addEventListener('pointermove', event => {
    const old = touches.get(event.pointerId);
    if (!old) return;
    const other = [...touches.values()].find(touch => touch.pointerId !== event.pointerId);
    if (other) {
      // Two fingers pinch.
      const reach = touch => Math.hypot(touch.clientX - other.clientX, touch.clientY - other.clientY);
      const box = frame.getBoundingClientRect();
      resize(zoom.value * (reach(event) / reach(old)), (event.clientX + other.clientX) / 2 - box.left, (event.clientY + other.clientY) / 2 - box.top);
      zoom.dataset.last = zoom.value;
    } else {
      at.x += event.clientX - old.clientX;
      at.y += event.clientY - old.clientY;
      paint();
    }
    touches.set(event.pointerId, event);
  });
  for (const type of ['pointerup', 'pointercancel'])
    frame.addEventListener(type, event => {
      touches.delete(event.pointerId);
      root.classList.toggle('is-held', touches.size > 0);
    });
  frame.addEventListener('wheel', event => {
    event.preventDefault();
    const box = frame.getBoundingClientRect();
    resize(zoom.value * Math.exp(-event.deltaY / 400), event.clientX - box.left, event.clientY - box.top);
    zoom.dataset.last = zoom.value;
  }, { passive: false });
  frame.addEventListener('keydown', event => {
    const move = { ArrowLeft: [12, 0], ArrowRight: [-12, 0], ArrowUp: [0, 12], ArrowDown: [0, -12] }[event.key];
    const grow = { '+': 1.1, '=': 1.1, '-': 1 / 1.1 }[event.key];
    if (!move && !grow) return;
    event.preventDefault();
    if (grow) {
      resize(zoom.value * grow);
      zoom.dataset.last = zoom.value;
    } else {
      at.x += move[0];
      at.y += move[1];
      paint();
    }
  });
  image.addEventListener('load', fit);
  new ResizeObserver(fit).observe(frame);
}
},

/* Edit di tempat */
'inline-edit': document => {
for (const root of document.querySelectorAll('.fms-inline')) {
  const input = root.querySelector('input');
  const title = root.querySelector('span');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { edit: `Edit ${title.textContent}`, save: 'Save', undo: 'Cancel', need: 'This cannot be empty.', fail: 'Not saved. Try again.' } : { edit: `Ubah ${title.textContent}`, save: 'Simpan', undo: 'Batal', need: 'Bagian ini tidak boleh kosong.', fail: 'Belum tersimpan. Coba lagi.' };
  const icon = path => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${path}"/></svg>`;
  const tools = Object.assign(document.createElement('div'), {
    className: 'fms-inline-do',
    innerHTML: `<button type="button" data-do="edit" aria-label="${words.edit}">${icon('M4.5 19.5l1-4L16 5l3 3L8.500 18.500zM14 7l3 3')}</button><button type="button" data-do="undo" aria-label="${words.undo}">${icon('M6.500 6.500l11 11M17.500 6.500l-11 11')}</button><button type="button" data-do="save" aria-label="${words.save}">${icon('m5 12.500 4.500 4.500L19 7.500')}</button>`.replace(/\.500/g, '.5'),
  });
  const note = Object.assign(document.createElement('p'), { role: 'alert' });
  const pencil = tools.firstElementChild;
  let saved = input.value;

  input.setAttribute('aria-label', title.textContent);
  input.readOnly = true;
  input.after(tools);
  root.append(note);

  const edit = on => {
    root.classList.toggle('is-editing', on);
    root.classList.remove('is-failed', 'is-done');
    input.readOnly = !on;
    note.textContent = '';
    if (on) {
      input.focus();
      input.setSelectionRange(input.value.length, input.value.length);
    } else if (root.contains(root.getRootNode().activeElement)) pencil.focus({ preventScroll: true });
  };
  const undo = () => {
    input.value = saved;
    edit(false);
  };
  const save = async () => {
    const value = input.value.trim();
    if (value === saved) return undo();
    if (!value && input.required) return (note.textContent = words.need), root.classList.add('is-failed');
    /* Call event.detail.until(promise) to save on a server; the row waits for it. */
    const waits = [];
    root.dispatchEvent(new CustomEvent('fms:save', { bubbles: true, detail: { name: input.name, value, until: promise => waits.push(promise) } }));
    root.classList.add('is-saving');
    input.readOnly = true;
    try {
      await Promise.all(waits);
      saved = input.value = value;
      edit(false);
      root.classList.add('is-done');
      pencil.innerHTML = icon('m5 12.5 4.5 4.5L19 7.5');
      setTimeout(() => {
        root.classList.remove('is-done');
        pencil.innerHTML = icon('M4.5 19.5l1-4L16 5l3 3L8.5 18.5zM14 7l3 3');
      }, 1400);
    } catch {
      input.readOnly = false;
      root.classList.add('is-failed');
      note.textContent = words.fail;
      input.focus();
    }
    root.classList.remove('is-saving');
  };

  input.addEventListener('click', () => input.readOnly && !root.classList.contains('is-saving') && edit(true));
  input.addEventListener('keydown', event => {
    if (input.readOnly && (event.key === 'Enter' || event.key === 'F2')) {
      event.preventDefault();
      return edit(true);
    }
    if (input.readOnly) return;
    if (event.key === 'Enter') {
      event.preventDefault();
      save();
    }
    if (event.key === 'Escape') {
      event.stopPropagation();
      undo();
    }
  });
  tools.addEventListener('click', event => {
    const what = event.target.closest('button')?.dataset.do;
    if (what === 'edit') edit(true);
    if (what === 'undo') undo();
    if (what === 'save') save();
  });
}
},

/* Range dua titik */
'range-slider': document => {
for (const root of document.querySelectorAll('.fms-range')) {
  const rail = root.querySelector('.fms-range-rail');
  const [low, high] = rail.querySelectorAll('input');
  const { gap = 0, prefix = '', suffix = '', bars } = root.dataset;
  const format = new Intl.NumberFormat(root.closest('[lang]')?.lang || 'id');
  const show = n => `${prefix}${format.format(n)}${suffix}`;
  const [min, max] = [+low.min, +low.max];
  const text = document.createElement('output');
  const chart = Object.assign(document.createElement('div'), { className: 'fms-range-bars', ariaHidden: true });
  rail.before(text);

  /* Optional: how many items sit at each price. The bars inside the range light up. */
  const counts = bars ? bars.split(/[\s,]+/).map(Number) : [];
  if (counts.length) {
    const top = Math.max(...counts);
    for (const n of counts) {
      const bar = document.createElement('i');
      bar.style.setProperty('--v', (n / top) * 100);
      chart.append(bar);
    }
    rail.before(chart);
  }

  const paint = () => {
    const [a, b] = [low, high].map(input => (input.value - min) / (max - min));
    rail.style.setProperty('--a', a);
    rail.style.setProperty('--b', b);
    [...chart.children].forEach((bar, i) => {
      const middle = (i + 0.5) / counts.length;
      bar.classList.toggle('is-in', middle >= a && middle <= b);
    });
    text.textContent = `${show(+low.value)} \u2013 ${show(+high.value)}`;
    for (const input of [low, high]) input.setAttribute('aria-valuetext', show(+input.value));
    // Where both handles meet at the end, the lower one must stay reachable.
    low.style.zIndex = a > 0.9 ? 2 : 1;
  };
  rail.addEventListener('input', event => {
    if (event.target === low) low.value = Math.min(+low.value, +high.value - gap);
    else high.value = Math.max(+high.value, +low.value + +gap);
    paint();
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: { min: +low.value, max: +high.value } }));
  });
  rail.addEventListener('pointerdown', () => root.classList.add('is-held'));
  for (const type of ['pointerup', 'pointercancel']) addEventListener(type, () => root.classList.remove('is-held'));
  paint();
}
},

/* Editor teks */
'rich-text': document => {
for (const root of document.querySelectorAll('.fms-editor')) {
  const value = root.querySelector('textarea');
  const label = root.querySelector('label');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const names = english ? ['Bold', 'Italic', 'Heading', 'Bulleted list', 'Numbered list', 'Quote', 'Link', 'Undo', 'Redo', 'Apply'] : ['Tebal', 'Miring', 'Judul', 'Daftar titik', 'Daftar angka', 'Kutipan', 'Tautan', 'Urungkan', 'Ulangi', 'Terapkan'];
  const TOOLS = [
    ['bold', 'M7 5h6a3.5 3.5 0 0 1 0 7H7zM7 12h7a3.5 3.5 0 0 1 0 7H7z', 'b'],
    ['italic', 'M10 5h7M7 19h7M14 5l-4 14', 'i'],
    ['heading', 'M6 5v14M18 5v14M6 12h12'],
    null,
    ['insertUnorderedList', 'M9.5 6H20M9.5 12H20M9.5 18H20M4.5 6h.01M4.5 12h.01M4.5 18h.01'],
    ['insertOrderedList', 'M10 6h10M10 12h10M10 18h10M4 4.5l1.5-.7V9M4 14.6c.4-1.4 2.6-1.2 2.6.2 0 1-2.6 2-2.6 3.4h2.7'],
    ['quote', 'M10 7H5.5v5H10zM10 12c0 3-1.5 4.5-4 5M19 7h-4.5v5H19zM19 12c0 3-1.5 4.5-4 5'],
    ['link', 'M10 14a4 4 0 0 0 5.7 0l2.8-2.8a4 4 0 0 0-5.7-5.7l-1.3 1.3M14 10a4 4 0 0 0-5.7 0l-2.8 2.8a4 4 0 0 0 5.7 5.7l1.3-1.3'],
    null,
    ['undo', 'M8 5 4 9l4 4M4 9h10a5.5 5.5 0 0 1 0 11h-3'],
    ['redo', 'm16 5 4 4-4 4M20 9H10a5.5 5.5 0 0 0 0 11h3'],
  ];
  // Only these tags survive; everything else is unwrapped.
  const ALLOWED = 'P,BR,STRONG,EM,H3,UL,OL,LI,BLOCKQUOTE,A'.split(',');
  const RENAME = { B: 'strong', I: 'em', DIV: 'p', H1: 'h3', H2: 'h3', H4: 'h3' };

  const clean = html => {
    const page = new DOMParser().parseFromString(html, 'text/html').body;
    for (const bad of page.querySelectorAll('script, style, meta, link, iframe, object')) bad.remove();
    for (let el of [...page.querySelectorAll('*')].reverse()) {
      if (RENAME[el.tagName]) {
        const fresh = page.ownerDocument.createElement(RENAME[el.tagName]);
        fresh.append(...el.childNodes);
        if (el.getAttribute('href')) fresh.setAttribute('href', el.getAttribute('href'));
        el.replaceWith(fresh);
        el = fresh;
      }
      const href = el.tagName === 'A' && /^(https?:|mailto:|tel:|\/|#)/i.test(el.getAttribute('href') ?? '') ? el.getAttribute('href') : null;
      for (const { name } of [...el.attributes]) el.removeAttribute(name);
      if (href) el.setAttribute('href', href);
      if (!ALLOWED.includes(el.tagName) || (el.tagName === 'A' && !href)) el.replaceWith(...el.childNodes);
    }
    return page.innerHTML.trim();
  };

  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const page = make('div', { className: 'fms-editor-page', contentEditable: true, role: 'textbox', ariaMultiLine: true, innerHTML: clean(value.value) });
  page.dataset.placeholder = value.placeholder;
  const bar = make('div', { className: 'fms-editor-bar', role: 'toolbar', ariaLabel: label?.textContent });
  let n = 0;
  for (const tool of TOOLS) {
    if (!tool) {
      bar.append(document.createElement('i'));
      continue;
    }
    const button = make('button', { type: 'button', ariaLabel: names[n], title: names[n], tabIndex: n++ ? -1 : 0, innerHTML: `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${tool[1]}"/></svg>` });
    button.dataset.tool = tool[0];
    bar.append(button);
  }
  const address = make('input', { type: 'url', placeholder: 'https://', ariaLabel: names[6] });
  const link = make('div', { className: 'fms-editor-link', hidden: true }, address, make('button', { type: 'button', textContent: names[9] }));
  const box = make('div', { className: 'fms-editor-box' }, bar, link, page);
  value.hidden = true;
  value.after(box);
  if (label) {
    label.id ||= `${value.id}-label`;
    label.removeAttribute('for');
    label.addEventListener('click', () => page.focus());
    page.setAttribute('aria-labelledby', label.id);
  }

  const doc = root.ownerDocument;
  const select = () => root.getRootNode().getSelection?.() ?? doc.getSelection();
  const around = tag => {
    let node = select()?.anchorNode;
    while (node && node !== page) {
      if (node.nodeName === tag) return node;
      node = node.parentNode;
    }
    return null;
  };
  const state = { bold: () => doc.queryCommandState('bold'), italic: () => doc.queryCommandState('italic'), heading: () => !!around('H3'), insertUnorderedList: () => !!around('UL'), insertOrderedList: () => !!around('OL'), quote: () => !!around('BLOCKQUOTE'), link: () => !!around('A') };
  const paint = () => {
    for (const button of bar.querySelectorAll('button')) if (state[button.dataset.tool]) button.setAttribute('aria-pressed', state[button.dataset.tool]());
  };
  const save = () => {
    if (!page.textContent.trim() && !page.querySelector('li')) page.replaceChildren();
    value.value = clean(page.innerHTML);
    paint();
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value.value }));
  };
  let spot = null; // the selection to come back to after typing a link
  const run = name => {
    page.focus();
    // execCommand is deprecated on paper, but every browser still ships it and it keeps undo working.
    if (name === 'heading') doc.execCommand('formatBlock', false, around('H3') ? 'p' : 'h3');
    else if (name === 'quote') doc.execCommand('formatBlock', false, around('BLOCKQUOTE') ? 'p' : 'blockquote');
    else if (name === 'link') {
      const now = around('A');
      if (now) {
        const range = doc.createRange();
        range.selectNodeContents(now);
        select().removeAllRanges();
        select().addRange(range);
        doc.execCommand('unlink');
      } else {
        spot = select().rangeCount ? select().getRangeAt(0).cloneRange() : null;
        link.hidden = false;
        return address.focus();
      }
    } else doc.execCommand(name);
    save();
  };
  const apply = () => {
    const text = address.value.trim();
    link.hidden = true;
    address.value = '';
    page.focus();
    if (spot) {
      select().removeAllRanges();
      select().addRange(spot);
    }
    if (!text) return;
    const href = /^(https?:|mailto:|tel:)/i.test(text) ? text : `https://${text}`;
    if (select().isCollapsed) doc.execCommand('insertText', false, text);
    if (select().isCollapsed) select().modify?.('extend', 'backward', 'word');
    doc.execCommand('createLink', false, href);
    save();
  };

  bar.addEventListener('pointerdown', event => event.preventDefault()); // the selection stays in the text
  bar.addEventListener('click', event => {
    const name = event.target.closest('button')?.dataset.tool;
    if (name) run(name);
  });
  bar.addEventListener('keydown', event => {
    const step = { ArrowRight: 1, ArrowLeft: -1 }[event.key];
    if (!step) return;
    event.preventDefault();
    const buttons = [...bar.querySelectorAll('button')];
    const next = buttons[(buttons.indexOf(event.target) + step + buttons.length) % buttons.length];
    for (const button of buttons) button.tabIndex = button === next ? 0 : -1;
    next.focus();
  });
  link.lastElementChild.addEventListener('click', apply);
  address.addEventListener('keydown', event => {
    if (event.key === 'Enter') {
      event.preventDefault();
      apply();
    }
    if (event.key === 'Escape') {
      event.stopPropagation();
      address.value = '';
      apply();
    }
  });
  page.addEventListener('input', save);
  page.addEventListener('keydown', event => {
    if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === 'k') {
      event.preventDefault();
      run('link');
    }
  });
  page.addEventListener('paste', event => {
    event.preventDefault();
    const html = event.clipboardData.getData('text/html');
    if (html) doc.execCommand('insertHTML', false, clean(html));
    else doc.execCommand('insertText', false, event.clipboardData.getData('text'));
  });
  for (const type of ['keyup', 'pointerup', 'focus']) page.addEventListener(type, paint);
  doc.execCommand('defaultParagraphSeparator', false, 'p');
  value.value = clean(value.value);
}
},

/* Tanda tangan */
'signature': document => {
for (const root of document.querySelectorAll('.fms-signature')) {
  const value = root.querySelector('input[type="hidden"]');
  const title = root.querySelector('span');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { hint: 'Sign here', undo: 'Undo', clear: 'Clear', type: 'Type a name', draw: 'Draw' } : { hint: 'Tanda tangan di sini', undo: 'Urungkan', clear: 'Hapus', type: 'Ketik nama', draw: 'Gambar' };
  const NS = 'http://www.w3.org/2000/svg';
  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const pad = make('div', { className: 'fms-signature-pad', innerHTML: '<svg aria-hidden="true"></svg>' });
  const svg = pad.firstElementChild;
  const name = make('input', { type: 'text', hidden: true, autocomplete: 'name', maxLength: 40 });
  name.setAttribute('aria-labelledby', title.id);
  pad.append(make('p', { textContent: words.hint }), name);
  const [undo, clear, swap] = [words.undo, words.clear, words.type].map(textContent => make('button', { type: 'button', textContent }));
  root.append(pad, make('div', { className: 'fms-signature-row' }, undo, clear, swap));
  let strokes = []; // each stroke is a list of points

  /* A smooth line: every point is a control point, every midpoint is on the curve. */
  const path = points => {
    if (points.length < 3) return `M${points[0]}L${points.at(-1).map(n => n + 0.01)}`;
    let d = `M${points[0]}`;
    for (let i = 1; i < points.length - 1; i++) d += `Q${points[i]} ${(points[i][0] + points[i + 1][0]) / 2},${(points[i][1] + points[i + 1][1]) / 2}`;
    return `${d}L${points.at(-1)}`;
  };
  /* PNG on a transparent background, cut to the signature itself. */
  const picture = () => {
    const canvas = document.createElement('canvas');
    const pen = canvas.getContext('2d');
    if (!name.hidden) {
      if (!name.value.trim()) return '';
      const font = getComputedStyle(name).font;
      pen.font = font;
      [canvas.width, canvas.height] = [(pen.measureText(name.value).width + 40) * 2, 140];
      pen.scale(2, 2);
      Object.assign(pen, { font, fillStyle: '#111', textBaseline: 'middle' });
      pen.fillText(name.value, 20, 35);
      return canvas.toDataURL('image/png');
    }
    if (!strokes.length) return '';
    const all = strokes.flat();
    const [x, y] = [0, 1].map(axis => Math.min(...all.map(point => point[axis])) - 8);
    const [right, bottom] = [0, 1].map(axis => Math.max(...all.map(point => point[axis])) + 8);
    [canvas.width, canvas.height] = [(right - x) * 2, (bottom - y) * 2];
    pen.scale(2, 2);
    pen.translate(-x, -y);
    Object.assign(pen, { strokeStyle: '#111', lineWidth: 2.8, lineCap: 'round', lineJoin: 'round' });
    for (const points of strokes) pen.stroke(new Path2D(path(points)));
    return canvas.toDataURL('image/png');
  };
  const save = () => {
    value.value = picture();
    root.classList.toggle('is-signed', !!value.value);
    undo.disabled = !name.hidden || !strokes.length;
    clear.disabled = !value.value;
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value.value }));
  };

  svg.addEventListener('pointerdown', event => {
    event.preventDefault();
    svg.setPointerCapture(event.pointerId);
    const spot = e => {
      const at = svg.getBoundingClientRect();
      return [e.clientX - at.left, e.clientY - at.top].map(n => Math.round(n * 10) / 10);
    };
    const points = [spot(event)];
    const line = root.ownerDocument.createElementNS(NS, 'path');
    svg.append(line);
    line.setAttribute('d', path(points));
    root.classList.add('is-signed');
    const move = e => {
      for (const step of e.getCoalescedEvents?.() ?? [e]) points.push(spot(step));
      line.setAttribute('d', path(points));
    };
    svg.addEventListener('pointermove', move);
    svg.addEventListener('lostpointercapture', () => {
      svg.removeEventListener('pointermove', move);
      strokes.push(points);
      save();
    }, { once: true });
  });
  undo.addEventListener('click', () => {
    strokes.pop();
    svg.lastElementChild?.remove();
    save();
  });
  clear.addEventListener('click', () => {
    name.value = '';
    strokes = [];
    root.classList.add('is-clearing');
    const wipe = () => {
      root.classList.remove('is-clearing');
      svg.replaceChildren();
    };
    if (matchMedia('(prefers-reduced-motion: reduce)').matches || !name.hidden) wipe();
    else setTimeout(wipe, 300);
    save();
  });
  swap.addEventListener('click', () => {
    name.hidden = !name.hidden;
    svg.style.display = name.hidden ? '' : 'none';
    swap.textContent = name.hidden ? words.type : words.draw;
    save();
    if (!name.hidden) name.focus();
  });
  name.addEventListener('input', save);
  save();
}
},

/* Transfer */
'transfer': document => {
for (const root of document.querySelectorAll('.fms-transfer')) {
  const select = root.querySelector('select');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { find: 'Search', add: 'Move to the right', drop: 'Move to the left', none: 'Nothing here yet.', miss: 'No match.', on: n => `${n} checked` } : { find: 'Cari', add: 'Pindah ke kanan', drop: 'Pindah ke kiri', none: 'Belum ada isinya.', miss: 'Tidak ada yang cocok.', on: n => `${n} dicentang` };
  const marked = new Set(); // options that are checked but not moved yet
  const icon = path => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${path}"/></svg>`;
  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const side = (title, right) => {
    const count = make('span', { ariaLive: 'polite' });
    const find = make('input', { type: 'text', placeholder: words.find, ariaLabel: `${words.find}, ${title}`, autocomplete: 'off' });
    const list = make('ul');
    const part = { right, count, find, list, el: make('section', { ariaLabel: title }, make('header', {}, make('b', { textContent: title }), count), find, list) };
    find.addEventListener('input', () => draw());
    return part;
  };
  const [left, right] = [side(root.dataset.left, false), side(root.dataset.right, true)];
  const add = make('button', { type: 'button', ariaLabel: words.add, innerHTML: icon('M5 12h14M13 6l6 6-6 6') });
  const drop = make('button', { type: 'button', ariaLabel: words.drop, innerHTML: icon('M19 12H5M11 6l-6 6 6 6') });
  root.append(make('div', { className: 'fms-transfer-grid' }, left.el, make('nav', {}, add, drop), right.el));

  const rows = new Map([...select.options].map(option => {
    const check = make('input', { type: 'checkbox' });
    check.addEventListener('change', () => {
      if (check.checked) marked.add(option);
      else marked.delete(option);
      draw();
    });
    return [option, { check, row: make('li', {}, make('label', {}, check, option.text)) }];
  }));

  /* The native select stays the source: selected options live on the right. */
  function draw() {
    for (const part of [left, right]) {
      const mine = [...select.options].filter(option => option.selected === part.right);
      const q = part.find.value.trim().toLowerCase();
      const shown = mine.filter(option => option.text.toLowerCase().includes(q));
      const on = mine.filter(option => marked.has(option)).length;
      part.count.textContent = on ? words.on(on) : mine.length;
      part.list.replaceChildren(...(shown.length ? shown.map(option => rows.get(option).row) : [make('li', {}, make('p', { textContent: mine.length ? words.miss : words.none }))]));
    }
    add.disabled = ![...marked].some(option => !option.selected);
    drop.disabled = ![...marked].some(option => option.selected);
  }
  const move = toRight => {
    const moving = [...marked].filter(option => option.selected !== toRight);
    const from = new Map(moving.map(option => [option, rows.get(option).row.getBoundingClientRect()]));
    for (const option of moving) {
      option.selected = toRight;
      marked.delete(option);
      rows.get(option).check.checked = false;
    }
    draw();
    if (!matchMedia('(prefers-reduced-motion: reduce)').matches) {
      const lively = +getComputedStyle(root).getPropertyValue('--motion') > 0;
      const base = root.getBoundingClientRect();
      moving.forEach((option, i) => {
        const { row } = rows.get(option);
        const [a, b] = [from.get(option), row.getBoundingClientRect()];
        if (!lively) return row.animate([{ opacity: 0 }, { opacity: 1 }], 180);
        // A copy flies over both lists, because the lists themselves cut off what leaves them.
        const copy = Object.assign(row.cloneNode(true), { className: 'fms-transfer-copy', ariaHidden: true, inert: true });
        copy.style.cssText = `left: ${a.left - base.left}px; top: ${a.top - base.top}px; width: ${a.width}px`;
        root.append(copy);
        row.style.visibility = 'hidden';
        copy.animate([{ transform: 'none' }, { transform: `translate(${b.left - a.left}px, ${b.top - a.top}px)` }], { duration: 440, delay: i * 45, easing: 'cubic-bezier(.4, 1.2, .5, 1)', fill: 'both' }).onfinish = () => {
          copy.remove();
          row.style.visibility = '';
        };
      });
    }
    select.dispatchEvent(new Event('change', { bubbles: true }));
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: [...select.selectedOptions].map(option => option.value) }));
  };
  add.addEventListener('click', () => move(true));
  drop.addEventListener('click', () => move(false));
  draw();
}
},

/* Wizard */
'wizard': document => {
for (const form of document.querySelectorAll('.fms-wizard')) {
  const steps = [...form.querySelectorAll('fieldset')];
  const english = (form.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { back: 'Back', next: 'Continue', send: 'Save', sent: 'Saved', left: 'Fill this in first.' } : { back: 'Kembali', next: 'Lanjut', send: 'Simpan', sent: 'Tersimpan', left: 'Isi bagian ini dulu.' };
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const trail = make('ol', {}, ...steps.map(step => make('li', {}, make('button', { type: 'button', textContent: step.querySelector('legend').textContent }))));
  const view = make('div', { className: 'fms-wizard-view' });
  const back = make('button', { type: 'button', textContent: words.back });
  const next = make('button', { type: 'submit' });
  form.append(trail, view, make('nav', {}, back, next));
  view.append(...steps);
  let at = 0;
  let reached = 0; // how far the trail may jump

  const inputs = step => [...step.querySelectorAll('input, select, textarea')];
  const check = field => {
    const bad = !field.validity.valid;
    field.setAttribute('aria-invalid', bad);
    field.parentElement.querySelector('small')?.remove();
    if (bad) field.after(make('small', { textContent: field.dataset.error || words.left, role: 'alert' }));
    return !bad;
  };
  const review = step => {
    step.querySelector('dl')?.remove();
    step.append(make('dl', {}, ...steps.filter(other => other !== step).flatMap(inputs).map(field => make('div', {}, make('dt', { textContent: form.querySelector(`label[for="${field.id}"]`)?.textContent ?? field.name }), make('dd', { textContent: field.value || '\u2013' })))));
  };
  const show = (to, first) => {
    const dir = Math.sign(to - at);
    const from = view.offsetHeight;
    if ('review' in steps[to].dataset) review(steps[to]);
    steps.forEach((step, i) => (step.hidden = i !== to));
    at = to;
    reached = Math.max(reached, to);
    [...trail.children].forEach((li, i) => {
      const button = li.firstElementChild;
      button.style.setProperty('--done', i < at ? 1 : i === at ? 0.5 : 0);
      button.disabled = i > reached;
      if (i === at) button.setAttribute('aria-current', 'step');
      else button.removeAttribute('aria-current');
    });
    back.hidden = !at;
    next.textContent = at === steps.length - 1 ? words.send : words.next;
    if (first) return;
    if (!still) {
      const far = +getComputedStyle(form).getPropertyValue('--motion') > 0 ? 60 : 16;
      view.style.height = `${from}px`;
      void view.offsetHeight;
      view.style.height = `${steps[at].offsetHeight}px`;
      view.addEventListener('transitionend', () => (view.style.height = ''), { once: true });
      steps[at].animate([{ transform: `translateX(${dir * far}px)`, opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 320, easing: 'cubic-bezier(.2, .8, .3, 1)' });
    }
    (inputs(steps[at])[0] ?? next).focus({ preventScroll: true });
  };

  form.addEventListener('submit', event => {
    event.preventDefault();
    const wrong = inputs(steps[at]).filter(field => !check(field));
    if (wrong.length) return wrong[0].focus();
    if (at < steps.length - 1) return show(at + 1);
    form.classList.add('is-sent');
    next.textContent = words.sent;
    form.dispatchEvent(new CustomEvent('fms:send', { bubbles: true, detail: { data: new FormData(form), reset: () => form.classList.remove('is-sent') } }));
  });
  form.addEventListener('input', event => event.target.getAttribute('aria-invalid') === 'true' && check(event.target));
  back.addEventListener('click', () => show(at - 1));
  trail.addEventListener('click', event => {
    const i = [...trail.children].indexOf(event.target.closest('li'));
    if (i >= 0 && i !== at) show(i);
  });
  show(0, true);
}
},

/* Tabs */
'tabs': document => {
for (const tabs of document.querySelectorAll('.fms-tabs')) {
  const list = tabs.querySelector('[role="tablist"]');
  const items = [...list.children];
  const panel = tabs.querySelector('[role="tabpanel"]');
  const pages = [...panel.children];

  const place = tab => {
    list.style.setProperty('--left', `${tab.offsetLeft}px`);
    list.style.setProperty('--right', `${list.clientWidth - tab.offsetLeft - tab.offsetWidth}px`);
  };
  const select = next => {
    const from = items.findIndex(tab => tab.getAttribute('aria-selected') === 'true');
    const to = items.indexOf(next);
    if (from === to) return;
    const forward = to > from;
    list.style.setProperty('--trail', forward ? '.5s' : '.28s');
    list.style.setProperty('--lead', forward ? '.28s' : '.5s');
    panel.style.setProperty('--dir', forward ? 1 : -1);
    items.forEach((tab, i) => {
      tab.setAttribute('aria-selected', i === to);
      tab.tabIndex = i === to ? 0 : -1;
      pages[i].hidden = i !== to;
    });
    panel.setAttribute('aria-labelledby', next.id);
    place(next);
    tabs.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: to }));
  };

  list.addEventListener('click', event => {
    const tab = event.target.closest('[role="tab"]');
    if (tab) select(tab);
  });
  list.addEventListener('keydown', event => {
    const step = { ArrowRight: 1, ArrowLeft: -1 }[event.key];
    if (!step) return;
    const next = items[(items.indexOf(event.target) + step + items.length) % items.length];
    next.focus();
    select(next);
  });
  new ResizeObserver(() => place(items.find(tab => tab.getAttribute('aria-selected') === 'true'))).observe(list);
}
},

/* Navigasi bawah */
'bottom-nav': document => {
for (const nav of document.querySelectorAll('.fms-nav')) {
  nav.addEventListener('click', event => {
    const link = event.target.closest('a');
    if (!link) return;
    if (link.getAttribute('href') === '#') event.preventDefault();
    nav.querySelector('[aria-current]')?.removeAttribute('aria-current');
    link.setAttribute('aria-current', 'page');
  });
}
},

/* Langkah */
'steps': document => {
for (const steps of document.querySelectorAll('.fms-steps')) {
  const items = [...steps.querySelectorAll('li')];
  const [back, next] = steps.querySelectorAll('button');
  let at = Math.max(0, items.findIndex(item => item.hasAttribute('aria-current')));

  const draw = () => {
    items.forEach((item, i) => {
      const done = i < at || at === items.length - 1;
      item.classList.toggle('is-done', done);
      if (i === at && !done) item.setAttribute('aria-current', 'step');
      else item.removeAttribute('aria-current');
      const mark = item.querySelector('i');
      if (done && !mark.firstElementChild) mark.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5" pathLength="1" /></svg>';
      if (!done) mark.textContent = i + 1;
    });
    back.disabled = at === 0;
    next.disabled = at === items.length - 1;
  };
  steps.addEventListener('click', event => {
    const go = +event.target.closest('[data-go]')?.dataset.go;
    if (!go) return;
    at = Math.min(items.length - 1, Math.max(0, at + go));
    draw();
    steps.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: at }));
  });
  draw();
}
},

/* Paginasi */
'pagination': document => {
for (const nav of document.querySelectorAll('.fms-pages')) {
  const total = +nav.dataset.total;
  let page = +nav.dataset.page;
  const arrow = dir => `<button type="button" data-to="${page + dir}" aria-label="Halaman ${dir < 0 ? 'sebelumnya' : 'berikutnya'}" ${page + dir < 1 || page + dir > total ? 'disabled' : ''}><svg viewBox="0 0 24 24" aria-hidden="true"><path d="${dir < 0 ? 'm15 6-6 6 6 6' : 'm9 6 6 6-6 6'}" /></svg></button>`;

  // Always five slots, so the bar never changes width while paging.
  const slots = () => {
    if (total <= 5) return Array.from({ length: total }, (_, i) => i + 1);
    if (page < 4) return [1, 2, 3, 0, total];
    if (page > total - 3) return [1, 0, total - 2, total - 1, total];
    return [1, 0, page, 0, total];
  };
  const draw = () => {
    nav.innerHTML = arrow(-1) + slots().map(n => (n ? `<button type="button" data-to="${n}" aria-label="Halaman ${n}" ${n === page ? 'aria-current="page"' : ''}>${n}</button>` : '<span aria-hidden="true">&hellip;</span>')).join('') + arrow(1);
    nav.style.setProperty('--i', slots().indexOf(page) + 1); // slot 0 is the back arrow
  };
  nav.addEventListener('click', event => {
    const to = +event.target.closest('[data-to]')?.dataset.to;
    if (!to || to === page) return;
    page = to;
    draw();
    nav.classList.add('is-ready');
    nav.querySelector('[aria-current]').focus({ preventScroll: true });
    nav.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: page }));
  });
  draw();
}
},

/* Menu samping */
'sidebar': document => {
for (const side of document.querySelectorAll('.fms-side')) {
  const toggle = side.querySelector('.fms-side-toggle');
  const nav = side.querySelector('nav');
  const place = () => nav.style.setProperty('--y', `${nav.querySelector('[aria-current]').offsetTop}px`);

  toggle.addEventListener('click', () => {
    const small = side.classList.toggle('is-small');
    toggle.setAttribute('aria-expanded', !small);
    toggle.setAttribute('aria-label', small ? 'Lebarkan menu' : 'Ciutkan menu');
    // The label is invisible when small, so offer it as a native tooltip.
    for (const link of nav.children) link.title = small ? link.querySelector('span').textContent : '';
  });
  nav.addEventListener('click', event => {
    const link = event.target.closest('a');
    if (!link) return;
    if (link.getAttribute('href') === '#') event.preventDefault();
    nav.querySelector('[aria-current]').removeAttribute('aria-current');
    link.setAttribute('aria-current', 'page');
    place();
  });
  place();
}
},

/* App bar gulir */
'app-bar': document => {
for (const screen of document.querySelectorAll('.fms-screen')) {
  const update = () => screen.style.setProperty('--p', Math.min(1, screen.scrollTop / 68));
  screen.addEventListener('scroll', update, { passive: true });
  update();
}
},

/* Toast */
'toast': document => {
for (const stack of document.querySelectorAll('.fms-toasts')) {
  const order = () => [...stack.children].reverse().forEach((toast, n) => toast.style.setProperty('--n', n));
  const close = (toast, x = 0) => {
    if (toast.classList.contains('is-leaving')) return;
    toast.classList.add('is-leaving');
    toast.style.setProperty('--x', `${x}px`);
    setTimeout(() => {
      toast.remove();
      order();
    }, 250);
  };

  // stack.push({ text: 'Tersimpan', tone: 'success', action: 'Urungkan', onAction: () => {} })
  stack.push = ({ text, tone = 'success', action, onAction, life = 5000 }) => {
    const toast = Object.assign(document.createElement('div'), { className: 'fms-toast' });
    toast.style.setProperty('--c', tone === 'danger' ? 'var(--bad)' : 'var(--ok)');
    toast.style.setProperty('--life', `${life}ms`);
    toast.append(document.createElement('i'), Object.assign(document.createElement('span'), { textContent: text }));
    if (action) {
      const button = Object.assign(document.createElement('button'), { type: 'button', textContent: action });
      button.addEventListener('click', () => {
        onAction?.();
        close(toast);
      });
      toast.append(button);
    }
    // The shrinking line is the timer, so hovering pauses both.
    toast.addEventListener('animationend', event => event.animationName === 'fms-toast-time' && close(toast));

    let from = null;
    toast.addEventListener('pointerdown', event => {
      if (event.target.closest('button')) return;
      from = event.clientX;
      toast.setPointerCapture(event.pointerId);
      toast.classList.add('is-dragging');
    });
    toast.addEventListener('pointermove', event => from !== null && toast.style.setProperty('--x', `${event.clientX - from}px`));
    for (const type of ['pointerup', 'pointercancel']) toast.addEventListener(type, event => {
      if (from === null) return;
      const moved = event.clientX - from;
      from = null;
      toast.classList.remove('is-dragging');
      if (Math.abs(moved) > 80) close(toast, Math.sign(moved) * 420);
      else toast.style.setProperty('--x', '0px');
    });
    stack.append(toast);
    order();
    return toast;
  };

  for (const button of document.querySelectorAll('.fms-toast-demo button')) {
    button.addEventListener('click', () => stack.push({ ...button.dataset }));
  }
}
},

/* Dialog konfirmasi */
'dialog': document => {
for (const opener of document.querySelectorAll('.fms-dialog-open')) {
  const dialog = opener.nextElementSibling;

  opener.addEventListener('click', () => {
    dialog.returnValue = '';
    dialog.showModal();
    // Read layout sizes, not the animated ones, to find where the button sits.
    const from = opener.getBoundingClientRect();
    dialog.style.setProperty('--x', `${from.left + from.width / 2 - dialog.offsetLeft}px`);
    dialog.style.setProperty('--y', `${from.top + from.height / 2 - dialog.offsetTop}px`);
  });
  dialog.addEventListener('click', event => event.target === dialog && dialog.close('cancel'));
  dialog.addEventListener('close', () => {
    dialog.dispatchEvent(new CustomEvent('fms:answer', { bubbles: true, detail: dialog.returnValue || 'cancel' }));
  });
}
},

/* Bottom sheet */
'bottom-sheet': document => {
for (const opener of document.querySelectorAll('.fms-sheet-open')) {
  const sheet = opener.nextElementSibling;
  const grip = sheet.querySelector('.fms-sheet-grip');
  let from = null;
  let last = { y: 0, t: 0 };
  let speed = 0;

  opener.addEventListener('click', () => {
    sheet.style.setProperty('--drag', '0px');
    sheet.showModal();
  });
  sheet.addEventListener('click', event => {
    if (event.target === sheet && event.clientY < sheet.getBoundingClientRect().top) sheet.close();
    const item = event.target.closest('li button');
    if (!item) return;
    sheet.close();
    sheet.dispatchEvent(new CustomEvent('fms:pick', { bubbles: true, detail: item.textContent.trim() }));
  });

  grip.addEventListener('pointerdown', event => {
    from = event.clientY;
    last = { y: event.clientY, t: event.timeStamp };
    grip.setPointerCapture(event.pointerId);
    sheet.classList.add('is-dragging');
  });
  grip.addEventListener('pointermove', event => {
    if (from === null) return;
    const dy = event.clientY - from;
    speed = (event.clientY - last.y) / Math.max(1, event.timeStamp - last.t);
    last = { y: event.clientY, t: event.timeStamp };
    // Pulling up meets resistance, pulling down follows the finger.
    sheet.style.setProperty('--drag', `${dy < 0 ? -Math.sqrt(-dy) * 2 : dy}px`);
  });
  for (const type of ['pointerup', 'pointercancel']) grip.addEventListener(type, event => {
    if (from === null) return;
    const dy = event.clientY - from;
    from = null;
    sheet.classList.remove('is-dragging');
    if (dy > sheet.offsetHeight * 0.35 || (dy > 20 && speed > 0.6)) sheet.close();
    else sheet.style.setProperty('--drag', '0px');
  });
}
},

/* Banner pesan */
'alert': document => {
for (const alert of document.querySelectorAll('.fms-alert')) {
  alert.querySelector('button').addEventListener('click', () => {
    alert.classList.add('is-gone');
    alert.addEventListener('transitionend', event => {
      if (event.propertyName !== 'height') return;
      alert.dispatchEvent(new CustomEvent('fms:dismiss', { bubbles: true }));
      alert.remove();
    });
  });
}
},

/* Progres cincin */
'progress': document => {
for (const box of document.querySelectorAll('.fms-progress')) {
  const ring = box.querySelector('[role="progressbar"]');
  const percent = box.querySelector('b span');
  const note = box.querySelector('p');
  const total = +ring.getAttribute('aria-valuemax');
  let demo;

  // box.update(12) moves the ring to 12 of the total.
  box.update = value => {
    const p = Math.min(1, value / total);
    box.style.setProperty('--p', p);
    box.classList.toggle('is-done', p === 1);
    ring.setAttribute('aria-valuenow', value);
    percent.textContent = Math.round(p * 100);
    note.textContent = p === 1 ? 'Semua selesai' : `${value} dari ${total}`;
  };
  const run = () => {
    clearInterval(demo);
    let value = 0;
    box.update(0);
    demo = setInterval(() => {
      box.update(++value);
      if (value >= total) clearInterval(demo);
    }, 190);
  };
  box.querySelector('button').addEventListener('click', run);
  run();
}
},

/* Skeleton */
'skeleton': document => {
for (const card of document.querySelectorAll('.fms-skel')) {
  const text = card.querySelector('p');
  text.innerHTML = `<span>${text.innerHTML}</span>`; // one bar per line of text
  // Every bar shows its own slice of one gradient, so a single shine crosses the whole card.
  for (const bar of card.querySelectorAll('.fms-skel-face, b, small, p span')) {
    bar.style.setProperty('--x', `${-bar.offsetLeft}px`);
  }

  const load = () => {
    card.setAttribute('aria-busy', 'true');
    // Demo delay. Real one: set aria-busy to false once the data is in place.
    setTimeout(() => card.setAttribute('aria-busy', 'false'), 2400);
  };
  card.querySelector('button').addEventListener('click', load);
  load();
}
},

/* Loader */
'loader': document => {
// Five by five dots that spell F, M, S. One string per letter, row by row.
const LETTERS = ['11111 10000 11110 10000 10000', '10001 11011 10101 10001 10001', '01111 10000 01110 00001 11110'].map(rows => rows.replace(/ /g, ''));

for (const box of document.querySelectorAll('.fms-load-dots')) {
  for (let i = 0; i < 25; i++) {
    const dot = document.createElement('i');
    box.append(dot);
    const size = letter => ({ transform: `scale(${letter[i] === '1' ? 1 : 0.28})` });
    // Hold each letter, then travel to the next one.
    const frames = LETTERS.flatMap((letter, n) => [
      { ...size(letter), offset: n / 3 },
      { ...size(letter), offset: n / 3 + 0.2, easing: 'cubic-bezier(.5, 0, .2, 1)' },
    ]);
    dot.animate([...frames, { ...size(LETTERS[0]), offset: 1 }], { duration: 3300, iterations: Infinity, delay: ((i % 5) + Math.floor(i / 5)) * 24 });
  }
}
},

/* Tooltip */
'tooltip': document => {
for (const bar of document.querySelectorAll('.fms-tips')) {
  const tip = Object.assign(document.createElement('div'), { className: 'fms-tip', innerHTML: '<span></span>' });
  tip.setAttribute('aria-hidden', 'true'); // the buttons already carry the same label
  bar.append(tip);
  const text = tip.firstElementChild;
  let timer;

  const show = button => {
    clearTimeout(timer);
    text.textContent = button.dataset.tip;
    tip.style.setProperty('--w', `${text.offsetWidth + 28}px`);
    tip.style.setProperty('--x', `${button.offsetLeft + button.offsetWidth / 2}px`);
    void tip.offsetWidth; // appear in place, slide only when already open
    tip.classList.add('is-on');
  };
  const hide = () => (timer = setTimeout(() => tip.classList.remove('is-on'), 90));

  for (const button of bar.querySelectorAll('button')) {
    button.addEventListener('pointerenter', () => show(button));
    button.addEventListener('focus', () => show(button));
    button.addEventListener('pointerleave', hide);
    button.addEventListener('blur', hide);
  }
  bar.addEventListener('keydown', event => event.key === 'Escape' && hide());
}
},

/* Lonceng notifikasi */
'bell': document => {
for (const box of document.querySelectorAll('.fms-bell')) {
  const bell = box.querySelector('.fms-bell-main');
  const badge = box.querySelector('b');
  let unread = +badge.textContent;

  // box.notify(3) sets the unread count and rings when it went up.
  box.notify = next => {
    const more = next > unread;
    unread = next;
    if (unread) badge.textContent = unread > 99 ? '99+' : unread;
    box.classList.toggle('is-empty', !unread);
    bell.setAttribute('aria-label', unread ? `Notifikasi, ${unread} belum dibaca` : 'Notifikasi, semua sudah dibaca');
    if (!more) return;
    box.classList.remove('is-ringing');
    void box.offsetWidth;
    box.classList.add('is-ringing');
  };
  bell.addEventListener('click', () => box.notify(0));
  box.querySelector('.fms-bell-add')?.addEventListener('click', () => box.notify(unread + 1)); // demo button, optional
}
},

/* Tarik untuk segarkan */
'pull-refresh': document => {
const NEXT = [['Pisang goreng keju', 'Meja 7'], ['Kopi susu gula aren', 'Bawa pulang'], ['Teh melati', 'Meja 1']];

for (const box of document.querySelectorAll('.fms-pull')) {
  const grip = box.querySelector('header');
  const list = box.querySelector('ul');
  const TRIGGER = 74;
  let from = null;
  let y = 0;
  let turn = 0;
  const move = value => {
    y = value;
    box.classList.toggle('is-open', y > 0);
    box.style.setProperty('--y', `${y}px`);
    box.style.setProperty('--pull', y / TRIGGER);
  };

  const refresh = async () => {
    if (box.classList.contains('is-loading')) return;
    box.classList.add('is-loading');
    move(TRIGGER);
    // Demo data. Real one: listen to fms:refresh and call event.detail.until(promise).
    let job = new Promise(done => setTimeout(done, 1300)).then(() => {
      const [name, place] = NEXT[turn++ % NEXT.length];
      const row = Object.assign(document.createElement('li'), { className: 'is-new' });
      row.append(Object.assign(document.createElement('b'), { textContent: name }), Object.assign(document.createElement('span'), { textContent: place }));
      list.prepend(row);
      while (list.children.length > 4) list.lastElementChild.remove();
    });
    box.dispatchEvent(new CustomEvent('fms:refresh', { bubbles: true, detail: { until: promise => (job = promise) } }));
    await Promise.resolve(job).catch(() => {});
    box.classList.remove('is-loading');
    move(0);
  };

  grip.addEventListener('pointerdown', event => {
    if (event.target.closest('button') || box.classList.contains('is-loading')) return;
    from = event.clientY;
    grip.setPointerCapture(event.pointerId);
    box.classList.add('is-dragging');
  });
  grip.addEventListener('pointermove', event => {
    if (from !== null) move(130 * (1 - Math.exp(-Math.max(0, event.clientY - from) / 130)));
  });
  for (const type of ['pointerup', 'pointercancel']) grip.addEventListener(type, () => {
    if (from === null) return;
    from = null;
    box.classList.remove('is-dragging');
    if (y >= TRIGGER) refresh();
    else move(0);
  });
  grip.querySelector('button').addEventListener('click', refresh);
}
},

/* Kartu produk */
'card': document => {
const flat = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const card of document.querySelectorAll('.fms-card')) {
  const button = card.querySelector('button');
  const count = button.querySelector('b');
  let items = 0;

  card.addEventListener('pointermove', event => {
    if (flat || event.pointerType === 'touch') return;
    const box = card.getBoundingClientRect();
    const x = ((event.clientX - box.left) / box.width) * 2 - 1;
    const y = ((event.clientY - box.top) / box.height) * 2 - 1;
    card.classList.add('is-live');
    for (const [name, value] of [['--px', x], ['--py', y], ['--rx', `${y * -7}deg`], ['--ry', `${x * 9}deg`]]) card.style.setProperty(name, value);
  });
  card.addEventListener('pointerleave', () => {
    card.classList.remove('is-live');
    for (const name of ['--px', '--py', '--rx', '--ry']) card.style.removeProperty(name);
  });
  button.addEventListener('click', () => {
    count.textContent = ++items;
    button.classList.add('has-items');
    button.classList.remove('is-bumped');
    void button.offsetWidth;
    button.classList.add('is-bumped');
    button.setAttribute('aria-label', `Tambah kopi susu gula aren, sudah ${items}`);
    card.dispatchEvent(new CustomEvent('fms:add', { bubbles: true, detail: items }));
  });
}
},

/* Avatar bertumpuk */
'avatar-group': document => {
for (const crew of document.querySelectorAll('.fms-crew')) {
  const button = crew.querySelector('button');
  const more = button.textContent;
  button.addEventListener('click', () => {
    const open = crew.classList.toggle('is-open');
    button.setAttribute('aria-expanded', open);
    button.setAttribute('aria-label', open ? 'Ciutkan' : `${more}, tampilkan semua`);
    button.textContent = open ? '−' : more;
  });
}
},

/* Kartu statistik */
'stat': document => {
const money = new Intl.NumberFormat('id-ID');
const steady = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const stat of document.querySelectorAll('.fms-stat')) {
  const values = stat.dataset.values.split(',').map(Number); // thousands of rupiah
  const labels = stat.dataset.labels.split(',');
  const title = stat.querySelector('h3');
  const value = stat.querySelector('.fms-stat-value');
  const chart = stat.querySelector('.fms-stat-line');
  const dot = chart.querySelector('circle');
  const total = values.reduce((sum, n) => sum + n, 0);
  const name = title.textContent;
  let points = [];

  const write = n => (value.textContent = `Rp ${money.format(Math.round(n) * 1000)}`);
  const point = i => (dot.style.transform = `translate(${points[i][0]}px, ${points[i][1]}px)`);
  const draw = () => {
    const w = chart.clientWidth;
    const low = Math.min(...values) * 0.8;
    const high = Math.max(...values);
    points = values.map((n, i) => [(i / (values.length - 1)) * (w - 40) + 20, 84 - ((n - low) / (high - low)) * 68]);
    const line = points.map((p, i) => {
      if (!i) return `M${p}`;
      const mid = (points[i - 1][0] + p[0]) / 2;
      return `C${mid} ${points[i - 1][1]} ${mid} ${p[1]} ${p}`;
    }).join('');
    chart.querySelector('.fms-stat-stroke').setAttribute('d', line);
    chart.querySelector('.fms-stat-area').setAttribute('d', `${line}L${w} ${points.at(-1)[1]}V100H0V${points[0][1]}L${points[0]}`);
    point(values.length - 1);
  };

  // Point at the line to read one day; leave to see the total again.
  stat.addEventListener('pointermove', event => {
    const x = event.clientX - chart.getBoundingClientRect().left;
    const i = points.reduce((best, p, n) => (Math.abs(p[0] - x) < Math.abs(points[best][0] - x) ? n : best), 0);
    point(i);
    write(values[i]);
    title.textContent = labels[i];
  });
  stat.addEventListener('pointerleave', () => {
    point(values.length - 1);
    write(total);
    title.textContent = name;
  });

  if (steady || !+getComputedStyle(stat).getPropertyValue('--motion')) write(total);
  else {
    const start = performance.now();
    const tick = now => {
      const t = Math.min(1, (now - start) / 1100);
      if (title.textContent === name) write(total * (1 - (1 - t) ** 4));
      if (t < 1) requestAnimationFrame(tick);
    };
    requestAnimationFrame(tick);
  }
  new ResizeObserver(draw).observe(chart);
}
},

/* Grafik batang */
'bar-chart': document => {
const DAYS = { Sen: 'Senin', Sel: 'Selasa', Rab: 'Rabu', Kam: 'Kamis', Jum: 'Jumat', Sab: 'Sabtu', Min: 'Minggu' };

for (const chart of document.querySelectorAll('.fms-bars')) {
  const plot = chart.querySelector('.fms-bars-plot');
  const readout = chart.querySelector('b');
  const swap = chart.querySelector('figcaption button');
  const labels = plot.dataset.labels.split(',');
  const { prefix = '', unit = 'pesanan' } = plot.dataset; // for money: data-prefix="Rp " data-unit=""
  const write = n => prefix + n.toLocaleString('id-ID');
  const sets = { now: plot.dataset.now.split(',').map(Number), before: plot.dataset.before.split(',').map(Number) };
  const top = Math.max(...sets.now, ...sets.before) * 1.04; // same scale for both weeks
  let set = 'now';
  let picked = sets.now.indexOf(Math.max(...sets.now));

  plot.innerHTML = labels.map((day, i) => `<button type="button" style="--i: ${i}"><i></i><span>${day}</span></button>`).join('');
  const bars = [...plot.children];
  const draw = () => {
    bars.forEach((bar, i) => {
      bar.style.setProperty('--v', sets[set][i] / top);
      bar.setAttribute('aria-pressed', i === picked);
      bar.setAttribute('aria-label', `${labels[i]}, ${write(sets[set][i])} ${unit}`.trim());
    });
    readout.textContent = `${write(sets[set][picked])} di hari ${DAYS[labels[picked]]}`;
  };
  bars.forEach((bar, i) => {
    const pick = () => {
      picked = i;
      draw();
    };
    bar.addEventListener('click', pick);
    bar.addEventListener('pointerenter', event => event.pointerType === 'mouse' && pick());
  });
  swap.addEventListener('click', () => {
    set = set === 'now' ? 'before' : 'now';
    swap.setAttribute('aria-pressed', set === 'before');
    draw();
  });
  draw();
}
},

/* Tabel urut */
'table': document => {
const quiet = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const table of document.querySelectorAll('.fms-table')) {
  const heads = [...table.querySelectorAll('th')];
  const body = table.querySelector('tbody');
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(table).getPropertyValue('--motion') > 0;

  const sort = column => {
    const head = heads[column];
    const down = head.getAttribute('aria-sort') === 'ascending';
    for (const th of heads) th.setAttribute('aria-sort', th === head ? (down ? 'descending' : 'ascending') : 'none');
    const key = row => row.cells[column].dataset.v ?? row.cells[column].textContent;
    const rows = [...body.rows];
    const before = new Map(rows.map(row => [row, row.offsetTop]));
    rows.sort((a, b) => key(a).localeCompare(key(b), 'id', { numeric: true }) * (down ? -1 : 1));
    body.append(...rows);
    if (quiet) return;
    // Slide every row from its old place to its new one.
    for (const row of rows) {
      const moved = before.get(row) - row.offsetTop;
      if (!moved) continue;
      row.style.zIndex = moved > 0 ? 1 : 0;
      row.animate([{ transform: `translateY(${moved}px)` }, { transform: 'none' }], { duration: lively() ? 420 : 180, easing: lively() ? 'cubic-bezier(.3, 1.2, .4, 1)' : 'ease-out' });
    }
  };
  heads.forEach((head, i) => head.querySelector('button').addEventListener('click', () => sort(i)));
}
},

/* Daftar geser */
'swipe-list': document => {
for (const list of document.querySelectorAll('.fms-swipe-list')) {
  const OPEN = -164;
  const set = (row, x) => {
    row.style.setProperty('--x', `${x}px`);
    row.classList.toggle('is-moved', x !== 0);
  };
  const remove = (row, action) => {
    set(row, -row.offsetWidth);
    setTimeout(() => row.classList.add('is-gone'), 160);
    setTimeout(() => {
      list.dispatchEvent(new CustomEvent('fms:action', { bubbles: true, detail: { action, title: row.querySelector('b').textContent } }));
      row.remove();
    }, 460);
  };

  for (const row of list.children) {
    const face = row.querySelector('.fms-swipe-row');
    let from = null;
    let start = 0;
    let x = 0;

    face.addEventListener('pointerdown', event => {
      from = event.clientX;
      start = x;
      for (const other of list.children) if (other !== row) set(other, 0);
    });
    face.addEventListener('pointermove', event => {
      if (from === null) return;
      const moved = event.clientX - from;
      if (!row.classList.contains('is-dragging')) {
        if (Math.abs(moved) < 6) return;
        face.setPointerCapture(event.pointerId);
        row.classList.add('is-dragging');
      }
      x = Math.min(0, start + moved);
      set(row, x);
    });
    for (const type of ['pointerup', 'pointercancel']) face.addEventListener(type, () => {
      if (from === null) return;
      from = null;
      row.classList.remove('is-dragging');
      // A long swipe deletes right away, a short one parks on the buttons.
      if (x < -row.offsetWidth * 0.62) return remove(row, 'delete');
      x = x < OPEN / 2 ? OPEN : 0;
      set(row, x);
    });
    row.addEventListener('click', event => {
      const action = event.target.closest('[data-do]')?.dataset.do;
      if (action) remove(row, action);
    });
  }
}
},

/* Carousel */
'carousel': document => {
for (const box of document.querySelectorAll('.fms-slides')) {
  const track = box.querySelector('.fms-slides-track');
  const slides = [...track.children];
  const dots = box.querySelector('.fms-slides-nav div');
  const [back, next] = box.querySelectorAll('.fms-slides-nav button');
  dots.append(...slides.map(() => document.createElement('span')));

  const step = () => slides[1].offsetLeft - slides[0].offsetLeft;
  const update = () => {
    const at = track.scrollLeft / step();
    slides.forEach((slide, i) => {
      const away = Math.max(-1, Math.min(1, i - at));
      slide.style.setProperty('--s', away);
      dots.children[i].style.setProperty('--on', 1 - Math.abs(away));
    });
  };
  const go = dir => {
    const at = Math.round(track.scrollLeft / step());
    const smooth = !matchMedia('(prefers-reduced-motion: reduce)').matches;
    track.scrollTo({ left: ((at + dir + slides.length) % slides.length) * step(), behavior: smooth ? 'smooth' : 'auto' });
  };
  track.addEventListener('scroll', update, { passive: true });
  back.addEventListener('click', () => go(-1));
  next.addEventListener('click', () => go(1));
  update();
}
},

/* Tumpukan kartu */
'card-stack': document => {
for (const stack of document.querySelectorAll('.fms-stack')) {
  const pile = stack.querySelector('.fms-stack-cards');
  const order = () => [...pile.children].forEach((card, n) => card.style.setProperty('--n', Math.min(n, 3)));

  const lean = (card, x) => {
    const yes = x > 0;
    card.dataset.word = yes ? 'Setuju' : 'Tolak';
    for (const [name, value] of [['--x', `${x}px`], ['--turn', `${x / 16}deg`], ['--o', Math.min(1, Math.abs(x) / 70)], ['--c', yes ? 'var(--ok)' : 'var(--bad)']]) card.style.setProperty(name, value);
  };
  const answer = (card, dir) => {
    card.classList.add('is-thrown');
    lean(card, dir * 420);
    stack.dispatchEvent(new CustomEvent('fms:answer', { bubbles: true, detail: { approved: dir > 0, title: card.querySelector('h3').textContent } }));
    setTimeout(() => {
      // Demo: the card returns to the bottom. Real one: card.remove().
      card.classList.remove('is-thrown');
      card.classList.add('is-dragging');
      lean(card, 0);
      pile.append(card);
      order();
      void card.offsetWidth;
      card.classList.remove('is-dragging');
    }, 300);
    [...pile.children].slice(1).forEach((other, n) => other.style.setProperty('--n', Math.min(n, 3)));
  };

  for (const card of pile.children) {
    let from = null;
    let x = 0;
    card.addEventListener('pointerdown', event => {
      if (card !== pile.firstElementChild || card.classList.contains('is-thrown')) return;
      from = event.clientX;
      card.setPointerCapture(event.pointerId);
      card.classList.add('is-dragging');
    });
    card.addEventListener('pointermove', event => {
      if (from === null) return;
      x = event.clientX - from;
      lean(card, x);
    });
    for (const type of ['pointerup', 'pointercancel']) card.addEventListener(type, () => {
      if (from === null) return;
      from = null;
      card.classList.remove('is-dragging');
      if (Math.abs(x) > 90) answer(card, Math.sign(x));
      else lean(card, 0);
      x = 0;
    });
  }
  stack.addEventListener('click', event => {
    const dir = +event.target.closest('[data-go]')?.dataset.go;
    const card = pile.firstElementChild;
    if (dir && !card.classList.contains('is-thrown')) answer(card, dir);
  });
  order();
}
},

/* Struk kasir */
'receipt': document => {
for (const receipt of document.querySelectorAll('.fms-receipt')) {
  const button = receipt.querySelector('button');
  const slot = receipt.querySelector('.fms-paper-slot');
  const paper = receipt.querySelector('.fms-paper');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(receipt).getPropertyValue('--motion') > 0;

  const print = async () => {
    button.disabled = true;
    receipt.dispatchEvent(new CustomEvent('fms:print', { bubbles: true }));
    if (!still) {
      const lines = 13;
      const pace = lively() ? 1 : 0.45;
      // Tear the old one off first.
      slot.classList.add('is-free');
      await paper.animate([{ transform: 'none' }, { transform: `translateY(16px) rotate(${pace === 1 ? 3 : 0}deg)`, offset: 0.25 }, { transform: `translateY(260px) rotate(${pace === 1 ? 13 : 0}deg)`, opacity: 0 }], { duration: 620 * pace, easing: 'cubic-bezier(.5, 0, .9, .5)' }).finished;
      slot.classList.remove('is-free');
      receipt.classList.add('is-printing');
      // Line by line, the way thermal printers feed paper.
      const frames = Array.from({ length: lines + 1 }, (_, i) => ({ transform: `translateY(${-100 + (i / lines) * 100}%)`, easing: 'cubic-bezier(.2, 0, 0, 1)' }));
      await paper.animate(frames, { duration: 1900 * pace }).finished;
      receipt.classList.remove('is-printing');
    }
    button.disabled = false;
  };
  button.addEventListener('click', print);
}
},

/* Kupon */
'voucher': document => {
for (const voucher of document.querySelectorAll('.fms-voucher')) {
  const stub = voucher.querySelector('.fms-voucher-stub');
  const label = stub.querySelector('span');
  stub.addEventListener('click', () => {
    const used = voucher.classList.toggle('is-used');
    label.textContent = used ? 'Terpakai' : 'Pakai';
    stub.setAttribute('aria-pressed', used);
    voucher.dispatchEvent(new CustomEvent('fms:use', { bubbles: true, detail: used }));
  });
}
},

/* Hitung mundur */
'countdown': document => {
for (const clock of document.querySelectorAll('.fms-flip')) {
  const end = Date.now() + clock.dataset.seconds * 1000;
  const half = (side, text, flap) => Object.assign(document.createElement('i'), { className: `fms-flip-${side}${flap ? ' is-flap' : ''}`, textContent: text });

  const show = (panel, text) => {
    const old = panel.dataset.value;
    if (old === text) return;
    panel.dataset.value = text;
    if (old === undefined) return panel.replaceChildren(half('top', text), half('low', text));
    const flap = half('low', text, true);
    panel.replaceChildren(half('top', text), half('low', old), half('top', old, true), flap);
    flap.addEventListener('animationend', () => panel.replaceChildren(half('top', text), half('low', text)));
  };
  const tick = () => {
    const left = Math.max(0, Math.round((end - Date.now()) / 1000));
    const parts = { h: Math.floor(left / 3600), m: Math.floor(left / 60) % 60, s: left % 60 };
    for (const [unit, value] of Object.entries(parts)) show(clock.querySelector(`[data-unit="${unit}"] p`), String(value).padStart(2, '0'));
    if (left) return;
    clearInterval(timer);
    clock.classList.add('is-over');
    clock.dispatchEvent(new CustomEvent('fms:end', { bubbles: true }));
  };
  const timer = setInterval(() => (clock.isConnected ? tick() : clearInterval(timer)), 1000);
  tick();
}
},

/* Layar masuk */
'screen-login': document => {
for (const login of document.querySelectorAll('.fms-login')) {
  const [ask, check, done] = login.querySelectorAll('form');
  const phone = ask.querySelector('input');
  const code = check.querySelector('input');
  const note = check.querySelector('small');
  const hint = note.textContent;

  const go = step => {
    login.dataset.step = step;
    [ask, check, done].forEach((form, i) => (form.inert = i !== step));
    // Focus moves with the panel, without scrolling the page to it.
    const target = [phone, code, done.querySelector('button')][step];
    if (step || login.contains(login.getRootNode().activeElement)) target.focus({ preventScroll: true });
  };
  const wrong = message => {
    const field = code.parentElement;
    field.classList.remove('is-wrong');
    void field.offsetWidth;
    field.classList.add('is-wrong');
    note.textContent = message;
    code.value = '';
  };

  phone.addEventListener('input', () => {
    const digits = phone.value.replace(/\D/g, '').replace(/^(62|0)/, '').slice(0, 11);
    phone.value = digits.replace(/^(\d{3})(\d{0,4})(\d*)$/, (_, a, b, c) => [a, b, c].filter(Boolean).join(' '));
  });
  ask.addEventListener('submit', event => {
    event.preventDefault();
    check.querySelector('[data-phone]').textContent = `+62 ${phone.value}`;
    note.textContent = hint;
    go(1);
  });
  code.addEventListener('input', () => {
    code.value = code.value.replace(/\D/g, '');
    if (code.value.length < 6) return;
    // Demo check. Real one: ask your server, then call go(2) or wrong('...').
    if (code.value === '482913') go(2);
    else wrong('Kode salah. Periksa SMS terakhir.');
  });
  check.addEventListener('submit', event => event.preventDefault());
  check.querySelector('[data-back]').addEventListener('click', () => {
    code.value = '';
    code.parentElement.classList.remove('is-wrong');
    go(0);
  });
  done.querySelector('[data-restart]').addEventListener('click', () => {
    login.dispatchEvent(new CustomEvent('fms:done', { bubbles: true }));
    phone.value = code.value = '';
    go(0);
  });
}
},

/* Layar kasir */
'screen-pos': document => {
const idr = new Intl.NumberFormat('id-ID');

for (const pos of document.querySelectorAll('.fms-pos')) {
  const menu = pos.querySelector('.fms-pos-menu');
  const note = pos.querySelector('.fms-pos-sum small');
  const sum = pos.querySelector('strong');
  const pay = pos.querySelector('.fms-pos-pay');
  const done = pos.querySelector('.fms-pos-done');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const cart = new Map();
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(pos).getPropertyValue('--motion') > 0;

  const total = () => [...cart].reduce((all, [item, count]) => all + item.dataset.price * count, 0);
  const draw = () => {
    const count = [...cart.values()].reduce((all, n) => all + n, 0);
    note.textContent = count ? `${count} barang` : 'Belum ada barang';
    sum.textContent = `Rp ${idr.format(total())}`;
    pay.disabled = !count;
    sum.classList.remove('is-bumped');
    void sum.offsetWidth;
    if (count) sum.classList.add('is-bumped');
  };
  const fly = item => {
    if (still || !lively()) return;
    const base = pos.getBoundingClientRect();
    const a = item.getBoundingClientRect();
    const b = sum.getBoundingClientRect();
    const dot = Object.assign(document.createElement('i'), { className: 'fms-pos-dot' });
    pos.append(dot);
    const from = [a.left + a.width / 2 - base.left - 9, a.top + a.height / 2 - base.top - 9];
    const to = [b.left - base.left + 20, b.top - base.top + 6];
    dot.animate([{ transform: `translate(${from[0]}px, ${from[1]}px)` }, { transform: `translate(${(from[0] + to[0]) / 2}px, ${from[1] - 50}px)`, offset: 0.4, easing: 'ease-in' }, { transform: `translate(${to[0]}px, ${to[1]}px) scale(.3)` }], { duration: 480, easing: 'ease-out' }).onfinish = () => dot.remove();
  };

  menu.addEventListener('click', event => {
    const item = event.target.closest('button');
    if (!item) return;
    const count = (cart.get(item) || 0) + 1;
    cart.set(item, count);
    item.classList.add('has-items');
    item.querySelector('i')?.remove();
    item.append(Object.assign(document.createElement('i'), { textContent: count }));
    fly(item);
    draw();
  });
  pay.addEventListener('click', () => {
    done.querySelector('p').textContent = `${sum.textContent}, ${note.textContent}`;
    pos.classList.add('is-paid');
    done.inert = false;
    done.querySelector('button').focus({ preventScroll: true });
    pos.dispatchEvent(new CustomEvent('fms:paid', { bubbles: true, detail: { total: total(), items: [...cart].map(([item, count]) => ({ name: item.querySelector('b').textContent, count })) } }));
  });
  done.querySelector('button').addEventListener('click', () => {
    cart.clear();
    for (const item of menu.children) {
      item.classList.remove('has-items');
      item.querySelector('i')?.remove();
    }
    pos.classList.remove('is-paid');
    done.inert = true;
    draw();
  });
}
},

/* Layar persetujuan */
'screen-approval': document => {
for (const sign of document.querySelectorAll('.fms-sign')) {
  const pad = sign.querySelector('.fms-sign-pad');
  const [paper, board] = sign.querySelectorAll('canvas');
  const pen = board.getContext('2d');
  const clear = sign.querySelector('[data-clear]');
  const no = sign.querySelector('[data-no]');
  const yes = sign.querySelector('[data-yes]');
  const stamp = sign.querySelector('.fms-sign-stamp');
  const status = sign.querySelector('.fms-sign-status');
  let last = null;
  let length = 0;
  let ink = null; // box around the strokes: left, top, right, bottom

  const size = canvas => {
    const scale = devicePixelRatio || 1;
    canvas.width = canvas.clientWidth * scale;
    canvas.height = canvas.clientHeight * scale;
    canvas.getContext('2d').scale(scale, scale);
  };
  const wipe = () => {
    size(board);
    size(paper);
    length = 0;
    ink = [Infinity, Infinity, -Infinity, -Infinity];
    pad.classList.remove('has-ink');
    clear.hidden = true;
    yes.disabled = true;
  };
  const at = event => {
    const box = board.getBoundingClientRect();
    return { x: event.clientX - box.left, y: event.clientY - box.top, w: 3.4 };
  };

  board.addEventListener('pointerdown', event => {
    event.preventDefault();
    board.setPointerCapture(event.pointerId);
    last = at(event);
    pen.strokeStyle = getComputedStyle(sign).color;
    pen.lineCap = 'round';
    pad.classList.add('has-ink');
    clear.hidden = false;
  });
  board.addEventListener('pointermove', event => {
    if (!last) return;
    for (const step of event.getCoalescedEvents?.() ?? [event]) {
      const next = at(step);
      const moved = Math.hypot(next.x - last.x, next.y - last.y);
      // Fast strokes get thinner, like a real pen.
      next.w = last.w + (Math.max(1.6, 4.6 - moved * 0.22) - last.w) * 0.35;
      pen.lineWidth = next.w;
      pen.beginPath();
      pen.moveTo(last.x, last.y);
      pen.lineTo(next.x, next.y);
      pen.stroke();
      length += moved;
      ink = [Math.min(ink[0], next.x), Math.min(ink[1], next.y), Math.max(ink[2], next.x), Math.max(ink[3], next.y)];
      last = next;
    }
    yes.disabled = length < 60;
  });
  for (const type of ['pointerup', 'pointercancel']) board.addEventListener(type, () => (last = null));
  clear.addEventListener('click', wipe);

  const close = answer => {
    sign.dataset.answer = answer;
    stamp.textContent = answer === 'yes' ? 'Disetujui' : 'Ditolak';
    status.textContent = `Dokumen ${stamp.textContent.toLowerCase()}`;
    if (answer === 'yes') {
      // Cut out only the strokes and fit them on the signature line.
      const scale = board.width / board.clientWidth;
      const [x, y, w, h] = [ink[0] - 6, ink[1] - 6, ink[2] - ink[0] + 12, ink[3] - ink[1] + 12];
      const fit = Math.min(1, paper.clientWidth / w, paper.clientHeight / h);
      paper.getContext('2d').drawImage(board, x * scale, y * scale, w * scale, h * scale, 0, paper.clientHeight - h * fit, w * fit, h * fit);
    }
    sign.classList.add('is-closed');
    no.textContent = 'Ulangi';
    yes.disabled = true;
    yes.textContent = stamp.textContent;
    sign.dispatchEvent(new CustomEvent('fms:answer', { bubbles: true, detail: { approved: answer === 'yes', image: answer === 'yes' ? board.toDataURL() : null } }));
  };
  yes.addEventListener('click', () => close('yes'));
  no.addEventListener('click', () => {
    if (!sign.classList.contains('is-closed')) return close('no');
    sign.classList.remove('is-closed');
    delete sign.dataset.answer;
    no.textContent = 'Tolak';
    yes.textContent = 'Setujui';
    status.textContent = '';
  });
  // A canvas loses its drawing when resized, so start over with a clean pad.
  new ResizeObserver(() => sign.classList.contains('is-closed') || wipe()).observe(board);
}
},
};

/* Component scripts only touch document. This stand-in keeps them inside root and skips elements they already have. */
const seen = {};
const scope = (id, root) => ({
  createElement: tag => document.createElement(tag),
  querySelectorAll(selector) {
    const done = (seen[id + selector] ??= new WeakSet());
    const found = [...(root.matches?.(selector) ? [root] : []), ...root.querySelectorAll(selector)].filter(el => !done.has(el));
    for (const el of found) done.add(el);
    return found;
  },
});

window.FMS = {
  mount(root = document) {
    for (const [id, start] of Object.entries(parts)) {
      try {
        start(scope(id, root));
      } catch (error) {
        console.error(`FMS ${id}:`, error); // one broken markup must not stop the others
      }
    }
  },
};
FMS.mount();
})();
