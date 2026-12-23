/*! FMS Design System v1.0.0 | MIT License | (c) 2026 FMS Projects */

/* Button */
(() => {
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
})();

/* Tombol proses */
(() => {
const wait = ms => new Promise(done => setTimeout(done, ms));

for (const button of document.querySelectorAll('.fms-async')) {
  const label = button.querySelector('.fms-async-label');
  const idle = label.textContent;

  button.addEventListener('click', async () => {
    if (button.dataset.state) return;
    // Demo job. Real one: button.addEventListener('fms:run', e => e.detail.until(fetch(...)))
    let job = wait(1400);
    button.dispatchEvent(new CustomEvent('fms:run', { bubbles: true, detail: { until: promise => (job = promise) } }));
    button.dataset.state = 'busy';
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
    delete button.dataset.state;
    label.textContent = idle;
  });
}
})();

/* Tahan untuk hapus */
(() => {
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
})();

/* Geser untuk bayar */
(() => {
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
})();

/* Tombol suka */
(() => {
const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const button of document.querySelectorAll('.fms-like')) {
  const heart = button.querySelector('.fms-like-heart');
  const count = button.querySelector('.fms-like-count');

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
    const timing = { duration: 320, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    next.animate([{ transform: `translateY(${dir * 100}%)` }, { transform: 'none' }], timing);
    old.animate([{ transform: 'none' }, { transform: `translateY(${dir * -100}%)` }], timing).onfinish = () => old.remove();
  };

  button.addEventListener('click', () => {
    const on = button.getAttribute('aria-pressed') !== 'true';
    button.setAttribute('aria-pressed', on);
    roll(+count.lastElementChild.textContent + (on ? 1 : -1), on ? 1 : -1);
    if (on && !calm) burst();
    button.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: on }));
  });
}
})();

/* Menu FAB */
(() => {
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
})();

/* Kontrol segmen */
(() => {
for (const group of document.querySelectorAll('.fms-segment')) {
  const items = [...group.querySelectorAll('[role="radio"]')];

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
  new ResizeObserver(() => place(items.find(item => item.getAttribute('aria-checked') === 'true'))).observe(group);
}
})();

/* Salin kode */
(() => {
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
})();

/* Input teks */
(() => {
for (const field of document.querySelectorAll('.fms-field')) {
  const input = field.querySelector('input');
  const note = field.querySelector('p');
  const help = note.textContent;

  const check = () => {
    const bad = !input.validity.valid && input.value !== '';
    field.classList.toggle('is-error', bad);
    input.setAttribute('aria-invalid', bad);
    note.textContent = bad ? note.dataset.error : help;
  };

  field.addEventListener('pointerdown', event => {
    const box = input.getBoundingClientRect();
    input.style.setProperty('--x', `${((event.clientX - box.left) / box.width) * 100}%`);
  });
  input.addEventListener('blur', check);
  // Clear the error as soon as the value becomes valid, not on every key.
  input.addEventListener('input', () => input.validity.valid && check());
}
})();

/* Area teks */
(() => {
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
})();

/* Kata sandi */
(() => {
const LEVELS = ['Minimal 8 karakter.', 'Lemah. Tambah panjangnya.', 'Sedang. Campur huruf dan angka.', 'Kuat.', 'Sangat kuat.'];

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
})();

/* Input OTP */
(() => {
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
})();

/* Input Rupiah */
(() => {
const rupiah = new Intl.NumberFormat('id-ID');

for (const field of document.querySelectorAll('.fms-rupiah')) {
  const input = field.querySelector('input');
  const box = field.querySelector('.fms-rupiah-box');
  const MAX = 999999999;

  const read = () => +input.value.replace(/\D/g, '').slice(0, 9);
  const write = value => {
    // Keep the caret next to the same digit while the dots move around it.
    const tail = input.value.slice(input.selectionEnd ?? input.value.length).replace(/\D/g, '').length;
    input.value = value ? rupiah.format(value) : '';
    let caret = input.value.length;
    for (let seen = 0; caret > 0 && seen < tail; caret--) if (/\d/.test(input.value[caret - 1])) seen++;
    if (input.matches(':focus')) input.setSelectionRange(caret, caret);
    field.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value }));
  };
  const bump = () => {
    input.classList.remove('is-bumped');
    void input.offsetWidth;
    input.classList.add('is-bumped');
  };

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
})();

/* Checklist */
(() => {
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
})();

/* Kartu pilihan */
(() => {
for (const group of document.querySelectorAll('.fms-plans')) {
  const marker = Object.assign(document.createElement('i'), { className: 'fms-plans-marker' });
  group.append(marker);

  const place = () => {
    const card = group.querySelector('input:checked')?.closest('label');
    if (!card) return;
    group.style.setProperty('--y', `${card.offsetTop}px`);
    group.style.setProperty('--h', `${card.offsetHeight}px`);
  };
  group.addEventListener('change', () => {
    group.classList.add('is-ready');
    place();
    group.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: group.querySelector('input:checked').value }));
  });
  new ResizeObserver(place).observe(group);
}
})();

/* Slider */
(() => {
for (const slider of document.querySelectorAll('.fms-slider')) {
  const input = slider.querySelector('input');
  const bubble = slider.querySelector('output');
  let last = +input.value;
  let rest;

  const update = () => {
    const value = +input.value;
    slider.style.setProperty('--p', (value - input.min) / (input.max - input.min));
    bubble.textContent = `${value} ${slider.dataset.unit}`;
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
})();

/* Stepper jumlah */
(() => {
const still = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const box of document.querySelectorAll('.fms-count')) {
  const output = box.querySelector('output');
  const [less, more] = box.querySelectorAll('button');
  const min = +box.dataset.min;
  const max = +box.dataset.max;
  let value = +output.textContent;
  let timer;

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
    const timing = { duration: 260, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    if (still) old.remove();
    else {
      digit.animate([{ transform: `translateY(${dir * 100}%)` }, { transform: 'none' }], timing);
      old.animate([{ transform: 'none' }, { transform: `translateY(${dir * -100}%)` }], timing).onfinish = () => old.remove();
    }
    less.setAttribute('aria-disabled', value === min);
    more.setAttribute('aria-disabled', value === max);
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
})();

/* Rating bintang */
(() => {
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
})();

/* Dropdown */
(() => {
for (const select of document.querySelectorAll('.fms-select')) {
  const button = select.querySelector('button');
  const value = select.querySelector('b');
  const options = [...select.querySelectorAll('[role="option"]')];
  let active = options.findIndex(option => option.getAttribute('aria-selected') === 'true');

  const highlight = index => {
    active = (index + options.length) % options.length;
    options.forEach((option, i) => option.classList.toggle('is-active', i === active));
    button.setAttribute('aria-activedescendant', options[active].id);
  };
  const toggle = open => {
    select.classList.toggle('is-open', open);
    button.setAttribute('aria-expanded', open);
    if (open) highlight(options.findIndex(option => option.getAttribute('aria-selected') === 'true'));
    else button.removeAttribute('aria-activedescendant');
  };
  const pick = index => {
    options.forEach((option, i) => option.setAttribute('aria-selected', i === index));
    value.textContent = options[index].textContent;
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
    if (open && (event.key === 'Enter' || event.key === ' ')) {
      event.preventDefault();
      pick(active);
    }
  });
  addEventListener('pointerdown', event => event.composedPath().includes(select) || toggle(false));
}
})();

/* Chip filter */
(() => {
for (const group of document.querySelectorAll('.fms-chips')) {
  const chips = [...group.querySelectorAll('button')];
  for (const chip of chips) chip.insertAdjacentHTML('afterbegin', '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5" pathLength="1" /></svg>');

  group.addEventListener('click', event => {
    const chip = event.target.closest('button');
    if (!chip) return;
    chip.setAttribute('aria-pressed', chip.getAttribute('aria-pressed') !== 'true');
    const detail = chips.filter(item => item.getAttribute('aria-pressed') === 'true').map(item => item.textContent.trim());
    group.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail }));
  });
}
})();

/* Pencarian */
(() => {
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
})();

/* Kalender */
(() => {
const title = new Intl.DateTimeFormat('id-ID', { month: 'long', year: 'numeric' });
const spoken = new Intl.DateTimeFormat('id-ID', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
const slow = !matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const picker of document.querySelectorAll('.fms-date')) {
  const heading = picker.querySelector('h3');
  const view = picker.querySelector('.fms-date-view');
  const today = new Date();
  let selected = today.toDateString();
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
    const timing = { duration: 340, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    next.animate([{ transform: `translateX(${dir * 100}%)` }, { transform: 'none' }], timing);
    old.animate([{ transform: 'none' }, { transform: `translateX(${dir * -100}%)`, opacity: 0 }], timing).onfinish = () => old.remove();
  };

  picker.addEventListener('click', event => {
    const button = event.target.closest('button');
    if (button?.dataset.move) return move(+button.dataset.move);
    if (!button?.dataset.date) return;
    selected = button.dataset.date;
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
})();

/* Unggah berkas */
(() => {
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
})();

/* Tabs */
(() => {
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
})();

/* Navigasi bawah */
(() => {
for (const nav of document.querySelectorAll('.fms-nav')) {
  nav.addEventListener('click', event => {
    const link = event.target.closest('a');
    if (!link) return;
    if (link.getAttribute('href') === '#') event.preventDefault();
    nav.querySelector('[aria-current]')?.removeAttribute('aria-current');
    link.setAttribute('aria-current', 'page');
  });
}
})();

/* Langkah */
(() => {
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
})();

/* Paginasi */
(() => {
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
})();

/* Menu samping */
(() => {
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
})();

/* App bar gulir */
(() => {
for (const screen of document.querySelectorAll('.fms-screen')) {
  const update = () => screen.style.setProperty('--p', Math.min(1, screen.scrollTop / 68));
  screen.addEventListener('scroll', update, { passive: true });
  update();
}
})();

/* Toast */
(() => {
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
})();

/* Dialog konfirmasi */
(() => {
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
})();

/* Bottom sheet */
(() => {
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
})();

/* Banner pesan */
(() => {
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
})();

/* Progres cincin */
(() => {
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
})();

/* Skeleton */
(() => {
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
})();

/* Loader */
(() => {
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
})();

/* Tooltip */
(() => {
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
})();

/* Lonceng notifikasi */
(() => {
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
  box.querySelector('.fms-bell-add').addEventListener('click', () => box.notify(unread + 1));
}
})();

/* Tarik untuk segarkan */
(() => {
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
})();

/* Kartu produk */
(() => {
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
})();

/* Avatar bertumpuk */
(() => {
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
})();

/* Kartu statistik */
(() => {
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

  if (steady) write(total);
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
})();

/* Grafik batang */
(() => {
const DAYS = { Sen: 'Senin', Sel: 'Selasa', Rab: 'Rabu', Kam: 'Kamis', Jum: 'Jumat', Sab: 'Sabtu', Min: 'Minggu' };

for (const chart of document.querySelectorAll('.fms-bars')) {
  const plot = chart.querySelector('.fms-bars-plot');
  const readout = chart.querySelector('b');
  const swap = chart.querySelector('figcaption button');
  const labels = plot.dataset.labels.split(',');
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
      bar.setAttribute('aria-label', `${labels[i]}, ${sets[set][i]} pesanan`);
    });
    readout.textContent = `${sets[set][picked]} di hari ${DAYS[labels[picked]]}`;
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
})();

/* Tabel urut */
(() => {
const quiet = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const table of document.querySelectorAll('.fms-table')) {
  const heads = [...table.querySelectorAll('th')];
  const body = table.querySelector('tbody');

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
      row.animate([{ transform: `translateY(${moved}px)` }, { transform: 'none' }], { duration: 420, easing: 'cubic-bezier(.3, 1.2, .4, 1)' });
    }
  };
  heads.forEach((head, i) => head.querySelector('button').addEventListener('click', () => sort(i)));
}
})();

/* Daftar geser */
(() => {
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
})();

/* Carousel */
(() => {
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
})();

/* Tumpukan kartu */
(() => {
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
})();

/* Struk kasir */
(() => {
for (const receipt of document.querySelectorAll('.fms-receipt')) {
  const button = receipt.querySelector('button');
  const slot = receipt.querySelector('.fms-paper-slot');
  const paper = receipt.querySelector('.fms-paper');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;

  const print = async () => {
    button.disabled = true;
    receipt.dispatchEvent(new CustomEvent('fms:print', { bubbles: true }));
    if (!still) {
      // Tear the old one off first.
      slot.classList.add('is-free');
      await paper.animate([{ transform: 'none' }, { transform: 'translateY(16px) rotate(3deg)', offset: 0.25 }, { transform: 'translateY(260px) rotate(13deg)', opacity: 0 }], { duration: 620, easing: 'cubic-bezier(.5, 0, .9, .5)' }).finished;
      slot.classList.remove('is-free');
      receipt.classList.add('is-printing');
      // Line by line, the way thermal printers feed paper.
      const lines = 13;
      const frames = Array.from({ length: lines + 1 }, (_, i) => ({ transform: `translateY(${-100 + (i / lines) * 100}%)`, easing: 'cubic-bezier(.2, 0, 0, 1)' }));
      await paper.animate(frames, { duration: 1900 }).finished;
      receipt.classList.remove('is-printing');
    }
    button.disabled = false;
  };
  button.addEventListener('click', print);
}
})();

/* Kupon */
(() => {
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
})();

/* Hitung mundur */
(() => {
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
})();

/* Layar masuk */
(() => {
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
})();

/* Layar kasir */
(() => {
const idr = new Intl.NumberFormat('id-ID');

for (const pos of document.querySelectorAll('.fms-pos')) {
  const menu = pos.querySelector('.fms-pos-menu');
  const note = pos.querySelector('.fms-pos-sum small');
  const sum = pos.querySelector('strong');
  const pay = pos.querySelector('.fms-pos-pay');
  const done = pos.querySelector('.fms-pos-done');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const cart = new Map();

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
    if (still) return;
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
})();

/* Layar persetujuan */
(() => {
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
})();
