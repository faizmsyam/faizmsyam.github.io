/*! FMS Design System v2.1.0 | MIT License | (c) 2026 FMS Projects */
/* Starts every component on the page. After adding elements, call FMS.mount() or FMS.mount(element). */
(() => {
if (typeof document === 'undefined') return; // imported on a server, where nothing can start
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
  // The names change width too, for example when the font arrives.
  const watch = new ResizeObserver(() => place(current()));
  for (const part of [group, ...items]) watch.observe(part);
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

/* Split button */
'split-button': document => {
for (const root of document.querySelectorAll('.fms-split')) {
  const main = root.querySelector('button');
  const list = root.querySelector('ul');
  const items = [...list.querySelectorAll('button')];
  const more = Object.assign(document.createElement('button'), { type: 'button', ariaLabel: list.getAttribute('aria-label'), innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>' });
  more.setAttribute('aria-haspopup', 'menu');
  more.setAttribute('aria-expanded', false);
  main.after(more);
  list.setAttribute('role', 'menu');
  for (const item of items) {
    item.setAttribute('role', 'menuitemradio');
    item.tabIndex = -1;
    item.parentElement.setAttribute('role', 'none');
  }
  const mark = () => items.forEach(item => item.setAttribute('aria-checked', item.value === main.value));

  const toggle = (open, focus = true) => {
    root.classList.toggle('is-open', open);
    more.setAttribute('aria-expanded', open);
    if (open) {
      const box = more.getBoundingClientRect();
      root.classList.toggle('is-up', innerHeight - box.bottom < list.offsetHeight + 14 && box.top > list.offsetHeight + 14);
      setTimeout(() => (items.find(item => item.value === main.value) ?? items[0]).focus({ preventScroll: true }), 30);
    } else if (focus) more.focus({ preventScroll: true });
  };
  const pick = item => {
    toggle(false, false);
    main.focus({ preventScroll: true });
    if (item.value === main.value) return;
    main.value = item.value;
    mark();
    // The new name rolls in while the button changes its width.
    const from = main.offsetWidth;
    main.textContent = item.querySelector('b').textContent;
    const to = main.offsetWidth;
    if (matchMedia('(prefers-reduced-motion: reduce)').matches || !(+getComputedStyle(root).getPropertyValue('--motion') > 0)) return;
    const word = Object.assign(document.createElement('span'), { textContent: main.textContent });
    main.replaceChildren(word);
    main.animate([{ width: `${from}px` }, { width: `${to}px` }], { duration: 320, easing: 'cubic-bezier(.3, 1.3, .4, 1)' });
    word.animate([{ transform: 'translateY(110%)' }, { transform: 'none' }], { duration: 380, easing: 'cubic-bezier(.3, 1.4, .4, 1)' });
  };

  more.addEventListener('click', () => toggle(!root.classList.contains('is-open')));
  main.addEventListener('click', () => root.dispatchEvent(new CustomEvent('fms:action', { bubbles: true, detail: main.value })));
  list.addEventListener('click', event => {
    const item = event.target.closest('button');
    if (item) pick(item);
  });
  root.addEventListener('keydown', event => {
    const open = root.classList.contains('is-open');
    if (event.key === 'Escape' && open) {
      event.stopPropagation();
      return toggle(false);
    }
    const dir = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (!dir) return;
    event.preventDefault();
    if (!open) return toggle(true);
    items[(items.indexOf(event.target) + dir + items.length) % items.length].focus();
  });
  root.addEventListener('focusout', event => root.classList.contains('is-open') && !root.contains(event.relatedTarget) && event.relatedTarget && toggle(false, false));
  addEventListener('pointerdown', event => root.classList.contains('is-open') && !event.composedPath().includes(root) && toggle(false, false));
  mark();
}
},

/* Tombol ikon */
'icon-button': document => {
for (const root of document.querySelectorAll('.fms-icons'))
  root.addEventListener('click', event => {
    const button = event.target.closest('[aria-pressed]');
    if (!button) return;
    const on = button.getAttribute('aria-pressed') !== 'true';
    button.setAttribute('aria-pressed', on);
    button.dispatchEvent(new CustomEvent('fms:toggle', { bubbles: true, detail: on }));
  });
},

/* Menu dropdown */
'menu': document => {
for (const root of document.querySelectorAll('.fms-menu')) {
  const opener = root.querySelector('button');
  const main = root.querySelector('ul');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const lively = !still && +getComputedStyle(root).getPropertyValue('--motion') > 0;
  const panel = Object.assign(document.createElement('div'), { className: 'fms-menu-pop' });
  const arrow = d => `<svg class="fms-menu-in" viewBox="0 0 24 24" aria-hidden="true"><path d="${d}"/></svg>`;
  main.replaceWith(panel);
  panel.append(main);
  opener.setAttribute('aria-haspopup', 'menu');
  opener.setAttribute('aria-expanded', false);

  /* A list inside a list becomes its own page of the panel. */
  for (const list of [...main.querySelectorAll('ul')]) {
    const parent = list.parentElement.querySelector('button');
    const back = Object.assign(document.createElement('li'), { innerHTML: '<button type="button" class="fms-menu-back"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m14.5 6-6 6 6 6"/></svg></button>' });
    back.firstChild.append(parent.textContent.trim());
    list.prepend(back);
    parent.insertAdjacentHTML('beforeend', arrow('m9.5 6 6 6-6 6'));
    parent.setAttribute('aria-haspopup', 'menu');
    parent.page = list;
    back.firstChild.page = list.parentElement.closest('ul');
    list.hidden = true;
    panel.append(list);
  }
  const glow = new Map();
  for (const list of panel.children) {
    list.setAttribute('role', 'menu');
    list.setAttribute('aria-label', opener.textContent.trim());
    for (const li of list.children) li.setAttribute('role', li.querySelector('hr') ? 'separator' : 'none');
    for (const button of list.querySelectorAll('button')) {
      button.setAttribute('role', 'menuitem');
      button.tabIndex = -1;
    }
    const light = Object.assign(document.createElement('li'), { className: 'fms-menu-glow', role: 'none' });
    list.prepend(light);
    glow.set(list, light);
  }
  const page = () => [...panel.children].find(list => !list.hidden);
  const rows = () => [...page().querySelectorAll('button')];

  const light = row => {
    const mark = glow.get(page());
    mark.classList.toggle('is-on', !!row);
    if (!row) return;
    mark.classList.toggle('is-danger', 'danger' in row.dataset);
    mark.style.height = `${row.offsetHeight}px`;
    mark.style.transform = `translateY(${row.offsetTop - glow.get(page()).offsetTop}px)`;
  };
  const turn = (list, focus) => {
    const from = page();
    if (list === from) return;
    const dir = list === main ? -1 : 1;
    const high = panel.offsetHeight;
    from.hidden = true;
    list.hidden = false;
    if (!still) {
      panel.style.height = `${high}px`;
      void panel.offsetHeight;
      root.classList.add('is-moving');
      panel.style.height = `${list.offsetHeight}px`;
      list.animate([{ transform: `translateX(${dir * (lively ? 60 : 14)}px)`, opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 240, easing: 'cubic-bezier(.2, .8, .3, 1)' }).finished.then(() => {
        root.classList.remove('is-moving');
        panel.style.height = '';
      }, () => {});
    }
    (focus ?? rows()[list === main ? 0 : 1]).focus({ preventScroll: true });
  };
  const toggle = (open, focus = true) => {
    if (open === root.classList.contains('is-open')) return;
    if (open) {
      for (const list of panel.children) list.hidden = list !== main;
      const box = root.getBoundingClientRect();
      root.classList.toggle('is-up', innerHeight - box.bottom < panel.offsetHeight + 14 && box.top > panel.offsetHeight + 14);
      setTimeout(() => rows()[0].focus({ preventScroll: true }), 30);
    }
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    if (!open && focus) opener.focus({ preventScroll: true });
  };
  const pick = row => {
    if (row.page) return turn(row.page, row.classList.contains('fms-menu-back') ? rowOf(row.page, page()) : null);
    toggle(false);
    root.dispatchEvent(new CustomEvent('fms:pick', { bubbles: true, detail: row.value }));
  };
  const rowOf = (list, child) => [...list.querySelectorAll('button')].find(button => button.page === child);

  opener.addEventListener('click', () => toggle(!root.classList.contains('is-open')));
  panel.addEventListener('click', event => {
    const row = event.target.closest('button');
    if (row) pick(row);
  });
  panel.addEventListener('pointermove', event => event.pointerType === 'mouse' && event.target.closest('button')?.focus({ preventScroll: true }));
  panel.addEventListener('focusin', event => light(event.target.closest('button')));
  let typed = '';
  let pause;
  root.addEventListener('keydown', event => {
    if (!root.classList.contains('is-open')) {
      if (event.key === 'ArrowDown') {
        event.preventDefault();
        toggle(true);
      }
      return;
    }
    const all = rows();
    const at = all.indexOf(root.getRootNode().activeElement);
    const row = all[at];
    const to = { ArrowDown: at + 1, ArrowUp: at - 1 + all.length, Home: 0, End: all.length - 1 }[event.key];
    if (to !== undefined) {
      event.preventDefault();
      return all[to % all.length].focus();
    }
    if (event.key === 'ArrowRight' && row?.page && !row.classList.contains('fms-menu-back')) return pick(row);
    if ((event.key === 'ArrowLeft' || event.key === 'Escape') && page() !== main) {
      event.stopPropagation();
      return pick(all[0]);
    }
    if (event.key === 'Escape') {
      event.stopPropagation();
      return toggle(false);
    }
    if (event.key.length !== 1 || event.ctrlKey || event.metaKey || event.key === ' ') return;
    // Typing a letter jumps to the next row that starts with it.
    typed += event.key.toLowerCase();
    clearTimeout(pause);
    pause = setTimeout(() => (typed = ''), 600);
    [...all.slice(at + 1), ...all.slice(0, at + 1)].find(button => button.textContent.trim().toLowerCase().startsWith(typed))?.focus();
  });
  root.addEventListener('focusout', event => event.relatedTarget && !root.contains(event.relatedTarget) && toggle(false, false));
  addEventListener('pointerdown', event => !event.composedPath().includes(root) && toggle(false, false));
}
},

/* Menu klik kanan */
'context-menu': document => {
for (const root of document.querySelectorAll('.fms-context')) {
  const area = root.querySelector('.fms-context-area');
  const menu = root.querySelector('menu');
  const rows = [...menu.querySelectorAll('button')];
  let target;
  let press;

  menu.setAttribute('role', 'menu');
  for (const li of menu.children) li.setAttribute('role', li.querySelector('hr') ? 'separator' : 'none');
  for (const row of rows) {
    row.setAttribute('role', 'menuitem');
    row.tabIndex = -1;
  }
  // The top layer keeps the menu above everything and free of clipping parents.
  if (menu.showPopover) menu.popover = 'manual';

  const close = focus => {
    if (!target) return;
    menu.classList.remove('is-open');
    if (menu.matches(':popover-open')) menu.hidePopover();
    target.classList.remove('is-target');
    if (focus) target.focus({ preventScroll: true });
    target = null;
  };
  const open = (item, x, y) => {
    close();
    target = item;
    item.classList.add('is-target');
    menu.classList.add('is-open');
    menu.showPopover?.();
    const { offsetWidth: w, offsetHeight: h } = menu;
    const left = x + w + 8 > innerWidth ? x - w : x;
    const top = y + h + 8 > innerHeight ? y - h : y;
    menu.style.cssText = `left: ${Math.max(8, left)}px; top: ${Math.max(8, top)}px; transform-origin: ${left < x ? '100%' : '0'} ${top < y ? '100%' : '0'}`;
    rows[0].focus({ preventScroll: true });
  };

  area.addEventListener('contextmenu', event => {
    const item = event.target.closest('li');
    if (!item) return;
    event.preventDefault();
    const box = item.getBoundingClientRect();
    // The menu key has no pointer position.
    open(item, event.clientX || box.left + box.width / 2, event.clientY || box.top + box.height / 2);
  });
  // iPhone has no contextmenu event, so a long press opens it there.
  area.addEventListener('pointerdown', event => {
    const item = event.target.closest('li');
    if (!item || event.pointerType === 'mouse') return;
    press = setTimeout(() => open(item, event.clientX, event.clientY), 480);
  });
  for (const type of ['pointerup', 'pointercancel', 'pointermove']) area.addEventListener(type, event => (type !== 'pointermove' || Math.hypot(event.movementX, event.movementY) > 6) && clearTimeout(press));

  menu.addEventListener('click', event => {
    const row = event.target.closest('button');
    if (!row) return;
    const detail = { value: row.value, target: target.dataset.value };
    close(true);
    root.dispatchEvent(new CustomEvent('fms:pick', { bubbles: true, detail }));
  });
  menu.addEventListener('keydown', event => {
    const at = rows.indexOf(event.target);
    const to = { ArrowDown: at + 1, ArrowUp: at - 1 + rows.length, Home: 0, End: rows.length - 1 }[event.key];
    if (to !== undefined) rows[to % rows.length].focus();
    else if (event.key === 'Escape' || event.key === 'Tab') close(true);
    else return;
    event.preventDefault();
    event.stopPropagation();
  });
  addEventListener('pointerdown', event => !event.composedPath().includes(menu) && close());
  addEventListener('scroll', () => close(), { passive: true, capture: true });
  addEventListener('blur', () => close());
}
},

/* Pilihan tema */
'theme-toggle': document => {
for (const root of document.querySelectorAll('.fms-mode')) {
  const buttons = [...root.querySelectorAll('button')];
  const page = root.getRootNode().host ?? root.ownerDocument.documentElement;
  const dark = matchMedia('(prefers-color-scheme: dark)');
  let mode = 'system';
  try {
    mode = localStorage.getItem('fms-mode') || 'system';
  } catch {
    /* storage can be blocked; the choice then lasts until the page closes */
  }

  /* fms.css reads data-theme. Put the same two lines in <head> to avoid a flash. */
  const apply = () => (page.dataset.theme = mode === 'system' ? (dark.matches ? 'dark' : 'light') : mode);
  const show = () => {
    root.style.setProperty('--at', buttons.findIndex(button => button.value === mode));
    for (const button of buttons) {
      button.setAttribute('aria-checked', button.value === mode);
      button.tabIndex = button.value === mode ? 0 : -1;
    }
  };
  const pick = value => {
    mode = value;
    try {
      localStorage.setItem('fms-mode', value);
    } catch {
      /* see above */
    }
    show();
    apply();
    root.dispatchEvent(new CustomEvent('fms:mode', { bubbles: true, detail: value }));
  };

  root.addEventListener('click', event => {
    const button = event.target.closest('button');
    if (button) pick(button.value);
  });
  root.addEventListener('keydown', event => {
    const dir = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[event.key];
    if (!dir) return;
    event.preventDefault();
    const next = buttons[(buttons.indexOf(event.target) + dir + buttons.length) % buttons.length];
    next.focus();
    pick(next.value);
  });
  dark.addEventListener('change', () => mode === 'system' && apply());
  show();
  if (mode !== 'system') apply();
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
    // One unit is one pixel of the photo, also for a picture that states no size.
    image.style.width = `${image.naturalWidth}px`;
    image.style.height = `${image.naturalHeight}px`;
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
    } else {
      doc.execCommand(name);
      if (select().isCollapsed) return paint(); // nothing changed yet, the next letters will
    }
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
  const keys = { b: 'bold', i: 'italic', k: 'link' };
  page.addEventListener('keydown', event => {
    const name = (event.ctrlKey || event.metaKey) && !event.altKey && keys[event.key.toLowerCase()];
    if (!name) return;
    event.preventDefault();
    run(name);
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

/* Input nomor HP */
'phone-input': document => {
/* code, dial code, how the digits are grouped, fewest and most digits */
const FMS_PHONE = 'ID 62 345 9 12|MY 60 244 8 10|SG 65 44 8 8|BN 673 34 7 7|TL 670 44 7 8|TH 66 234 8 9|VN 84 333 9 10|PH 63 334 10 10|KH 855 234 8 9|LA 856 244 8 10|MM 95 234 7 10|AU 61 333 9 9|NZ 64 234 8 10|JP 81 244 9 10|KR 82 244 8 10|CN 86 344 11 11|HK 852 44 8 8|TW 886 333 8 9|IN 91 55 10 10|SA 966 234 8 9|AE 971 234 8 9|TR 90 334 10 10|EG 20 334 9 10|GB 44 46 9 10|NL 31 144 9 9|DE 49 344 7 11|FR 33 12222 9 9|US 1 334 10 10'
  .split('|')
  .map(row => row.split(' '))
  .map(([code, dial, groups, min, max]) => ({ code, dial, groups: [...groups].map(Number), min: +min, max: +max }));

for (const root of document.querySelectorAll('.fms-phone')) {
  const input = root.querySelector('input');
  const note = root.querySelector('small');
  const lang = (root.closest('[lang]')?.lang || 'id').slice(0, 2);
  const words = lang === 'en' ? { pick: 'Country code', find: 'Find a country or code', none: 'Not found', short: n => `${n} more ${n === 1 ? 'digit' : 'digits'} needed` } : { pick: 'Kode negara', find: 'Cari negara atau kode', none: 'Tidak ada', short: n => `Kurang ${n} angka lagi` };
  const names = new Intl.DisplayNames([lang], { type: 'region' });
  const only = root.dataset.countries?.split(/[\s,]+/);
  const countries = FMS_PHONE.filter(c => !only || only.includes(c.code)).map(c => ({ ...c, name: names.of(c.code) }));
  let country = countries.find(c => c.code === (root.dataset.country || 'ID')) ?? countries[0];
  let hits = countries;
  let active = 0;

  const box = Object.assign(document.createElement('div'), { className: 'fms-phone-box' });
  box.innerHTML = '<button type="button" aria-haspopup="listbox" aria-expanded="false"><i></i><span></span></button><input type="hidden"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5.5 12.5 4.5 4.5 8.5-10"/></svg>';
  const [button, hidden, tick] = box.children;
  const pop = Object.assign(document.createElement('div'), { className: 'fms-phone-pop' });
  pop.innerHTML = `<input type="text" role="combobox" aria-expanded="true" aria-autocomplete="list" autocomplete="off" aria-controls="${input.id}-list" aria-label="${words.find}" placeholder="${words.find}"><ul id="${input.id}-list" role="listbox" aria-label="${words.pick}"></ul>`;
  const [find, list] = pop.children;
  input.before(box);
  tick.before(input);
  box.append(pop);
  hidden.name = input.name;
  input.removeAttribute('name');
  const help = note?.textContent;

  const digits = text => text.replace(/\D/g, '');
  const group = number => {
    let [out, at] = ['', 0];
    for (const [i, size] of country.groups.entries()) {
      const last = i === country.groups.length - 1;
      const part = number.slice(at, last ? undefined : at + size);
      if (part) out += (out && ' ') + part;
      at += size;
    }
    return out;
  };
  const show = turned => {
    const [code, dial] = button.children;
    if (turned) {
      code.classList.remove('is-new');
      void code.offsetWidth;
      code.classList.add('is-new');
    }
    code.textContent = country.code;
    dial.textContent = `+${country.dial}`;
    button.setAttribute('aria-label', `${words.pick}: ${country.code} +${country.dial}, ${country.name}`);
    input.placeholder = group('81234567890'.slice(0, country.max));
  };
  const read = () => {
    let number = digits(input.value);
    const before = digits(input.value.slice(0, input.selectionStart)).length;
    let cut = 0;
    // A pasted +62 or 0062 also chooses the country. Typed by hand it waits until the code is known.
    if (/^\s*(\+|00)/.test(input.value)) {
      const abroad = input.value.trim().startsWith('+') ? number : number.slice(2);
      const found = countries.find(c => abroad.startsWith(c.dial));
      if (!found) {
        root.classList.remove('is-full');
        hidden.value = '';
        return;
      }
      cut = number.length - abroad.length + found.dial.length;
      const turned = found !== country;
      country = found;
      show(turned);
    }
    if (number[cut] === '0') cut++; // the 0 in front belongs to calls inside the country
    number = number.slice(cut).slice(0, country.max);
    input.value = group(number);
    if (input.getRootNode().activeElement === input) {
      let at = 0;
      for (let seen = 0; seen < Math.max(0, before - cut) && at < input.value.length; at++) if (/\d/.test(input.value[at])) seen++;
      input.setSelectionRange(at, at);
    }
    const full = number.length >= country.min;
    root.classList.toggle('is-full', full);
    if (full) complain(false);
    hidden.value = full ? `+${country.dial}${number}` : '';
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: { value: hidden.value, country: country.code, valid: full } }));
  };
  const complain = on => {
    const missing = country.min - digits(input.value).length;
    const bad = on && missing > 0 && missing < country.min;
    root.classList.toggle('is-short', bad);
    input.setAttribute('aria-invalid', bad);
    if (note) note.textContent = bad ? words.short(missing) : help;
  };

  const light = i => {
    active = i;
    [...list.children].forEach((row, n) => row.classList.toggle('is-active', n === i));
    const row = list.children[i];
    if (!hits.length) return find.removeAttribute('aria-activedescendant');
    find.setAttribute('aria-activedescendant', row.id);
    if (row.offsetTop < list.scrollTop || row.offsetTop + row.offsetHeight > list.scrollTop + list.clientHeight) list.scrollTop = row.offsetTop - list.clientHeight / 2;
  };
  const search = () => {
    const q = find.value.trim().toLowerCase().replace(/^\+/, '');
    hits = countries.filter(c => !q || c.name.toLowerCase().includes(q) || c.dial.startsWith(q) || c.code.toLowerCase() === q);
    list.innerHTML = hits.map((c, n) => `<li role="option" id="${input.id}-${n}" aria-selected="${c === country}"><i>${c.code}</i><span>${c.name}</span><b>+${c.dial}</b></li>`).join('') || `<p>${words.none}</p>`;
    light(Math.max(0, hits.indexOf(country)));
  };
  const toggle = open => {
    if (open === root.classList.contains('is-open')) return;
    if (open) {
      find.value = '';
      const at = box.getBoundingClientRect();
      root.classList.toggle('is-up', innerHeight - at.bottom < 290 && at.top > 290);
    }
    root.classList.toggle('is-open', open);
    button.setAttribute('aria-expanded', open);
    if (open) {
      search();
      find.focus();
    }
  };
  const pick = chosen => {
    const turned = chosen !== country;
    country = chosen;
    show(turned);
    toggle(false);
    input.focus();
    read();
  };

  input.addEventListener('input', read);
  input.addEventListener('blur', () => complain(true));
  button.addEventListener('click', () => toggle(!root.classList.contains('is-open')));
  find.addEventListener('input', event => {
    event.stopPropagation();
    search();
  });
  find.addEventListener('keydown', event => {
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      if (hits.length) light((active + (event.key === 'ArrowDown' ? 1 : -1) + hits.length) % hits.length);
    }
    if (event.key === 'Enter') {
      event.preventDefault();
      if (hits[active]) pick(hits[active]);
    }
    if (event.key === 'Escape') {
      event.stopPropagation();
      toggle(false);
      button.focus();
    }
    if (event.key === 'Tab') toggle(false);
  });
  list.addEventListener('pointerdown', event => event.preventDefault());
  list.addEventListener('click', event => {
    const i = [...list.children].indexOf(event.target.closest('li'));
    if (i >= 0) pick(hits[i]);
  });
  addEventListener('pointerdown', event => !event.composedPath().includes(root) && toggle(false));
  show();
  if (input.value) read();
}
},

/* Keypad PIN */
'pin-pad': document => {
for (const root of document.querySelectorAll('.fms-pinpad')) {
  const length = +(root.dataset.length ?? 6);
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { of: n => `${n} of ${length} digits`, wrong: 'Wrong PIN. Try again.', right: 'Correct', busy: 'Checking', back: 'Delete' }
    : { of: n => `${n} dari ${length} angka`, wrong: 'PIN salah. Coba lagi.', right: 'Benar', busy: 'Memeriksa', back: 'Hapus' };
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  root.insertAdjacentHTML('beforeend', `<div class="fms-pinpad-dots" aria-hidden="true">${Array.from({ length }, (_, n) => `<i style="--n: ${n}"></i>`).join('')}</div><small role="status"></small><div class="fms-pinpad-keys">${[1, 2, 3, 4, 5, 6, 7, 8, 9, 0].map(n => `<button type="button">${n}</button>`).join('')}<button type="button" data-back aria-label="${words.back}"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M8.5 5.5H20v13H8.5L3.5 12zM11.5 9.5l5 5m0-5-5 5"/></svg></button></div>`);
  const [dots, status, keys] = [...root.children].slice(-3);
  let value = '';
  let locked = false;

  const paint = () => {
    [...dots.children].forEach((dot, i) => dot.classList.toggle('is-on', i < value.length));
    status.textContent = value ? words.of(value.length) : '';
  };
  const reset = () => {
    value = '';
    locked = false;
    root.classList.remove('is-right', 'is-busy');
    paint();
  };
  const finish = async () => {
    locked = true;
    // Call until(promise) with true or false. Without it every full PIN counts as right.
    let answer = true;
    root.dispatchEvent(new CustomEvent('fms:pin', { bubbles: true, detail: { value, until: promise => (answer = promise), reset } }));
    if (answer !== true && answer !== false) {
      root.classList.add('is-busy');
      status.textContent = words.busy;
    }
    const right = await Promise.resolve(answer).catch(() => false);
    root.classList.remove('is-busy');
    root.classList.add(right ? 'is-right' : 'is-wrong');
    status.textContent = right ? words.right : words.wrong;
    if (right) return;
    setTimeout(() => {
      root.classList.remove('is-wrong');
      reset();
      root.classList.add('is-again');
      status.textContent = words.wrong; // stays until the next digit
    }, 650);
  };
  const press = (digit, key) => {
    if (locked || value.length >= length) return;
    root.classList.remove('is-again');
    value += digit;
    const dot = dots.children[value.length - 1];
    const done = value.length === length;
    if (done) locked = true;
    const land = () => {
      paint();
      if (done) finish();
    };
    const lively = !calm.matches && +getComputedStyle(root).getPropertyValue('--motion') > 0;
    if (!lively || !key) return land();
    const [home, from, to] = [root, key, dot].map(e => e.getBoundingClientRect());
    const fly = Object.assign(document.createElement('span'), { className: 'fms-pinpad-fly' });
    root.append(fly);
    const at = box => `translate(${box.left + box.width / 2 - home.left - 9}px, ${box.top + box.height / 2 - home.top - 9}px)`;
    fly.animate([{ transform: `${at(from)} scale(.6)` }, { transform: `${at(to)} scale(1)` }], { duration: 170, easing: 'cubic-bezier(.3, .1, .4, 1)' }).finished.finally(() => {
      fly.remove();
      land();
    });
  };
  const back = () => {
    if (locked) return;
    value = value.slice(0, -1);
    paint();
  };

  keys.addEventListener('click', event => {
    const key = event.target.closest('button');
    if (!key) return;
    if ('back' in key.dataset) back();
    else press(key.textContent, key);
  });
  // A real keyboard works too, once anything in the pad has focus.
  root.tabIndex = -1;
  root.addEventListener('keydown', event => {
    if (/^\d$/.test(event.key)) {
      const key = keys.children[(+event.key + 9) % 10];
      key.classList.add('is-down');
      setTimeout(() => key.classList.remove('is-down'), 110);
      press(event.key, key);
    }
    if (event.key === 'Backspace') back();
  });
}
},

/* Skala nilai 0 sampai 10 */
'nps': document => {
for (const root of document.querySelectorAll('.fms-nps')) {
  const field = root.querySelector('fieldset');
  const [note, send] = [root.querySelector(':scope > label'), root.querySelector('[type="submit"]')];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const row = Object.assign(document.createElement('div'), { className: 'fms-nps-row' });
  const name = field.dataset.name ?? 'nilai';
  row.innerHTML = `<div class="fms-nps-face" aria-hidden="true"><svg viewBox="0 0 60 60"><circle cx="30" cy="30" r="28"/><g><circle cx="21" cy="25" r="3.6"/><circle cx="39" cy="25" r="3.6"/></g><path/></svg></div>${Array.from({ length: 11 }, (_, n) => `<label><input type="radio" name="${name}" value="${n}">${n}</label>`).join('')}`;
  field.querySelector('legend').after(row);
  const face = row.firstElementChild;
  const mouth = face.querySelector('path');
  if (note) note.hidden = true;
  send.hidden = true;

  /* From a frown to a grin: the ends of the mouth and its middle trade places. */
  let mood = 5;
  let frame = 0;
  const draw = () => {
    const t = mood / 10;
    mouth.setAttribute('d', `M${(20 - t * 3).toFixed(1)} ${(44 - t * 7).toFixed(1)}Q30 ${(32 + t * 23).toFixed(1)} ${(40 + t * 3).toFixed(1)} ${(44 - t * 7).toFixed(1)}`);
  };
  const feel = value => {
    face.style.transform = `translateX(${value * 100}%)`;
    face.style.setProperty('--turn', (value - 5) * 2);
    cancelAnimationFrame(frame);
    let before = performance.now();
    const ease = now => {
      // Counted in sixtieths of a second, so a 120 Hz screen moves at the same pace.
      mood += (value - mood) * (1 - 0.8 ** (Math.max(0, now - before) * 0.06));
      before = now;
      if (Math.abs(value - mood) < 0.03) mood = value;
      draw();
      if (mood !== value) frame = requestAnimationFrame(ease);
    };
    frame = requestAnimationFrame(ease);
  };
  const chosen = () => row.querySelector(':checked')?.value;
  const rest = () => feel(+(chosen() ?? 5));
  row.addEventListener('pointermove', event => {
    const hit = event.target.closest('label')?.querySelector('input');
    if (hit && event.pointerType === 'mouse') feel(+hit.value);
  });
  row.addEventListener('pointerleave', rest);
  row.addEventListener('change', () => {
    rest();
    send.hidden = false;
    if (!note) return;
    note.hidden = false;
    const ask = note.querySelector('span');
    const value = +chosen();
    ask.textContent = ask.dataset[value < 7 ? 'low' : value < 9 ? 'mid' : 'high'];
  });
  root.addEventListener('submit', event => {
    event.preventDefault();
    if (chosen() === undefined) return;
    const go = root.dispatchEvent(new CustomEvent('fms:submit', { bubbles: true, cancelable: true, detail: { value: +chosen(), note: note?.querySelector('textarea').value.trim() ?? '' } }));
    if (!go) return; // cancelled: the page shows its own thanks
    const thanks = Object.assign(document.createElement('strong'), { tabIndex: -1, textContent: root.dataset.thanks || (english ? 'Thank you. Your answer is in.' : 'Terima kasih. Jawabanmu sudah masuk.') });
    field.disabled = true;
    note?.remove();
    send.replaceWith(thanks);
    thanks.focus();
  });
  feel(5);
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
  // The names change width too, for example when the font arrives.
  const watch = new ResizeObserver(() => place(items.find(tab => tab.getAttribute('aria-selected') === 'true')));
  for (const part of [list, ...items]) watch.observe(part);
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
const NEXT = [['Tas kanvas', 'Order 107'], ['Mug keramik', 'Bawa pulang'], ['Kertas daur ulang', 'Order 101']];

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

/* Modal */
'modal': document => {
for (const root of document.querySelectorAll('.fms-modal')) {
  const dialog = root.querySelector('dialog');
  const form = dialog.querySelector('form');
  const content = form.querySelector('header + div');
  const foot = form.querySelector('footer');
  const words = (root.closest('[lang]')?.lang || 'id').startsWith('en') ? ['Discard your changes?', 'Keep editing', 'Discard'] : ['Buang perubahan?', 'Lanjut mengisi', 'Buang'];
  const main = document.createElement('div');
  const ask = Object.assign(document.createElement('span'), { innerHTML: `<b role="alert"></b><button type="button">${words[1]}</button><button type="button" data-drop>${words[2]}</button>` });
  main.append(...foot.children);
  foot.append(main, ask);
  let before = '';

  const values = () => JSON.stringify([...new FormData(form)]);
  const edges = () => {
    form.classList.toggle('is-scrolled', content.scrollTop > 1);
    form.classList.toggle('is-more', content.scrollHeight - content.scrollTop - content.clientHeight > 1);
  };
  const settle = () => {
    form.classList.remove('is-asking');
    ask.firstChild.textContent = '';
  };
  const leave = () => {
    if (form.classList.contains('is-asking')) return;
    if (values() === before || root.dataset.guard === 'off') return dialog.close('');
    form.classList.add('is-asking');
    ask.firstChild.textContent = words[0];
    ask.children[1].focus();
  };

  root.querySelector('button').addEventListener('click', () => {
    before = values();
    settle();
    dialog.returnValue = '';
    dialog.showModal();
    edges();
  });
  ask.children[1].addEventListener('click', () => {
    settle();
    content.querySelector('input, select, textarea')?.focus();
  });
  ask.children[2].addEventListener('click', () => dialog.close(''));
  for (const button of form.querySelectorAll('[data-close]')) button.addEventListener('click', leave);
  content.addEventListener('scroll', edges, { passive: true });
  dialog.addEventListener('pointerdown', event => event.target === dialog && leave());
  dialog.addEventListener('cancel', event => {
    event.preventDefault();
    leave();
  });
  dialog.addEventListener('close', () => {
    if (!dialog.returnValue) return form.reset();
    // What was saved is the new starting point.
    for (const field of form.querySelectorAll('input, textarea')) field.defaultValue = field.value;
    root.dispatchEvent(new CustomEvent('fms:save', { bubbles: true, detail: Object.fromEntries(new FormData(form)) }));
  });
}
},

/* Drawer samping */
'drawer': document => {
for (const root of document.querySelectorAll('.fms-drawer')) {
  const dialog = root.querySelector('dialog');
  const form = dialog.querySelector('form');
  const out = root.dataset.side === 'left' ? -1 : 1; // the way out: right or left
  let drag = null;

  const push = (x, wide = dialog.offsetWidth) => {
    dialog.style.setProperty('--x', `${x}px`);
    dialog.style.setProperty('--shade', Math.max(0, 1 - Math.abs(x) / wide).toFixed(3));
  };
  const close = answer => {
    if (dialog.classList.contains('is-leaving')) return;
    const done = () => {
      dialog.classList.remove('is-leaving');
      dialog.close(answer);
      push(0);
    };
    dialog.classList.add('is-leaving');
    push(out * (dialog.offsetWidth + 30));
    if (getComputedStyle(dialog).transitionDuration === '0s') done();
    else setTimeout(done, 220);
  };

  root.querySelector('button').addEventListener('click', () => {
    dialog.returnValue = '';
    push(0, 1);
    dialog.showModal();
  });
  form.addEventListener('submit', event => {
    event.preventDefault();
    close(event.submitter?.value || 'ok');
  });
  for (const button of form.querySelectorAll('[data-close]')) button.addEventListener('click', () => close(''));
  dialog.addEventListener('cancel', event => {
    event.preventDefault();
    close('');
  });
  dialog.addEventListener('close', () => {
    if (!dialog.returnValue) return;
    const detail = {};
    for (const [name, value] of new FormData(form)) (detail[name] ??= []).push(value);
    root.dispatchEvent(new CustomEvent('fms:apply', { bubbles: true, detail }));
  });

  /* Drag the panel back to where it came from. It resists the other way. */
  dialog.addEventListener('pointerdown', event => {
    if (event.target === dialog && (event.offsetX < 0 || event.offsetX > dialog.offsetWidth)) return close('');
    if (event.button || event.target.closest('input, select, textarea')) return;
    drag = { id: event.pointerId, x: event.clientX, y: event.clientY, at: event.timeStamp, last: event.clientX, speed: 0, on: false };
  });
  dialog.addEventListener('pointermove', event => {
    if (event.pointerId !== drag?.id) return;
    const moved = event.clientX - drag.x;
    if (!drag.on) {
      if (Math.abs(event.clientY - drag.y) > 10) drag = null;
      if (!drag || Math.abs(moved) < 8) return;
      drag.on = true;
      dialog.setPointerCapture(event.pointerId);
      dialog.classList.add('is-dragging');
    }
    drag.speed = 0.7 * drag.speed + (0.3 * (event.clientX - drag.last)) / Math.max(1, event.timeStamp - drag.at);
    drag.last = event.clientX;
    drag.at = event.timeStamp;
    push(moved * out > 0 ? moved : moved * 0.12);
  });
  const release = event => {
    if (event.pointerId !== drag?.id) return;
    const { on, speed, x } = drag;
    drag = null;
    if (!on) return;
    dialog.classList.remove('is-dragging');
    const moved = (event.clientX - x) * out;
    if (event.type === 'pointerup' && (moved > dialog.offsetWidth * 0.4 || (speed * out > 0.5 && moved > 20))) close('');
    else push(0);
    // The drag must not also tick the checkbox it ended on.
    const swallow = click => {
      click.stopPropagation();
      click.preventDefault();
    };
    addEventListener('click', swallow, { capture: true, once: true });
    setTimeout(() => removeEventListener('click', swallow, { capture: true }), 60);
  };
  dialog.addEventListener('pointerup', release);
  dialog.addEventListener('pointercancel', release);
}
},

/* Popover */
'popover': document => {
for (const root of document.querySelectorAll('.fms-popover')) {
  const [button, panel] = root.children;
  const hover = root.dataset.on === 'hover';
  let wait;
  panel.setAttribute('role', 'dialog');
  button.setAttribute('aria-haspopup', 'dialog');
  button.setAttribute('aria-expanded', false);
  if ('popover' in panel) panel.popover = 'manual';

  /* Above the button when it fits, otherwise below. Slides sideways to stay on screen. */
  const place = () => {
    const at = button.getBoundingClientRect();
    const [wide, tall] = [panel.offsetWidth, panel.offsetHeight];
    const below = root.dataset.side === 'below' ? innerHeight - at.bottom > tall + 20 || at.top < tall + 20 : at.top < tall + 20;
    const middle = at.left + at.width / 2;
    const left = Math.min(Math.max(10, middle - wide / 2), innerWidth - wide - 10);
    panel.classList.toggle('is-below', below);
    panel.style.left = `${left}px`;
    panel.style.top = `${below ? at.bottom + 12 : at.top - tall - 12}px`;
    panel.style.setProperty('--tip', `${Math.min(Math.max(20, middle - left), wide - 20)}px`);
    if (at.bottom < 0 || at.top > innerHeight) set(false);
  };
  const isOpen = () => panel.classList.contains('is-open');
  const set = open => {
    clearTimeout(wait);
    if (open === isOpen()) return;
    panel.classList.toggle('is-open', open);
    button.setAttribute('aria-expanded', open);
    if (open) panel.showPopover?.();
    else panel.hidePopover?.();
    if (open) place();
    root.dispatchEvent(new CustomEvent('fms:toggle', { bubbles: true, detail: open }));
  };

  button.addEventListener('click', () => set(hover || !isOpen()));
  addEventListener('scroll', () => isOpen() && place(), { capture: true, passive: true });
  addEventListener('resize', () => isOpen() && place());
  addEventListener('pointerdown', event => !event.composedPath().includes(root) && set(false));
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !isOpen()) return;
    event.stopPropagation();
    set(false);
    button.focus();
  });
  root.addEventListener('focusout', event => event.relatedTarget && !root.contains(event.relatedTarget) && set(false));
  if (hover) {
    const later = (open, ms) => {
      clearTimeout(wait);
      wait = setTimeout(() => set(open), ms);
    };
    root.addEventListener('pointerenter', event => event.pointerType === 'mouse' && later(true, 220));
    root.addEventListener('pointerleave', event => event.pointerType === 'mouse' && later(false, 180));
  }
}
},

/* Konfirmasi kecil */
'confirm': document => {
for (const root of document.querySelectorAll('.fms-confirm')) {
  const button = root.querySelector('button, input[type="submit"]');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = { ask: root.dataset.ask || (english ? 'Are you sure?' : 'Yakin?'), yes: root.dataset.yes || (english ? 'Yes' : 'Ya'), no: root.dataset.no || (english ? 'Cancel' : 'Batal') };
  let bubble = null;
  let agreed = false;
  button.setAttribute('aria-haspopup', 'dialog');
  button.setAttribute('aria-expanded', false);

  const place = () => {
    const at = button.getBoundingClientRect();
    const middle = at.left + at.width / 2;
    const below = at.top < bubble.offsetHeight + 18;
    const left = Math.min(Math.max(10, middle - bubble.offsetWidth / 2), innerWidth - bubble.offsetWidth - 10);
    bubble.classList.toggle('is-below', below);
    bubble.style.left = `${left}px`;
    bubble.style.top = `${below ? at.bottom + 9 : at.top - bubble.offsetHeight - 9}px`;
    bubble.style.setProperty('--tip', `${Math.min(Math.max(16, middle - left), bubble.offsetWidth - 16)}px`);
  };
  const close = focus => {
    bubble?.remove();
    bubble = null;
    button.setAttribute('aria-expanded', false);
    if (focus) button.focus();
  };
  const ask = () => {
    bubble = Object.assign(document.createElement('div'), { className: 'fms-confirm-ask', role: 'alertdialog', innerHTML: '<span></span><button type="button"></button><button type="button" data-yes></button>' });
    const [text, no, yes] = bubble.children;
    text.textContent = words.ask;
    no.textContent = words.no;
    yes.textContent = words.yes;
    bubble.setAttribute('aria-label', words.ask);
    if ('popover' in bubble) bubble.popover = 'manual';
    root.append(bubble);
    bubble.showPopover?.();
    button.setAttribute('aria-expanded', true);
    place();
    no.focus();
    no.addEventListener('click', () => close(true));
    yes.addEventListener('click', () => {
      close(true);
      // The first click was held back; this one goes through, so forms and other handlers just work.
      agreed = true;
      button.click();
      agreed = false;
      root.dispatchEvent(new CustomEvent('fms:confirm', { bubbles: true }));
    });
  };

  button.addEventListener(
    'click',
    event => {
      if (agreed) return;
      event.preventDefault();
      event.stopImmediatePropagation();
      if (bubble) close();
      else ask();
    },
    true
  );
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !bubble) return;
    event.stopPropagation();
    close(true);
  });
  addEventListener('pointerdown', event => bubble && !event.composedPath().includes(root) && close());
  addEventListener('scroll', () => bubble && place(), { capture: true, passive: true });
  addEventListener('resize', () => bubble && place());
}

/* Sample: the row folds away once deleting is confirmed. */
for (const list of document.querySelectorAll('.fms-confirm-list')) {
  list.addEventListener('fms:confirm', event => {
    const row = event.target.closest('li');
    row.style.height = `${row.offsetHeight}px`;
    requestAnimationFrame(() => row.classList.add('is-gone'));
    row.style.height = '';
    setTimeout(() => row.remove(), 300);
  });
}
},

/* Progress bar */
'progress-bar': document => {
for (const root of document.querySelectorAll('.fms-linear')) {
  const title = root.querySelector('b');
  const out = root.querySelector('output');
  const bar = root.querySelector('[role="progressbar"]');
  const first = title?.textContent;
  let shown = 0;
  let frame = 0;

  /* The number counts along with the bar instead of jumping. */
  const count = to => {
    cancelAnimationFrame(frame);
    const from = shown;
    const long = matchMedia('(prefers-reduced-motion: reduce)').matches ? 1 : 420;
    const start = performance.now();
    const step = now => {
      const t = Math.min(1, (now - start) / long);
      shown = Math.round(from + (to - from) * (1 - (1 - t) ** 3));
      if (out) out.textContent = `${shown}%`;
      if (t < 1) frame = requestAnimationFrame(step);
    };
    frame = requestAnimationFrame(step);
  };
  const draw = () => {
    if (!root.hasAttribute('data-value')) {
      bar.removeAttribute('aria-valuenow');
      if (out) out.textContent = '';
      return;
    }
    const value = Math.min(100, Math.max(0, +root.dataset.value || 0));
    const done = value === 100 && root.dataset.state !== 'gagal';
    root.style.setProperty('--at', value);
    bar.setAttribute('aria-valuenow', value);
    count(value);
    if (done === root.classList.contains('is-done')) return;
    root.classList.toggle('is-done', done);
    if (title) title.innerHTML = done ? '<svg viewBox="0 0 24 24" aria-hidden="true"><path pathLength="1" d="m5 12.6 4.6 4.6L19.4 7.4"/></svg><span></span>' : '<span></span>';
    if (title) title.lastChild.textContent = (done && root.dataset.done) || first;
    if (done) root.dispatchEvent(new CustomEvent('fms:done', { bubbles: true }));
  };
  // Change data-value or data-state from anywhere; the bar follows.
  new MutationObserver(draw).observe(root, { attributes: true, attributeFilter: ['data-value', 'data-state'] });
  draw();
}
},

/* Halaman hasil dan galat */
'result-page': document => {
for (const root of document.querySelectorAll('.fms-result')) {
  const gear = (cx, cy, r, n) => `<g data-gear="${n}">${Array.from({ length: 8 }, (_, i) => `<path class="is-thin" d="M${cx} ${cy - r}v-9" transform="rotate(${i * 45} ${cx} ${cy})"/>`).join('')}<circle cx="${cx}" cy="${cy}" r="${r}"/><circle class="is-fill" cx="${cx}" cy="${cy}" r="${r - 17}"/></g>`;
  const ART = {
    404: '<path d="M62 14 22 78h62M66 52v54"/><ellipse class="is-white" cx="150" cy="60" rx="38" ry="46"/><g data-eye><circle class="is-fill" cx="150" cy="60" r="21"/><circle class="is-ink" cx="150" cy="60" r="9.5"/></g><ellipse data-lid class="is-ink" cx="150" cy="60" rx="38" ry="46"/><path d="m256 14-40 64h62M260 52v54"/>',
    500: `<path d="M84 14H36l-4 42c8-7 18-8 26-8 16 0 28 12 28 28s-13 30-30 30c-12 0-22-5-28-14"/>${gear(150, 60, 35, 1)}${gear(244, 60, 35, 2)}`,
    offline: '<g data-plug="1"><path d="M8 60h44"/><path class="is-white" d="M52 32h30a28 28 0 0 1 0 56H52z"/><path d="M110 46h16M110 74h16"/></g><g data-plug="2"><path d="M292 60h-44"/><path class="is-white" d="M248 32h-36a28 28 0 0 0 0 56h36z"/></g><path data-spark class="is-thin is-tone" d="M150 6v14M150 100v14M120 14l7 11M180 14l-7 11"/>',
    sukses: '<circle data-disc class="is-fill" cx="150" cy="60" r="52"/><circle data-draw="1" pathLength="1" cx="150" cy="60" r="52"/><path data-draw="2" pathLength="1" d="m127 62 16 16 31-33"/>',
  };
  const kind = ART[root.dataset.kind] ? root.dataset.kind : '404';
  root.insertAdjacentHTML('afterbegin', `<svg class="fms-result-art" viewBox="0 0 300 120" aria-hidden="true">${ART[kind]}</svg>`);
  const art = root.firstElementChild;

  if (kind === '404') {
    addEventListener('pointermove', event => {
      if (!art.isConnected || !+getComputedStyle(root).getPropertyValue('--motion')) return;
      const box = art.getBoundingClientRect();
      const [x, y] = [event.clientX - box.left - box.width / 2, event.clientY - box.top - box.height / 2];
      const far = Math.min(1, Math.hypot(x, y) / 160) / (Math.hypot(x, y) || 1);
      art.querySelector('[data-eye]').style.cssText = `--ex: ${x * far * 13}px; --ey: ${y * far * 19}px`;
    });
    art.addEventListener('click', () => art.classList.add('is-blink'));
    art.addEventListener('animationend', () => art.classList.remove('is-blink'));
  }
  if (kind === 'offline') {
    const check = () => {
      root.classList.toggle('is-online', navigator.onLine);
      if (navigator.onLine) root.dispatchEvent(new CustomEvent('fms:online', { bubbles: true }));
    };
    addEventListener('online', check);
    addEventListener('offline', check);
  }
}
},

/* Tur panduan */
'tour': document => {
for (const root of document.querySelectorAll('.fms-tour')) {
  const steps = [...root.querySelectorAll('li[data-target]')];
  const starter = root.querySelector('[data-start]');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { back: 'Back', skip: 'Skip', next: 'Next', done: 'Done', of: (a, b) => `Step ${a} of ${b}` } : { back: 'Kembali', skip: 'Lewati', next: 'Lanjut', done: 'Selesai', of: (a, b) => `Langkah ${a} dari ${b}` };
  const dialog = document.createElement('dialog');
  dialog.innerHTML = `<div class="fms-tour-light"></div><div class="fms-tour-card"><b tabindex="-1"></b><p></p><footer>${steps.map(() => '<i></i>').join('')}<button type="button"></button><button type="button"></button></footer></div>`;
  root.append(dialog);
  const [light, card] = dialog.children;
  const [title, text, foot] = card.children;
  const [back, next] = foot.querySelectorAll('button');
  let at = 0;

  const target = () => document.querySelector(steps[at].dataset.target);
  const place = still => {
    const box = target().getBoundingClientRect();
    const pad = 6;
    for (const el of [light, card]) el.classList.toggle('is-still', !!still);
    light.style.cssText = `width: ${box.width + pad * 2}px; height: ${box.height + pad * 2}px; transform: translate(${box.left - pad}px, ${box.top - pad}px)`;
    const above = box.bottom + card.offsetHeight + 30 > innerHeight && box.top > card.offsetHeight + 30;
    const middle = box.left + box.width / 2;
    const left = Math.min(Math.max(12, middle - card.offsetWidth / 2), innerWidth - card.offsetWidth - 12);
    card.classList.toggle('is-above', above);
    card.style.transform = `translate(${left}px, ${above ? box.top - card.offsetHeight - 22 : box.bottom + 22}px)`;
    card.style.setProperty('--tip', `${Math.min(Math.max(24, middle - left), card.offsetWidth - 24)}px`);
  };
  const show = (to, still) => {
    at = to;
    target().scrollIntoView({ block: 'nearest' });
    title.textContent = steps[at].querySelector('b').textContent;
    text.textContent = steps[at].querySelector('p').textContent;
    dialog.setAttribute('aria-label', words.of(at + 1, steps.length));
    foot.querySelectorAll('i').forEach((dot, i) => dot.classList.toggle('is-now', i === at));
    back.textContent = at ? words.back : words.skip;
    next.textContent = at === steps.length - 1 ? words.done : words.next;
    place(still);
    title.focus();
  };
  const end = finished => {
    dialog.close();
    // Remember it, so the tour is offered once. Storage can be blocked; that is fine.
    try {
      if (root.dataset.key) localStorage.setItem(root.dataset.key, 'selesai');
    } catch {}
    root.dispatchEvent(new CustomEvent('fms:tour', { bubbles: true, detail: { finished, step: at + 1 } }));
  };
  const start = () => {
    dialog.showModal();
    show(0, true);
  };

  starter?.addEventListener('click', start);
  back.addEventListener('click', () => (at ? show(at - 1) : end(false)));
  next.addEventListener('click', () => (at < steps.length - 1 ? show(at + 1) : end(true)));
  dialog.addEventListener('cancel', event => {
    event.preventDefault();
    end(false);
  });
  dialog.addEventListener('keydown', event => {
    if (event.key === 'ArrowRight') next.click();
    if (event.key === 'ArrowLeft' && at) back.click();
  });
  addEventListener('resize', () => dialog.open && place(true));
  addEventListener('scroll', () => dialog.open && place(true), { capture: true, passive: true });
  let seen = false;
  try {
    seen = !!localStorage.getItem(root.dataset.key);
  } catch {}
  if (root.hasAttribute('data-auto') && !seen) start();
}
},

/* Penampil gambar */
'lightbox': document => {
for (const root of document.querySelectorAll('.fms-photos')) {
  const thumbs = [...root.querySelectorAll('button')];
  const words = (root.closest('[lang]')?.lang || 'id').startsWith('en') ? ['Previous photo', 'Next photo', 'Close', 'Photo'] : ['Foto sebelumnya', 'Foto berikutnya', 'Tutup', 'Foto'];
  const icon = d => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${d}"/></svg>`;
  const dialog = Object.assign(document.createElement('dialog'), {
    innerHTML: `<figure><img alt=""></figure><nav><span></span><button type="button" data-close aria-label="${words[2]}">${icon('m6.5 6.5 11 11m0-11-11 11')}</button><button type="button" data-go="-1" aria-label="${words[0]}">${icon('m14.5 6-6 6 6 6')}</button><button type="button" data-go="1" aria-label="${words[1]}">${icon('m9.5 6 6 6-6 6')}</button><p aria-live="polite"></p></nav>`,
  });
  root.append(dialog);
  const [figure, nav] = dialog.children;
  const image = figure.firstElementChild;
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const lively = () => !calm.matches && +getComputedStyle(root).getPropertyValue('--motion') > 0;
  let at = 0;
  let view = { x: 0, y: 0, zoom: 1 };

  const move = (next = {}) => {
    view = { ...view, ...next };
    if (view.zoom <= 1.01) view.zoom = 1;
    // A zoomed photo never leaves the screen completely.
    const [w, h] = [image.offsetWidth * view.zoom, image.offsetHeight * view.zoom];
    if (view.zoom > 1) {
      const [mx, my] = [Math.max(0, (w - innerWidth) / 2 + 40), Math.max(0, (h - innerHeight) / 2 + 40)];
      view.x = Math.min(mx, Math.max(-mx, view.x));
      view.y = Math.min(my, Math.max(-my, view.y));
    }
    figure.classList.toggle('is-zoomed', view.zoom > 1);
    image.style.transform = `translate(${view.x}px, ${view.y}px) scale(${view.zoom})`;
    dialog.style.setProperty('--shade', view.zoom > 1 ? 1 : Math.max(0.2, 1 - Math.abs(view.y) / 420).toFixed(2));
  };
  const glide = next => {
    image.style.transition = calm.matches ? '' : 'transform .28s cubic-bezier(.3, 1.1, .4, 1)';
    move(next);
    setTimeout(() => (image.style.transition = ''), 300);
  };
  const paint = () => {
    const small = thumbs[at].querySelector('img');
    image.src = thumbs[at].dataset.full || small.currentSrc || small.src;
    image.alt = small.alt;
    nav.querySelector('span').textContent = `${at + 1} / ${thumbs.length}`;
    nav.querySelector('p').textContent = small.alt;
    dialog.setAttribute('aria-label', `${words[3]} ${at + 1} / ${thumbs.length}`);
    for (const button of nav.querySelectorAll('[data-go]')) button.hidden = thumbs.length < 2;
    move({ x: 0, y: 0, zoom: 1 });
  };

  /* The photo grows out of its thumbnail, crop included, and shrinks back into it. */
  const fly = (back, from = image.style.transform) => {
    const small = thumbs[at].getBoundingClientRect();
    image.style.transform = '';
    const big = image.getBoundingClientRect();
    const scale = Math.max(small.width / big.width, small.height / big.height);
    const [cutX, cutY] = [(big.width - small.width / scale) / 2, (big.height - small.height / scale) / 2];
    const there = {
      transform: `translate(${small.left + small.width / 2 - big.left - big.width / 2}px, ${small.top + small.height / 2 - big.top - big.height / 2}px) scale(${scale})`,
      clipPath: `inset(${cutY}px ${cutX}px round ${parseFloat(getComputedStyle(thumbs[at]).borderRadius) / scale}px)`,
    };
    const here = { transform: from || 'none', clipPath: 'inset(0 round 6px)' };
    const soft = lively();
    return image.animate(back ? [here, there] : [there, here], { duration: calm.matches ? 1 : back ? 240 : soft ? 420 : 240, easing: back || !soft ? 'cubic-bezier(.4, 0, .2, 1)' : 'cubic-bezier(.3, 1.25, .4, 1)' }).finished.catch(() => {});
  };
  const open = i => {
    at = i;
    paint();
    dialog.showModal();
    const start = () => fly(false, 'none');
    if (image.complete) start();
    else image.addEventListener('load', start, { once: true });
  };
  const close = async () => {
    dialog.style.setProperty('--shade', 0);
    await fly(true);
    dialog.close();
    move({ x: 0, y: 0, zoom: 1 });
    thumbs[at].focus({ preventScroll: true });
  };
  const go = (step, from = 0) => {
    if (thumbs.length < 2) return glide({ x: 0 });
    const ghost = image.cloneNode();
    ghost.alt = '';
    figure.append(ghost);
    at = (at + step + thumbs.length) % thumbs.length;
    paint();
    const time = { duration: calm.matches ? 1 : 300, easing: 'cubic-bezier(.3, 1, .4, 1)' };
    ghost.animate([{ transform: `translateX(${from}px)` }, { transform: `translateX(${-step * innerWidth}px)`, opacity: 0.3 }], time).finished.finally(() => ghost.remove());
    image.animate([{ transform: `translateX(${step * innerWidth + from}px)` }, { transform: 'none' }], time);
  };
  const zoomTo = (zoom, cx = innerWidth / 2, cy = innerHeight / 2) => {
    const box = figure.getBoundingClientRect();
    const [px, py] = [cx - box.left - box.width / 2, cy - box.top - box.height / 2];
    const ratio = zoom / view.zoom;
    return zoom <= 1 ? { x: 0, y: 0, zoom: 1 } : { x: px - (px - view.x) * ratio, y: py - (py - view.y) * ratio, zoom };
  };

  /* One finger pans, swipes or pulls the photo away; two fingers zoom. */
  const fingers = new Map();
  let start = null;
  const begin = () => {
    const [a, b] = [...fingers.values()];
    start = a && { a: { ...a }, view: { ...view }, gap: b ? Math.hypot(a.x - b.x, a.y - b.y) : 0, way: '' };
  };
  figure.addEventListener('pointerdown', event => {
    if (event.button) return;
    figure.setPointerCapture(event.pointerId);
    fingers.set(event.pointerId, { x: event.clientX, y: event.clientY });
    begin();
  });
  figure.addEventListener('pointermove', event => {
    if (!fingers.has(event.pointerId) || !start) return;
    fingers.set(event.pointerId, { x: event.clientX, y: event.clientY });
    const [a, b] = [...fingers.values()];
    if (b) {
      if (start.gap) move(zoomTo(Math.min(5, Math.max(1, (start.view.zoom * Math.hypot(a.x - b.x, a.y - b.y)) / start.gap)), (a.x + b.x) / 2, (a.y + b.y) / 2));
      return;
    }
    const [dx, dy] = [a.x - start.a.x, a.y - start.a.y];
    if (start.view.zoom > 1) return move({ x: start.view.x + dx, y: start.view.y + dy });
    if (!start.way && Math.hypot(dx, dy) > 8) {
      start.way = Math.abs(dx) > Math.abs(dy) ? 'x' : 'y';
      dialog.classList.add('is-dragging');
    }
    if (start.way) move(start.way === 'x' ? { x: dx } : { y: dy });
  });
  const lift = event => {
    if (!fingers.delete(event.pointerId) || !start) return;
    const { way } = start;
    dialog.classList.remove('is-dragging');
    if (fingers.size) return begin();
    start = null;
    if (view.zoom > 1 || !way) return;
    if (way === 'y' && Math.abs(view.y) > 110) close();
    else if (way === 'x' && Math.abs(view.x) > Math.min(110, innerWidth / 5)) go(view.x < 0 ? 1 : -1, view.x);
    else glide({ x: 0, y: 0 });
  };
  figure.addEventListener('dragstart', event => event.preventDefault()); // a mouse would pick up the picture itself
  figure.addEventListener('pointerup', lift);
  figure.addEventListener('pointercancel', lift);
  figure.addEventListener('dblclick', event => glide(view.zoom > 1 ? zoomTo(1) : zoomTo(2.5, event.clientX, event.clientY)));
  figure.addEventListener('wheel', event => {
    event.preventDefault();
    move(zoomTo(Math.min(5, Math.max(1, view.zoom * Math.exp(-event.deltaY / 400))), event.clientX, event.clientY));
  }, { passive: false });

  thumbs.forEach((thumb, i) => thumb.addEventListener('click', () => open(i)));
  nav.addEventListener('click', event => {
    const button = event.target.closest('button');
    if (button?.dataset.go) go(+button.dataset.go);
    else if (button) close();
  });
  dialog.addEventListener('keydown', event => {
    if (event.key === 'ArrowRight') go(1);
    if (event.key === 'ArrowLeft') go(-1);
    if (event.key === '+' || event.key === '=') glide(zoomTo(Math.min(5, view.zoom * 1.6)));
    if (event.key === '-') glide(zoomTo(view.zoom / 1.6));
    if (event.key === '0') glide(zoomTo(1));
  });
  dialog.addEventListener('cancel', event => {
    event.preventDefault();
    close();
  });
}
},

/* Banner pengumuman */
'banner': document => {
for (const root of document.querySelectorAll('.fms-banner')) {
  const list = root.querySelector('ul');
  const items = [...list.children];
  const words = (root.closest('[lang]')?.lang || 'id').startsWith('en') ? ['Previous announcement', 'Next announcement', 'Close announcements'] : ['Pengumuman sebelumnya', 'Pengumuman berikutnya', 'Tutup pengumuman'];
  const icon = d => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${d}"/></svg>`;
  // Changing one word in data-key shows the banner again to everyone.
  const seen = {
    get: () => {
      try {
        return root.dataset.key && localStorage.getItem(`fms-banner-${root.dataset.key}`);
      } catch {
        return null; // storage can be blocked
      }
    },
    set: () => {
      try {
        if (root.dataset.key) localStorage.setItem(`fms-banner-${root.dataset.key}`, 'tutup');
      } catch {}
    },
  };
  if (seen.get()) {
    root.hidden = true;
    root.style.display = 'none';
    continue;
  }

  let at = 0;
  const show = to => {
    at = (to + items.length) % items.length;
    items.forEach((item, i) => {
      item.classList.toggle('is-on', i === at);
      item.classList.toggle('is-past', i < at);
      item.inert = i !== at;
    });
    const count = root.querySelector('div span');
    if (count) count.textContent = `${at + 1}/${items.length}`;
  };
  list.classList.add('is-ready');
  if (items.length > 1) {
    root.insertAdjacentHTML('afterbegin', `<div><button type="button" aria-label="${words[0]}">${icon('m14.5 6-6 6 6 6')}</button><span aria-hidden="true"></span><button type="button" aria-label="${words[1]}">${icon('m9.5 6 6 6-6 6')}</button></div>`);
    const [back, next] = root.querySelectorAll('div button');
    back.addEventListener('click', () => show(at - 1));
    next.addEventListener('click', () => show(at + 1));
    list.setAttribute('aria-live', 'polite');
  }
  if (root.dataset.close !== 'off') {
    root.insertAdjacentHTML('beforeend', `<button type="button" aria-label="${words[2]}">${icon('m6.5 6.5 11 11m0-11-11 11')}</button>`);
    root.lastElementChild.addEventListener('click', () => {
      root.style.height = `${root.offsetHeight}px`;
      void root.offsetHeight;
      root.classList.add('is-gone');
      seen.set();
      setTimeout(() => (root.hidden = true), 300);
      root.dispatchEvent(new CustomEvent('fms:close', { bubbles: true }));
    });
  }
  show(0);
}
},

/* Persetujuan cookie */
'consent': document => {
for (const root of document.querySelectorAll('.fms-consent')) {
  const key = root.dataset.key || 'fms-consent';
  const options = [...root.querySelectorAll('input')];
  const choices = root.querySelector('fieldset');
  const adjust = root.querySelector('[value="atur"]');
  const save = (root.closest('[lang]')?.lang || 'id').startsWith('en') ? 'Save my choice' : 'Simpan pilihan';
  root.insertAdjacentHTML('afterbegin', '<svg class="fms-consent-cookie" viewBox="0 0 80 80" aria-hidden="true"><circle cx="40" cy="40" r="36"/><path d="M30 28h.01M46 42h.01M28 50h.01M50 24h.01M44 60h.01"/><g><circle cx="73" cy="22" r="15"/><circle cx="60" cy="8" r="10"/></g><g><circle cx="76" cy="54" r="14"/><circle cx="64" cy="69" r="11"/></g></svg>');
  const bites = root.querySelectorAll('.fms-consent-cookie g');
  const chew = () => options.filter(option => !option.disabled).forEach((option, i) => bites[i]?.classList.toggle('is-off', !choices.hidden && !option.checked));

  const finish = () => {
    const detail = Object.fromEntries(options.map(option => [option.name, option.checked]));
    try {
      localStorage.setItem(key, JSON.stringify({ ...detail, at: new Date().toISOString() }));
    } catch {} // storage can be blocked; the answer still counts for this visit
    root.classList.add('is-gone');
    setTimeout(() => (root.hidden = true), 260);
    // Load analytics or ads only after this event, and only when its value is true.
    root.dispatchEvent(new CustomEvent('fms:consent', { bubbles: true, detail }));
  };
  root.addEventListener('click', event => {
    const { value } = event.target.closest('button') ?? {};
    if (value === 'semua' || value === 'tolak') {
      for (const option of options) if (!option.disabled) option.checked = value === 'semua';
      finish();
    }
    if (value === 'atur') {
      choices.hidden = false;
      adjust.value = 'simpan';
      adjust.textContent = save;
      options.find(option => !option.disabled)?.focus();
      chew();
    }
    if (value === 'simpan') finish();
  });
  root.addEventListener('change', chew);

  try {
    const saved = JSON.parse(localStorage.getItem(key));
    if (saved && root.dataset.show !== 'always') {
      root.hidden = true;
      root.dispatchEvent(new CustomEvent('fms:consent', { bubbles: true, detail: saved }));
    }
  } catch {}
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
    button.setAttribute('aria-label', `Tambah mug keramik, sudah ${items}`);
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

/* Badge dan status */
'badge': document => {
/* Only the counter needs script: change data-count and the number updates, 99+ at most. */
for (const root of document.querySelectorAll('.fms-badge')) {
  const count = root.querySelector('[data-count]');
  if (!count) continue;
  const show = () => {
    const n = +count.dataset.count;
    count.textContent = n > 99 ? '99+' : n;
    count.hidden = !n;
    count.classList.remove('is-new');
    void count.offsetWidth;
    count.classList.add('is-new');
  };
  new MutationObserver(show).observe(count, { attributes: true, attributeFilter: ['data-count'] });
  // Demo: every press brings one more message.
  if ('add' in root.dataset) root.addEventListener('click', () => (count.dataset.count = +count.dataset.count + 1));
}
},

/* Avatar */
'avatar': document => {
for (const root of document.querySelectorAll('.fms-face')) {
  const name = root.dataset.name ?? '';
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const status = { on: english ? 'online' : 'aktif', away: english ? 'away' : 'sedang pergi', off: english ? 'offline' : 'tidak aktif' }[root.dataset.status];
  const photo = root.querySelector('img');
  const letters = Object.assign(document.createElement('span'), { ariaHidden: 'true', textContent: name.split(/\s+/).slice(0, 2).map(word => word[0]).join('').toUpperCase() });

  // Initials wait behind the photo and show when it fails to load.
  root.prepend(letters);
  photo?.addEventListener('error', () => photo.remove());
  // Inside a link or button the name is already written next to it.
  if (root.closest('a, button')) root.ariaHidden = 'true';
  else {
    root.setAttribute('role', 'img');
    root.ariaLabel = [name, status].filter(Boolean).join(', ');
  }
  // The same name always gets the same colour.
  root.dataset.hue = [...name].reduce((sum, letter) => (sum * 31 + letter.codePointAt(0)) % 997, 7) % 4;
}
},

/* Deskripsi */
'description': document => {
for (const root of document.querySelectorAll('.fms-desc')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  for (const value of root.querySelectorAll('[data-copy]')) {
    const text = value.textContent.trim();
    const label = value.previousElementSibling.textContent;
    const button = Object.assign(document.createElement('button'), { type: 'button', ariaLabel: `${english ? 'Copy' : 'Salin'} ${label}`, innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="8.5" y="8.5" width="11.5" height="11.5" rx="2.5"/><path d="M15.5 5.5V5A1.5 1.5 0 0 0 14 3.5H5.5a2 2 0 0 0-2 2V14A1.5 1.5 0 0 0 5 15.5"/></svg><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5"/></svg>' });
    value.append(button);
    let calm;
    button.addEventListener('click', async () => {
      await navigator.clipboard.writeText(text);
      button.classList.add('is-copied');
      button.ariaLabel = english ? 'Copied' : 'Tersalin';
      clearTimeout(calm);
      calm = setTimeout(() => {
        button.classList.remove('is-copied');
        button.ariaLabel = `${english ? 'Copy' : 'Salin'} ${label}`;
      }, 1600);
    });
  }
}
},

/* Kbd */
'kbd': document => {
for (const key of document.querySelectorAll('.fms-key')) {
  const name = (key.dataset.key ?? { Ctrl: 'Control', Cmd: 'Meta' }[key.textContent] ?? key.textContent).toLowerCase();
  const is = event => event.key.toLowerCase() === name;
  addEventListener('keydown', event => is(event) && key.classList.add('is-down'));
  addEventListener('keyup', event => (is(event) || event.key === 'Meta') && key.classList.remove('is-down'));
  addEventListener('blur', () => key.classList.remove('is-down'));
}
},

/* Blok kode */
'code-block': document => {
for (const root of document.querySelectorAll('.fms-code')) {
  const code = root.querySelector('code');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? ['Copy', 'Copied'] : ['Salin', 'Tersalin'];
  const lines = code.textContent.replace(/\n$/, '').split('\n');
  const signed = lines.some(line => /^[+-] /.test(line)); // a diff

  /* Three kinds are enough to read by: words of the language, text, and notes. */
  const RULES = /(\/\/.*|#(?!\w{3,8}\b).*|\/\*.*?\*\/|<!--.*?-->)|('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*"|`[^`]*`)|\b(export|import|from|function|return|const|let|var|if|else|for|while|of|in|new|throw|class|extends|async|await|final|void|true|false|null|SELECT|FROM|WHERE|def|public|private|static)\b/g;
  const paint = line => {
    const row = document.createElement('span');
    let at = 0;
    for (const hit of line.matchAll(RULES)) {
      row.append(line.slice(at, hit.index), Object.assign(document.createElement(hit[1] ? 'i' : hit[2] ? 'u' : 'b'), { textContent: hit[0] }));
      at = hit.index + hit[0].length;
    }
    row.append(line.slice(at) || (at ? '' : ' '));
    if (signed && line.startsWith('+ ')) row.className = 'is-plus';
    if (signed && line.startsWith('- ')) row.className = 'is-minus';
    return row;
  };
  code.replaceChildren(...lines.map(paint));
  const pre = root.querySelector('pre');
  pre.setAttribute('role', 'region');
  pre.setAttribute('aria-label', root.querySelector('figcaption').textContent);

  const button = Object.assign(document.createElement('button'), { type: 'button', innerHTML: `<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="8.5" y="8.5" width="11.5" height="11.5" rx="2.5"/><path d="M15.5 5.5V5A1.5 1.5 0 0 0 14 3.5H5.5a2 2 0 0 0-2 2V14A1.5 1.5 0 0 0 5 15.5"/></svg><span>${words[0]}</span>` });
  button.lastChild.setAttribute('aria-live', 'polite');
  root.querySelector('figcaption').append(button);
  let calm;
  button.addEventListener('click', async () => {
    // A diff copies as the finished code: without removed lines and signs.
    await navigator.clipboard.writeText(lines.filter(line => !signed || !line.startsWith('- ')).map(line => (signed ? line.replace(/^\+ /, '  ') : line)).join('\n'));
    button.classList.add('is-copied');
    button.lastChild.textContent = words[1];
    clearTimeout(calm);
    calm = setTimeout(() => {
      button.classList.remove('is-copied');
      button.lastChild.textContent = words[0];
    }, 1600);
  });
}
},

/* Feed aktivitas */
'feed': document => {
for (const root of document.querySelectorAll('.fms-feed')) {
  const list = root.querySelector('ol');
  const ICON = { ok: 'm5 12.5 4.5 4.5L19 7.5', note: 'M4.5 6.5A2 2 0 0 1 6.500 4.500h11a2 2 0 0 1 2 2v7.500a2 2 0 0 1-2 2H11l-4.500 3.500V16a2 2 0 0 1-2-2z', file: 'M12 19V6M6.500 11.500 12 6l5.500 5.500' };
  const dress = item => item.insertAdjacentHTML('afterbegin', `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${ICON[item.dataset.kind] ?? ICON.note}"/></svg>`);
  [...list.children].forEach(dress);
  const log = Object.assign(document.createElement('div'), { role: 'log' }); // new entries are read out, old ones are not
  list.replaceWith(log);
  log.append(list);

  /* Send new activity here: { who, text, quote, time, kind } */
  root.addEventListener('fms:add', event => {
    const { who, text, quote, time, kind = 'note' } = event.detail;
    const item = Object.assign(document.createElement('li'), { className: 'is-new' });
    const line = document.createElement('p');
    item.dataset.kind = kind;
    line.append(Object.assign(document.createElement('b'), { textContent: who }), ` ${text}`);
    item.append(line);
    if (quote) item.append(Object.assign(document.createElement('blockquote'), { textContent: quote }));
    item.append(Object.assign(document.createElement('time'), { textContent: time }));
    dress(item);
    list.prepend(item);
    item.style.setProperty('--h', item.offsetHeight);
  });
}
},

/* Chat */
'chat': document => {
for (const root of document.querySelectorAll('.fms-chat')) {
  const list = root.querySelector('ol');
  const form = root.querySelector('form');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const box = Object.assign(document.createElement('div'), { className: 'fms-chat-log', role: 'log', tabIndex: 0, ariaLabel: root.querySelector('header b').textContent });
  list.replaceWith(box);
  box.append(list);

  const who = item => ('mine' in item.dataset ? '' : item.dataset.name);
  /* Messages from one person stand together: name on the first, time on the last. */
  const group = () => {
    const items = [...list.children];
    items.forEach((item, i) => {
      item.classList.toggle('is-first', !items[i - 1] || who(items[i - 1]) !== who(item));
      item.classList.toggle('is-last', !items[i + 1] || who(items[i + 1]) !== who(item));
    });
  };
  const add = ({ text, name, mine, time }) => {
    const near = box.scrollHeight - box.scrollTop - box.clientHeight < 80;
    const item = Object.assign(document.createElement('li'), { className: 'is-new' });
    if (mine) item.dataset.mine = '';
    else item.dataset.name = name;
    const now = new Intl.DateTimeFormat(english ? 'en' : 'id', { hour: '2-digit', minute: '2-digit', hour12: false }).format(new Date());
    item.append(Object.assign(document.createElement('p'), { textContent: text }), Object.assign(document.createElement('time'), { textContent: time ?? now }));
    list.append(item);
    group();
    // Someone reading older messages is not pulled down.
    if (near || mine) box.scrollTo({ top: box.scrollHeight, behavior: matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth' });
  };
  const typing = name => {
    list.querySelector('.is-typing')?.remove();
    if (!name) return group();
    const item = Object.assign(document.createElement('li'), { className: 'is-typing is-new', innerHTML: '<p><i></i><i></i><i></i></p>', ariaLabel: `${name} ${english ? 'is typing' : 'sedang mengetik'}` });
    item.dataset.name = name;
    list.append(item);
    group();
    box.scrollTop = box.scrollHeight;
  };

  form.addEventListener('submit', event => {
    event.preventDefault();
    const input = form.querySelector('input');
    const text = input.value.trim();
    input.focus();
    if (!text) return;
    input.value = '';
    add({ text, mine: true });
    root.dispatchEvent(new CustomEvent('fms:send', { bubbles: true, detail: text }));
  });
  /* From your server: dispatch fms:message { text, name, time } or fms:typing with a name. */
  root.addEventListener('fms:message', event => {
    typing();
    add(event.detail);
  });
  root.addEventListener('fms:typing', event => typing(event.detail));

  if ('demo' in root.dataset)
    root.addEventListener('fms:send', () => {
      setTimeout(() => typing('Sinta'), 700);
      setTimeout(() => {
        typing();
        add({ text: english ? 'Got it, thank you.' : 'Oke, terima kasih.', name: 'Sinta' });
      }, 2300);
    });
  group();
  box.scrollTop = box.scrollHeight;
}
},

/* Tree view */
'tree-view': document => {
for (const root of document.querySelectorAll('.fms-tree')) {
  const FOLDER = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3.5 17V7A2.5 2.5 0 0 1 6 4.5h3.5l2 2.5H18A2.5 2.5 0 0 1 20.5 9.5"/><path class="fms-tree-lid" d="M3.5 17A2.5 2.5 0 0 0 6 19.5h12a2.5 2.5 0 0 0 2.5-2.5V9.5h-17z"/></svg>';
  const FILE = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M7 3.5h7l4.5 4.5V18A2.5 2.5 0 0 1 16 20.5H7A2.5 2.5 0 0 1 4.5 18V6A2.5 2.5 0 0 1 7 3.5zM13.5 4v4.5H18"/></svg>';
  root.setAttribute('role', 'tree');

  const dress = (list, deep) => {
    if (list !== root) list.setAttribute('role', 'group');
    for (const item of [...list.children]) {
      const inner = item.querySelector('ul');
      const link = [...item.children].find(el => el.tagName === 'A');
      const row = link ?? document.createElement('div');
      const label = document.createElement('span');
      label.textContent = (link ?? item.firstChild).textContent.trim();
      if (!link) item.firstChild.remove();
      row.className = 'fms-tree-row';
      row.replaceChildren(label);
      row.insertAdjacentHTML('afterbegin', inner ? FOLDER : FILE);
      if (link) link.tabIndex = -1;
      item.prepend(row);
      item.style.setProperty('--deep', deep);
      item.setAttribute('role', 'treeitem');
      item.setAttribute('aria-label', label.textContent);
      item.tabIndex = -1;
      if (link?.hasAttribute('aria-current')) item.setAttribute('aria-selected', true);
      if (!inner) continue;
      item.setAttribute('aria-expanded', 'open' in item.dataset);
      const branch = Object.assign(document.createElement('div'), { className: 'fms-tree-branch', role: 'none' });
      inner.replaceWith(branch);
      branch.append(inner);
      dress(inner, deep + 1);
    }
  };
  dress(root, 0);
  const all = [...root.querySelectorAll('[role="treeitem"]')];
  const parent = item => item.parentElement.closest('[role="treeitem"]');
  const open = item => item.getAttribute('aria-expanded') === 'true';
  const shown = () => all.filter(item => {
    for (let up = parent(item); up; up = parent(up)) if (!open(up)) return false;
    return true;
  });
  const focus = item => {
    for (const other of all) other.tabIndex = other === item ? 0 : -1;
    item.focus();
  };
  const fold = (item, on) => {
    item.setAttribute('aria-expanded', on);
    root.dispatchEvent(new CustomEvent('fms:fold', { bubbles: true, detail: { name: item.ariaLabel, open: on } }));
  };
  const pick = item => {
    if (item.hasAttribute('aria-expanded')) return fold(item, !open(item));
    for (const other of all) {
      other.toggleAttribute('aria-selected', false);
      other.firstElementChild.removeAttribute('aria-current');
    }
    item.setAttribute('aria-selected', true);
    item.firstElementChild.setAttribute('aria-current', 'true');
  };

  (root.querySelector('[aria-selected]') ?? all[0]).tabIndex = 0;
  root.addEventListener('click', event => {
    const item = event.target.closest('.fms-tree-row')?.parentElement;
    if (!item) return;
    focus(item);
    pick(item);
  });
  root.addEventListener('keydown', event => {
    const item = event.target.closest('[role="treeitem"]');
    const list = shown();
    const at = list.indexOf(item);
    const go = {
      ArrowDown: () => list[at + 1],
      ArrowUp: () => list[at - 1],
      Home: () => list[0],
      End: () => list.at(-1),
      ArrowRight: () => (item.hasAttribute('aria-expanded') && !open(item) ? fold(item, true) : open(item) && list[at + 1]),
      ArrowLeft: () => (open(item) ? fold(item, false) : parent(item)),
      Enter: () => (item.firstElementChild.tagName === 'A' ? item.firstElementChild.click() : pick(item)),
      ' ': () => pick(item),
      '*': () => [...item.parentElement.children].forEach(other => other.hasAttribute('aria-expanded') && fold(other, true)),
    }[event.key] ?? (/^[\p{L}\d]$/u.test(event.key) && !event.ctrlKey && !event.metaKey ? () => [...list.slice(at + 1), ...list.slice(0, at)].find(other => other.ariaLabel.toLowerCase().startsWith(event.key.toLowerCase())) : null);
    if (!go) return;
    event.preventDefault();
    const next = go();
    if (next?.focus) focus(next);
  });
}
},

/* Data table */
'data-table': document => {
for (const root of document.querySelectorAll('.fms-data')) {
  const table = root.querySelector('table');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const locale = english ? 'en' : 'id';
  const words = english
    ? { find: 'Search', all: name => `All ${name.toLowerCase()}`, size: 'Rows', of: (a, b, n) => `${a}\u2013${b} of ${n}`, none: 'No rows match. Change the search or the filter.', prev: 'Previous page', next: 'Next page', every: 'Select every row on this page', one: name => `Select ${name}`, picked: n => `${n} selected`, clear: 'Clear', fail: 'Could not load the data.' }
    : { find: 'Cari', all: name => `Semua ${name.toLowerCase()}`, size: 'Baris', of: (a, b, n) => `${a}\u2013${b} dari ${n}`, none: 'Tidak ada baris yang cocok. Ubah pencarian atau filternya.', prev: 'Halaman sebelumnya', next: 'Halaman berikutnya', every: 'Pilih semua baris di halaman ini', one: name => `Pilih ${name}`, picked: n => `${n} dipilih`, clear: 'Batal pilih', fail: 'Data gagal dimuat.' };
  const icon = d => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${d}"/></svg>`;
  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const columns = [...table.querySelectorAll('thead th')].map(head => ({ head, key: head.dataset.key, name: head.textContent.trim(), type: head.dataset.type, filter: 'filter' in head.dataset }));
  const read = row => Object.assign(Object.fromEntries(columns.map((column, i) => [column.key, column.type === 'number' ? +row.cells[i].textContent : row.cells[i].textContent.trim()])), { tones: columns.map((_, i) => row.cells[i].dataset.tone) });
  let rows = [...table.tBodies[0].rows].map(read);
  let total = rows.length;
  const server = 'server' in root.dataset; // the server searches, sorts and pages
  const state = { query: '', sort: null, dir: 1, page: 0, size: +root.dataset.size || 10, filters: {} };
  const picked = new Set(); // values of the first column

  const show = (value, type) => {
    if (type === 'number') return new Intl.NumberFormat(locale).format(value);
    if (type === 'date') return new Intl.DateTimeFormat(locale, { day: 'numeric', month: 'short', year: 'numeric' }).format(new Date(`${value}T00:00`));
    return value;
  };
  const tick = (label, on) => {
    const box = make('input', { type: 'checkbox', checked: on, ariaLabel: label });
    return box;
  };

  /* ---------- parts around the table ---------- */
  const find = make('input', { type: 'search', placeholder: words.find, ariaLabel: words.find });
  const title = make('b', { textContent: table.caption.textContent });
  const top = make('div', { className: 'fms-data-top' }, title, find);
  for (const column of columns.filter(column => column.filter)) {
    const list = make('select', { ariaLabel: column.name }, make('option', { value: '', textContent: words.all(column.name) }), ...[...new Set(rows.map(row => row[column.key]))].map(value => make('option', { value, textContent: value })));
    list.addEventListener('change', () => {
      state.filters[column.key] = list.value;
      load(true);
    });
    top.append(list);
  }
  const wrap = make('div', { className: 'fms-data-wrap', tabIndex: 0, role: 'region', ariaLabel: title.textContent });
  const every = tick(words.every, false);
  const count = make('span', { ariaLive: 'polite' });
  const prev = make('button', { type: 'button', ariaLabel: words.prev, innerHTML: icon('m14.5 6-6 6 6 6') });
  const next = make('button', { type: 'button', ariaLabel: words.next, innerHTML: icon('m9.5 6 6 6-6 6') });
  const size = make('select', {}, ...[...new Set([state.size, 10, 25, 50])].sort((a, b) => a - b).map(n => make('option', { value: n, textContent: n, selected: n === state.size })));
  const foot = make('div', { className: 'fms-data-foot' }, make('label', {}, words.size, size), count, prev, next);
  const bulk = root.querySelector('[data-bulk]');
  table.caption.remove();
  table.setAttribute('aria-label', title.textContent);
  table.before(top, wrap);
  wrap.append(table);
  wrap.after(foot);
  table.tHead.rows[0].prepend(make('th', {}, every));
  for (const { head, name, type } of columns) {
    if (type === 'number') head.dataset.num = '';
    head.replaceChildren(make('button', { type: 'button', innerHTML: `${name}${icon('M12 19V5M6 11l6-6 6 6')}` }));
  }
  const said = make('span', { role: 'status' });
  if (bulk) {
    bulk.prepend(said);
    bulk.append(make('button', { type: 'button', textContent: words.clear, value: '' }));
  }

  /* ---------- data ---------- */
  const matching = () => {
    const query = state.query.trim().toLowerCase();
    const list = rows.filter(row => Object.entries(state.filters).every(([key, value]) => !value || row[key] === value) && (!query || columns.some(({ key, type }) => `${row[key]} ${show(row[key], type)}`.toLowerCase().includes(query))));
    if (!state.sort) return list;
    const order = new Intl.Collator(locale, { numeric: true });
    return list.sort((a, b) => state.dir * (typeof a[state.sort] === 'number' ? a[state.sort] - b[state.sort] : order.compare(a[state.sort], b[state.sort])));
  };
  const marks = () => {
    const boxes = [...table.tBodies[0].querySelectorAll('input')];
    const on = boxes.filter(box => box.checked).length;
    every.checked = on > 0 && on === boxes.length;
    every.indeterminate = on > 0 && on < boxes.length;
    root.classList.toggle('is-picking', !!bulk && picked.size > 0);
    if (picked.size) said.textContent = words.picked(picked.size);
    if (bulk) bulk.inert = !picked.size;
    foot.inert = !!bulk && picked.size > 0;
  };
  const draw = message => {
    const list = server ? rows : matching();
    if (!server) total = list.length;
    const pages = Math.max(1, Math.ceil(total / state.size));
    state.page = Math.min(state.page, pages - 1);
    const from = state.page * state.size;
    const part = server ? list : list.slice(from, from + state.size);
    const id = columns[0].key;
    table.tBodies[0].replaceChildren(...part.map(row => {
      const line = make('tr', {}, make('td', {}, tick(words.one(row[id]), picked.has(row[id]))));
      line.dataset.id = row[id];
      line.setAttribute('aria-selected', picked.has(row[id]));
      columns.forEach(({ key, type, filter }, i) => {
        const text = show(row[key], type);
        const cell = make('td', {}, filter ? make('span', { className: 'fms-data-tag', textContent: text }) : text);
        if (type === 'number') cell.dataset.num = '';
        if (row.tones?.[i]) cell.dataset.tone = row.tones[i];
        line.append(cell);
      });
      return line;
    }));
    if (!part.length) {
      const cell = make('td', { colSpan: columns.length + 1, className: 'fms-data-none', textContent: message ?? words.none });
      table.tBodies[0].append(make('tr', {}, cell));
    }
    count.textContent = total ? words.of(from + 1, from + part.length, total) : '';
    prev.disabled = !state.page;
    next.disabled = state.page >= pages - 1;
    for (const { head, key } of columns) {
      if (key === state.sort) head.setAttribute('aria-sort', state.dir > 0 ? 'ascending' : 'descending');
      else head.removeAttribute('aria-sort');
    }
    marks();
  };
  let ask = 0;
  let pause;
  /* With data-server, answer the event: event.detail.until(fetch(...).then(r => r.json())) giving { rows, total }. */
  const load = async (first, wait = 0) => {
    if (first) state.page = 0;
    clearTimeout(pause);
    if (!server) return draw();
    pause = setTimeout(async () => {
      const mine = ++ask;
      let answer;
      root.dispatchEvent(new CustomEvent('fms:query', { bubbles: true, detail: { ...state, filters: { ...state.filters }, until: promise => (answer = promise) } }));
      if (!answer) return;
      root.setAttribute('aria-busy', true);
      let failed;
      try {
        const data = await answer;
        if (mine !== ask) return; // a newer question is on its way
        ({ rows, total } = data);
      } catch {
        if (mine !== ask) return;
        [rows, total, failed] = [[], 0, words.fail];
      }
      root.removeAttribute('aria-busy');
      draw(failed);
    }, wait);
  };

  find.addEventListener('input', () => {
    state.query = find.value;
    load(true, 250);
  });
  size.addEventListener('change', () => {
    state.size = +size.value;
    load(true);
  });
  const turn = step => {
    state.page += step;
    wrap.scrollTop = 0;
    load();
  };
  prev.addEventListener('click', () => turn(-1));
  next.addEventListener('click', () => turn(1));
  table.tHead.addEventListener('click', event => {
    const column = columns.find(({ head }) => head === event.target.closest('button')?.parentElement);
    if (!column) return;
    // Up, down, then back to the original order.
    if (state.sort !== column.key) Object.assign(state, { sort: column.key, dir: 1 });
    else if (state.dir > 0) state.dir = -1;
    else state.sort = null;
    load(true);
  });
  const pick = (box, on) => {
    const line = box.closest('tr');
    box.checked = on;
    picked[on ? 'add' : 'delete'](line.dataset.id);
    line.setAttribute('aria-selected', on);
  };
  let last;
  table.addEventListener('click', event => {
    const box = event.target.closest('input[type="checkbox"]');
    if (!box) return;
    const boxes = [...table.tBodies[0].querySelectorAll('input')];
    if (box === every) boxes.forEach(each => pick(each, every.checked));
    else {
      // Shift picks everything between two ticks.
      const [a, b] = [boxes.indexOf(last), boxes.indexOf(box)];
      const range = event.shiftKey && a >= 0 ? boxes.slice(Math.min(a, b), Math.max(a, b) + 1) : [box];
      range.forEach(each => pick(each, box.checked));
      last = box;
    }
    marks();
    root.dispatchEvent(new CustomEvent('fms:select', { bubbles: true, detail: [...picked] }));
  });
  bulk?.addEventListener('click', event => {
    const button = event.target.closest('button');
    if (!button) return;
    if (button.value) root.dispatchEvent(new CustomEvent('fms:bulk', { bubbles: true, detail: { action: button.value, rows: [...picked] } }));
    picked.clear();
    draw();
    every.focus({ preventScroll: true });
  });
  wrap.addEventListener('scroll', () => wrap.classList.toggle('is-moved', wrap.scrollLeft > 2), { passive: true });
  draw();
  if (server) load();
}
},

/* Kanban */
'kanban': document => {
for (const root of document.querySelectorAll('.fms-kanban')) {
  const columns = [...root.querySelectorAll('section')];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { help: 'Press Space to lift, arrows to move, Space to drop, Escape to cancel.', lift: 'Lifted.', at: (column, n, all) => `${column}, position ${n} of ${all}.`, drop: 'Dropped.', back: 'Cancelled.', full: column => `${column} is full.` }
    : { help: 'Tekan Spasi untuk mengangkat, panah untuk memindah, Spasi lagi untuk meletakkan, Escape untuk batal.', lift: 'Diangkat.', at: (column, n, all) => `${column}, urutan ${n} dari ${all}.`, drop: 'Diletakkan.', back: 'Dibatalkan.', full: column => `${column} sudah penuh.` };
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const lively = !still && +getComputedStyle(root).getPropertyValue('--motion') > 0;
  const say = Object.assign(document.createElement('div'), { className: 'fms-kanban-say', role: 'status' });
  root.append(say);
  const title = column => column.querySelector('h3').firstChild.textContent.trim();
  const list = column => column.querySelector('ul');
  for (const column of columns) {
    column.querySelector('h3').append(document.createElement('span'));
    column.setAttribute('aria-label', title(column));
  }
  for (const card of root.querySelectorAll('li')) {
    card.tabIndex = 0;
    card.setAttribute('aria-roledescription', words.help);
  }
  const count = () => {
    for (const column of columns) {
      const n = list(column).children.length;
      column.querySelector('h3 span').textContent = column.dataset.max ? `${n}/${column.dataset.max}` : n;
    }
  };
  const full = (column, card) => column.dataset.max && !list(column).contains(card) && list(column).children.length >= +column.dataset.max;

  /* Everything that shifts glides from where it was. */
  const glide = change => {
    const cards = [...root.querySelectorAll('li')];
    const before = new Map(cards.map(card => [card, card.getBoundingClientRect()]));
    change();
    if (still) return;
    for (const card of cards) {
      const [a, b] = [before.get(card), card.getBoundingClientRect()];
      if (Math.abs(a.x - b.x) + Math.abs(a.y - b.y) > 1) card.animate([{ transform: `translate(${a.x - b.x}px, ${a.y - b.y}px)` }, { transform: 'none' }], { duration: lively ? 340 : 160, easing: lively ? 'cubic-bezier(.3, 1.3, .4, 1)' : 'ease-out' });
    }
  };
  const done = (card, from) => {
    const column = card.closest('section');
    count();
    if (column === from.column && from.index === [...list(column).children].indexOf(card)) return;
    root.dispatchEvent(new CustomEvent('fms:move', { bubbles: true, detail: { card: card.dataset.value, to: column.dataset.value, index: [...list(column).children].indexOf(card) } }));
  };
  const place = card => ({ column: card.closest('section'), index: [...card.parentElement.children].indexOf(card), next: card.nextElementSibling });

  /* ---------- pointer ---------- */
  root.addEventListener('pointerdown', event => {
    const card = event.target.closest('li');
    if (!card || event.button) return;
    const start = { x: event.clientX, y: event.clientY };
    let ghost;
    let from;
    let tilt = 0;
    let lastX = start.x;
    let box;
    const lift = () => {
      from = place(card);
      box = card.getBoundingClientRect();
      ghost = Object.assign(document.createElement('div'), { className: 'fms-kanban-card', innerHTML: card.innerHTML, ariaHidden: 'true' });
      ghost.style.width = `${box.width}px`;
      root.append(ghost);
      if (ghost.showPopover) {
        ghost.popover = 'manual';
        ghost.showPopover(); // above everything, and free of clipping parents
      }
      card.classList.add('is-gap');
      root.setPointerCapture(event.pointerId);
      move(start);
    };
    const move = ({ x, y }) => {
      tilt = tilt * 0.8 + Math.max(-9, Math.min(9, (x - lastX) * 0.7)) * 0.2;
      lastX = x;
      ghost.style.transform = `translate(${box.x + x - start.x}px, ${box.y + y - start.y}px) rotate(${lively ? tilt : 0}deg)`;
      const middle = { x: box.x + x - start.x + box.width / 2, y: box.y + y - start.y + box.height / 2 };
      const column = columns.find(each => {
        const r = each.getBoundingClientRect();
        return middle.x >= r.left && middle.x <= r.right;
      });
      for (const each of columns) {
        each.classList.toggle('is-over', each === column && !full(column, card));
        each.classList.toggle('is-full', each === column && !!full(column, card));
      }
      if (!column || full(column, card)) return;
      const next = [...list(column).children].filter(other => other !== card).find(other => {
        const r = other.getBoundingClientRect();
        return middle.y < r.top + r.height / 2;
      });
      if (card.parentElement === list(column) && card.nextElementSibling === (next ?? null)) return;
      glide(() => list(column).insertBefore(card, next ?? null));
      count();
    };
    const over = async back => {
      clearTimeout(hold);
      for (const [type, handler] of handlers) root.removeEventListener(type, handler);
      if (!ghost) return;
      if (back) glide(() => list(from.column).insertBefore(card, from.next));
      for (const column of columns) column.classList.remove('is-over', 'is-full');
      const to = card.getBoundingClientRect();
      if (!still) await ghost.animate([{}, { transform: `translate(${to.x}px, ${to.y}px)` }], { duration: lively ? 300 : 130, easing: lively ? 'cubic-bezier(.3, 1.4, .5, 1)' : 'ease-out' }).finished.catch(() => {});
      ghost.remove();
      card.classList.remove('is-gap');
      if (!back) done(card, from);
      else count();
    };
    // A finger must rest for a moment, so scrolling still works.
    const touch = event.pointerType !== 'mouse';
    const hold = touch ? setTimeout(lift, 260) : 0;
    const handlers = Object.entries({
      pointermove(e) {
        const far = Math.hypot(e.clientX - start.x, e.clientY - start.y);
        if (!ghost && touch && far > 8) return over();
        if (!ghost && !touch && far > 5) lift();
        if (ghost) move({ x: e.clientX, y: e.clientY });
      },
      pointerup: () => over(),
      pointercancel: () => over(true),
      touchmove: e => ghost && e.preventDefault(),
    });
    for (const [type, handler] of handlers) root.addEventListener(type, handler, { passive: false });
  });
  root.addEventListener('contextmenu', event => event.pointerType === 'touch' && event.preventDefault());

  /* ---------- keyboard ---------- */
  let held = null;
  const drop = back => {
    const { card, from } = held;
    held = null;
    card.classList.remove('is-held');
    if (back) glide(() => list(from.column).insertBefore(card, from.next));
    say.textContent = back ? words.back : words.drop;
    if (back) count();
    else done(card, from);
    card.focus();
  };
  root.addEventListener('keydown', event => {
    const card = event.target.closest('li');
    if (!card) return;
    const here = () => words.at(title(card.closest('section')), [...card.parentElement.children].indexOf(card) + 1, card.parentElement.children.length);
    if (event.key === ' ' || event.key === 'Enter') {
      event.preventDefault();
      if (held) return drop();
      held = { card, from: place(card) };
      card.classList.add('is-held');
      say.textContent = `${words.lift} ${here()} ${words.help}`;
      return;
    }
    if (!held) return;
    if (event.key === 'Escape') {
      event.stopPropagation();
      return drop(true);
    }
    const step = { ArrowUp: [0, -1], ArrowDown: [0, 1], ArrowLeft: [-1, 0], ArrowRight: [1, 0] }[event.key];
    if (!step) return;
    event.preventDefault();
    const at = columns.indexOf(card.closest('section'));
    const column = columns[at + step[0]];
    if (!column) return;
    if (full(column, card)) return (say.textContent = words.full(title(column)));
    const others = [...list(column).children].filter(other => other !== card);
    const index = step[0] ? Math.min([...card.parentElement.children].indexOf(card), others.length) : Math.max(0, Math.min(others.length, [...card.parentElement.children].indexOf(card) + step[1]));
    glide(() => list(column).insertBefore(card, others[index] ?? null));
    card.focus();
    card.scrollIntoView({ block: 'nearest', inline: 'nearest' });
    count();
    say.textContent = here();
  });
  root.addEventListener('focusout', event => held && !event.relatedTarget?.closest?.('.fms-kanban') && setTimeout(() => held && root.getRootNode().activeElement !== held.card && drop()));
  count();
}
},

/* Kalender acara */
'event-calendar': document => {
for (const root of document.querySelectorAll('.fms-agenda')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const locale = english ? 'en' : 'id';
  const words = english ? { prev: 'Previous month', next: 'Next month', today: 'Today', more: n => `+${n} more`, none: 'Nothing planned.', all: 'All day', events: n => `${n} event${n > 1 ? 's' : ''}` } : { prev: 'Bulan sebelumnya', next: 'Bulan berikutnya', today: 'Hari ini', more: n => `+${n} lagi`, none: 'Tidak ada acara.', all: 'Sepanjang hari', events: n => `${n} acara` };
  const format = options => new Intl.DateTimeFormat(locale, options);
  const names = { month: format({ month: 'long', year: 'numeric' }), day: format({ weekday: 'long', day: 'numeric', month: 'long' }), week: format({ weekday: 'short' }) };
  const iso = date => `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
  const real = text => new Date(`${text}T00:00`);
  const shift = (date, days) => new Date(date.getFullYear(), date.getMonth(), date.getDate() + days);
  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const source = root.querySelector('ul');
  /* Longer events come first, so they keep the same line in every cell. */
  const events = [...source.children].map(li => ({ text: li.textContent.trim(), from: li.dataset.date, to: li.dataset.until ?? li.dataset.date, time: li.dataset.time ?? '', tone: li.dataset.tone })).sort((a, b) => (b.to > b.from) - (a.to > a.from) || a.time.localeCompare(b.time));
  const on = day => events.filter(event => event.from <= day && event.to >= day);
  const today = root.dataset.today ?? iso(new Date());
  let picked = today;
  let month = real(`${root.dataset.month ?? today.slice(0, 7)}-01`);

  const icon = d => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${d}"/></svg>`;
  const title = make('h3', { ariaLive: 'polite' });
  const prev = make('button', { type: 'button', ariaLabel: words.prev, innerHTML: icon('m14.5 6-6 6 6 6') });
  const next = make('button', { type: 'button', ariaLabel: words.next, innerHTML: icon('m9.5 6 6 6-6 6') });
  const now = make('button', { type: 'button', textContent: words.today });
  const grid = make('div', { className: 'fms-agenda-grid', role: 'grid' });
  const day = make('div', { className: 'fms-agenda-day' });
  source.replaceWith(make('header', {}, title, now, prev, next), grid, day);

  const detail = () => {
    const list = on(picked);
    day.replaceChildren(make('h4', { textContent: names.day.format(real(picked)) }), list.length ? make('ul', {}, ...list.map(event => {
      const row = make('li', {}, make('time', { textContent: event.time || words.all }), make('b', { textContent: event.text }));
      if (event.tone) row.dataset.tone = event.tone;
      return row;
    })) : make('p', { textContent: words.none }));
  };
  const cell = date => {
    const key = iso(date);
    const list = on(key);
    const button = make('button', { type: 'button', role: 'gridcell', tabIndex: key === picked ? 0 : -1, ariaLabel: [names.day.format(date), list.length && words.events(list.length), ...list.map(event => event.text)].filter(Boolean).join(', ') }, make('b', { textContent: date.getDate() }));
    button.dataset.day = key;
    button.setAttribute('aria-selected', key === picked);
    button.classList.toggle('is-out', date.getMonth() !== month.getMonth());
    button.classList.toggle('is-today', key === today);
    const room = list.length > 2 ? 1 : 2;
    for (const event of list.slice(0, room)) {
      const long = event.to > event.from;
      const start = event.from === key || date.getDay() === 1;
      const chip = make('i', { textContent: long && !start ? '\u00a0' : event.text, className: long ? `is-long ${event.from === key ? 'is-first' : ''} ${event.to === key ? 'is-last' : ''}` : '' });
      if (event.tone) chip.dataset.tone = event.tone;
      button.append(chip);
    }
    if (list.length > room) button.append(make('small', { textContent: words.more(list.length - room) }));
    return button;
  };
  const draw = dir => {
    title.textContent = names.month.format(month);
    grid.setAttribute('aria-label', title.textContent);
    const first = shift(month, -((month.getDay() + 6) % 7));
    const weeks = Math.ceil((((month.getDay() + 6) % 7) + new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate()) / 7);
    const row = (...kids) => make('div', { role: 'row' }, ...kids);
    grid.replaceChildren(row(...Array.from({ length: 7 }, (_, i) => make('span', { role: 'columnheader', textContent: names.week.format(shift(first, i)) }))), ...Array.from({ length: weeks }, (_, w) => row(...Array.from({ length: 7 }, (_, d) => cell(shift(first, w * 7 + d))))));
    if (!grid.querySelector('[tabindex="0"]')) grid.querySelector('button:not(.is-out)').tabIndex = 0;
    detail();
    if (!dir || matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    const far = +getComputedStyle(root).getPropertyValue('--motion') > 0 ? 46 : 10;
    for (const button of grid.querySelectorAll('button')) button.animate([{ transform: `translateX(${dir * far}px)`, opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 300, easing: 'cubic-bezier(.2, .9, .3, 1)' });
  };
  const turn = step => {
    month = new Date(month.getFullYear(), month.getMonth() + step, 1);
    draw(step);
  };
  const pick = (key, focus) => {
    picked = key;
    const date = real(key);
    const step = (date.getFullYear() - month.getFullYear()) * 12 + date.getMonth() - month.getMonth();
    if (step) turn(step);
    else draw();
    if (focus) grid.querySelector(`[data-day="${key}"]`).focus();
    root.dispatchEvent(new CustomEvent('fms:day', { bubbles: true, detail: { day: key, events: on(key) } }));
  };

  prev.addEventListener('click', () => turn(-1));
  next.addEventListener('click', () => turn(1));
  now.addEventListener('click', () => pick(today));
  grid.addEventListener('click', event => {
    const button = event.target.closest('button');
    if (button) pick(button.dataset.day, true);
  });
  grid.addEventListener('keydown', event => {
    const step = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -7, ArrowDown: 7 }[event.key];
    if (event.key === 'PageUp' || event.key === 'PageDown') {
      event.preventDefault();
      const date = real(picked);
      const by = event.key === 'PageUp' ? -1 : 1;
      const last = new Date(date.getFullYear(), date.getMonth() + by + 1, 0).getDate();
      return pick(iso(new Date(date.getFullYear(), date.getMonth() + by, Math.min(date.getDate(), last))), true);
    }
    if (!step) return;
    event.preventDefault();
    pick(iso(shift(real(event.target.closest('button').dataset.day), step)), true);
  });
  new ResizeObserver(() => root.classList.toggle('is-narrow', root.clientWidth < 520)).observe(root);
  root.classList.toggle('is-narrow', root.clientWidth < 520);
  draw();
}
},

/* Grafik garis */
'line-chart': document => {
for (const root of document.querySelectorAll('.fms-line')) {
  const NS = 'http://www.w3.org/2000/svg';
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const locale = english ? 'en' : 'id';
  const unit = root.dataset.unit ?? '';
  const table = root.querySelector('table');
  const names = [...table.tHead.rows[0].cells].slice(1).map(cell => cell.textContent);
  const rows = [...table.tBodies[0].rows].map(row => ({ name: row.cells[0].textContent, values: [...row.cells].slice(1).map(cell => +cell.textContent) }));
  const full = value => `${unit} ${new Intl.NumberFormat(locale).format(value)}`.trim();
  const short = value => new Intl.NumberFormat(locale, { notation: 'compact', maximumFractionDigits: 1 }).format(value);
  for (const row of table.tBodies[0].rows) for (const cell of [...row.cells].slice(1)) cell.textContent = full(+cell.textContent);

  const draw = (tag, attrs, text) => {
    const el = root.ownerDocument.createElementNS(NS, tag);
    for (const [key, value] of Object.entries(attrs)) el.setAttribute(key, value);
    if (text !== undefined) el.textContent = text;
    return el;
  };
  const make = (tag, className) => Object.assign(document.createElement(tag), { className });
  const key = make('div', 'fms-line-key');
  const plot = make('div', 'fms-line-plot');
  const tip = make('div', 'fms-line-tip');
  const svg = draw('svg', { 'aria-hidden': 'true' });
  Object.assign(plot, { tabIndex: 0, role: 'slider', ariaLabel: root.querySelector('figcaption').textContent });
  plot.setAttribute('aria-valuemin', 0);
  plot.setAttribute('aria-valuemax', rows.length - 1);
  plot.append(svg, tip);
  table.before(key, plot);

  /* Round steps for the axis: 1, 2 or 5 times a power of ten, starting at zero. */
  const top = Math.max(...rows.flatMap(row => row.values));
  const rough = top / 4;
  const power = 10 ** Math.floor(Math.log10(rough));
  const step = [1, 2, 2.5, 5, 10].map(n => n * power).find(n => n >= rough);
  const marks = Array.from({ length: Math.ceil(top / step) + 1 }, (_, i) => i * step);
  const high = marks.at(-1);
  let at = rows.length - 1;
  let points = [];
  let dots = [];
  let rule;

  /* A curve that never swings past its own points (monotone cubic). */
  const curve = list => {
    const slope = list.slice(1).map((p, i) => (p.y - list[i].y) / (p.x - list[i].x));
    const lean = list.map((_, i) => (i === 0 ? slope[0] : i === list.length - 1 ? slope.at(-1) : slope[i - 1] * slope[i] <= 0 ? 0 : (2 * slope[i - 1] * slope[i]) / (slope[i - 1] + slope[i])));
    return list.map((p, i) => {
      if (!i) return `M${p.x} ${p.y}`;
      const q = list[i - 1];
      const third = (p.x - q.x) / 3;
      return `C${q.x + third} ${q.y + lean[i - 1] * third} ${p.x - third} ${p.y - lean[i] * third} ${p.x} ${p.y}`;
    }).join('');
  };
  const read = i => {
    at = i;
    const row = rows[i];
    key.replaceChildren(...names.map((name, s) => {
      const part = make('span');
      part.append(make('i'), name, Object.assign(document.createElement('b'), { textContent: full(row.values[s]) }));
      return part;
    }));
    plot.setAttribute('aria-valuenow', i);
    plot.setAttribute('aria-valuetext', `${row.name}, ${names.map((name, s) => `${name} ${full(row.values[s])}`).join(', ')}`);
    dots.forEach((dot, s) => (dot.style.transform = `translate(${points[s][i].x}px, ${points[s][i].y}px)`));
    rule.setAttribute('x1', points[0][i].x);
    rule.setAttribute('x2', points[0][i].x);
    tip.replaceChildren(Object.assign(document.createElement('b'), { textContent: `${row.name}, ${full(row.values[0])}` }));
    if (row.values.length > 1) {
      const change = (row.values[0] / row.values[1] - 1) * 100;
      tip.append(Object.assign(document.createElement('span'), { textContent: `${change < 0 ? '\u2212' : '+'}${new Intl.NumberFormat(locale, { maximumFractionDigits: 1 }).format(Math.abs(change))}% ${english ? 'from' : 'dari'} ${names[1]}` }));
    }
    const p = points[0][i];
    // Beside the point, on the side with more room, so it never covers the key above.
    const x = p.x > plot.clientWidth / 2 ? p.x - tip.offsetWidth - 16 : p.x + 16;
    tip.style.transform = `translate(${x}px, ${Math.max(0, p.y - tip.offsetHeight - 6)}px)`;
  };
  const layout = () => {
    const w = plot.clientWidth;
    const h = plot.clientHeight;
    if (!w) return;
    const box = { left: 44, right: 12, top: 10, bottom: 26 };
    const x = i => box.left + (i / (rows.length - 1)) * (w - box.left - box.right);
    const y = value => h - box.bottom - (value / high) * (h - box.top - box.bottom);
    points = names.map((_, s) => rows.map((row, i) => ({ x: x(i), y: y(row.values[s]) })));
    svg.setAttribute('viewBox', `0 0 ${w} ${h}`);
    const every = Math.ceil(rows.length / Math.floor((w - box.left) / 42));
    const line = curve(points[0]);
    rule = draw('line', { class: 'fms-line-rule', y1: box.top, y2: h - box.bottom });
    dots = points.map((_, s) => draw('circle', { class: `fms-line-dot ${s ? 'is-past' : ''}`, r: s ? 4 : 6 })).reverse();
    svg.replaceChildren(
      ...marks.flatMap(value => [draw('line', { class: 'fms-line-grid', x1: box.left, x2: w - box.right, y1: y(value), y2: y(value) }), draw('text', { x: box.left - 9, y: y(value) + 4, 'text-anchor': 'end' }, short(value))]),
      ...rows.flatMap((row, i) => ((rows.length - 1 - i) % every ? [] : [draw('text', { x: x(i), y: h - 6, 'text-anchor': 'middle' }, row.name)])),
      draw('path', { class: 'fms-line-area', d: `${line}V${h - box.bottom}H${box.left}Z` }),
      ...points.slice(1).map(list => draw('path', { class: 'fms-line-past', d: curve(list) })),
      draw('path', { class: 'fms-line-main', d: line, pathLength: 1 }),
      rule,
      ...dots,
    );
    dots.reverse();
    read(at);
  };

  const near = event => {
    const x = event.clientX - plot.getBoundingClientRect().left;
    return points[0].reduce((best, p, i) => (Math.abs(p.x - x) < Math.abs(points[0][best].x - x) ? i : best), 0);
  };
  const reading = on => root.classList.toggle('is-reading', on);
  plot.addEventListener('pointermove', event => {
    reading(true);
    const i = near(event);
    if (i !== at) read(i);
  });
  plot.addEventListener('pointerdown', event => {
    reading(true);
    read(near(event));
  });
  plot.addEventListener('pointerleave', () => {
    if (plot === root.getRootNode().activeElement && plot.matches(':focus-visible')) return;
    reading(false);
    read(rows.length - 1);
  });
  plot.addEventListener('focus', () => plot.matches(':focus-visible') && reading(true));
  plot.addEventListener('blur', () => reading(false));
  plot.addEventListener('keydown', event => {
    const to = { ArrowRight: at + 1, ArrowUp: at + 1, ArrowLeft: at - 1, ArrowDown: at - 1, Home: 0, End: rows.length - 1 }[event.key];
    if (to === undefined) return;
    event.preventDefault();
    reading(true);
    read(Math.max(0, Math.min(rows.length - 1, to)));
  });
  new ResizeObserver(layout).observe(plot);
  layout();
  root.classList.add('is-drawing');
  setTimeout(() => root.classList.remove('is-drawing'), 1600);
}
},

/* Grafik donat */
'donut-chart': document => {
for (const root of document.querySelectorAll('.fms-donut')) {
  const NS = 'http://www.w3.org/2000/svg';
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const number = new Intl.NumberFormat(english ? 'en' : 'id');
  const percent = new Intl.NumberFormat(english ? 'en' : 'id', { style: 'percent', maximumFractionDigits: 0 });
  const list = root.querySelector('ul');
  const parts = [...list.children].map((li, i) => ({ li, name: li.textContent.trim(), value: +li.dataset.value, color: `var(--c${(i % 5) + 1})` }));
  const total = parts.reduce((sum, part) => sum + part.value, 0);
  const R = 42;
  const ROUND = 2 * Math.PI * R;
  const GAP = 1.6;

  const svg = root.ownerDocument.createElementNS(NS, 'svg');
  svg.setAttribute('viewBox', '0 0 100 100');
  svg.setAttribute('aria-hidden', 'true');
  const ring = Object.assign(document.createElement('div'), { className: 'fms-donut-ring' });
  const middle = Object.assign(document.createElement('div'), { innerHTML: '<b></b><span></span>' });
  const [big, small] = middle.children;
  ring.append(svg, middle);
  list.before(ring);

  let from = 0;
  for (const part of parts) {
    const share = part.value / total;
    const arc = root.ownerDocument.createElementNS(NS, 'circle');
    for (const [key, value] of Object.entries({ cx: 50, cy: 50, r: R, stroke: part.color, transform: 'rotate(-90 50 50)', 'stroke-dasharray': `${Math.max(0.5, share * ROUND - GAP)} ${ROUND}`, 'stroke-dashoffset': -from * ROUND - GAP / 2 })) arc.setAttribute(key, value);
    const button = Object.assign(document.createElement('button'), { type: 'button' });
    const dot = document.createElement('i');
    dot.style.background = part.color;
    button.append(dot, `${part.name} `, Object.assign(document.createElement('b'), { textContent: percent.format(share) }));
    button.setAttribute('aria-label', `${part.name} ${percent.format(share)}, ${number.format(part.value)} ${root.dataset.unit ?? ''}`);
    part.li.replaceChildren(button);
    svg.append(arc);
    Object.assign(part, { arc, button, share, from });
    from += share;
  }
  let kept = null;
  const read = part => {
    root.classList.toggle('is-reading', !!part);
    for (const other of parts) {
      other.arc.classList.toggle('is-on', other === part);
      other.button.classList.toggle('is-on', other === part);
    }
    big.textContent = part ? percent.format(part.share) : number.format(total);
    small.textContent = part ? part.name : root.dataset.unit ?? '';
  };
  for (const part of parts)
    for (const el of [part.arc, part.button]) {
      el.addEventListener('pointerenter', event => event.pointerType === 'mouse' && read(part));
      el.addEventListener('pointerleave', event => event.pointerType === 'mouse' && read(kept));
      // A tap keeps the slice until it is tapped again.
      el.addEventListener('click', () => {
        kept = kept === part ? null : part;
        read(kept);
      });
    }
  list.addEventListener('focusin', event => event.target.matches(':focus-visible') && read(parts.find(part => part.button === event.target)));
  list.addEventListener('focusout', () => read(kept));
  read(null);

  /* Slices sweep in one after another. */
  if (!matchMedia('(prefers-reduced-motion: reduce)').matches) {
    const time = +getComputedStyle(root).getPropertyValue('--motion') > 0 ? 900 : 350;
    for (const part of parts) part.arc.animate([{ strokeDasharray: `0 ${ROUND}` }, { strokeDasharray: part.arc.getAttribute('stroke-dasharray') }], { duration: time * Math.max(0.12, part.share), delay: time * part.from, fill: 'backwards', easing: 'ease-out' });
  }
  new ResizeObserver(() => root.classList.toggle('is-narrow', root.clientWidth < 350)).observe(root);
}
},

/* Daftar yang bisa diurutkan */
'sortable-list': document => {
for (const root of document.querySelectorAll('.fms-sort')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { move: 'Move', held: (name, at, all) => `${name} picked up, position ${at} of ${all}. Use the arrow keys.`, now: (name, at, all) => `${name}, position ${at} of ${all}`, drop: 'dropped', back: 'moved back' }
    : { move: 'Pindahkan', held: (name, at, all) => `${name} diangkat, posisi ${at} dari ${all}. Pakai panah atas dan bawah.`, now: (name, at, all) => `${name}, posisi ${at} dari ${all}`, drop: 'diletakkan', back: 'dikembalikan' };
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const say = Object.assign(document.createElement('span'), { className: 'fms-sort-say' });
  say.setAttribute('role', 'status');
  root.after(say);
  const items = () => [...root.querySelectorAll('li')];
  const nameOf = item => item.firstChild.textContent.trim();

  const grip = `<svg viewBox="0 0 24 24" aria-hidden="true">${[6, 12, 18].map(y => `<circle cx="9" cy="${y}" r="1.8"/><circle cx="15" cy="${y}" r="1.8"/>`).join('')}</svg>`;
  const dress = item => {
    if (item.querySelector('button')) return;
    const handle = Object.assign(document.createElement('button'), { type: 'button', innerHTML: grip });
    handle.setAttribute('aria-label', `${words.move} ${nameOf(item)}`);
    item.append(handle);
  };
  items().forEach(dress);

  /* Run a change, then let every row glide from where it was. */
  const glide = (change, skip) => {
    const before = new Map(items().map(item => [item, item.getBoundingClientRect().top]));
    change();
    if (calm.matches) return;
    const style = getComputedStyle(root);
    const lively = +style.getPropertyValue('--motion') > 0;
    for (const item of items()) {
      const by = before.get(item) - item.getBoundingClientRect().top;
      if (by && item !== skip) item.animate([{ transform: `translateY(${by}px)` }, { transform: 'none' }], { duration: lively ? 380 : 160, easing: lively ? 'cubic-bezier(.34, 1.4, .64, 1)' : 'ease-out' });
    }
  };
  const report = () => root.dispatchEvent(new CustomEvent('fms:sort', { bubbles: true, detail: items().map(item => item.dataset.id ?? nameOf(item)) }));

  /* Pointer: the row follows the finger, the others step aside when their middle is passed. */
  let drag = null;
  root.addEventListener('pointerdown', event => {
    const item = event.target.closest('li');
    const handle = event.target.closest('button');
    if (!item || event.button || (event.pointerType !== 'mouse' && !handle)) return;
    drag = { item, id: event.pointerId, grab: event.clientY - item.getBoundingClientRect().top, start: items().indexOf(item), from: event.clientY, y: event.clientY };
  });
  const follow = now => {
    if (!drag?.live) return;
    const { item, y, grab } = drag;
    const k = Math.min(3, Math.max(0, now - (drag.then ?? now)) * 0.06); // sixtieths of a second since the last frame
    drag.then = now;
    item.style.transform = '';
    const row = item.getBoundingClientRect();
    const box = root.getBoundingClientRect();
    const top = Math.max(box.top - 14, Math.min(box.bottom - row.height + 14, y - grab));
    const middle = top + row.height / 2;
    const others = items().filter(other => other !== item);
    const next = others.find(other => middle < other.offsetTop + box.top + other.offsetHeight / 2);
    if ((next ?? null) !== (item.nextElementSibling ?? null)) glide(() => (next ? next.before(item) : root.append(item)), item);
    item.style.transform = `translateY(${top - item.getBoundingClientRect().top}px)`;
    // Near the edge of the screen the page scrolls along.
    const pull = y < 60 ? (y - 60) / 6 : y > innerHeight - 60 ? (y - innerHeight + 60) / 6 : 0;
    if (pull) scrollBy(0, pull * k);
    drag.frame = requestAnimationFrame(follow);
  };
  addEventListener('pointermove', event => {
    if (!drag || event.pointerId !== drag.id) return;
    drag.y = event.clientY;
    if (drag.live || Math.abs(event.clientY - drag.from) < 4) return;
    drag.live = true;
    drag.item.classList.add('is-held', 'is-dragged');
    follow(performance.now());
  });
  const drop = () => {
    if (!drag) return;
    const { item, live, frame, start } = drag;
    drag = null;
    cancelAnimationFrame(frame);
    if (!live) return;
    const from = item.getBoundingClientRect().top;
    item.style.transform = '';
    item.classList.remove('is-held', 'is-dragged');
    const by = from - item.getBoundingClientRect().top;
    if (!calm.matches) item.animate([{ transform: `translateY(${by}px)` }, { transform: 'none' }], { duration: 220, easing: 'ease-out' });
    if (items().indexOf(item) !== start) report();
  };
  addEventListener('pointerup', drop);
  addEventListener('pointercancel', drop);

  /* Keyboard: Space picks up, arrows move, Space drops, Escape puts it back. */
  let held = null;
  const place = () => [nameOf(held.item), items().indexOf(held.item) + 1, items().length];
  const release = word => {
    if (!held) return;
    held.item.classList.remove('is-held');
    say.textContent = `${words.now(...place())}, ${word}`;
    const moved = items().indexOf(held.item) !== held.start;
    held = null;
    if (moved) report();
  };
  root.addEventListener('keydown', event => {
    const item = event.target.closest('button')?.closest('li');
    if (!item) return;
    if (event.key === ' ' || event.key === 'Enter') {
      event.preventDefault();
      if (held) return release(words.drop);
      held = { item, start: items().indexOf(item) };
      item.classList.add('is-held');
      say.textContent = words.held(...place());
    } else if (held && (event.key === 'ArrowUp' || event.key === 'ArrowDown')) {
      event.preventDefault();
      const beside = event.key === 'ArrowUp' ? item.previousElementSibling : item.nextElementSibling;
      if (!beside) return;
      glide(() => (event.key === 'ArrowUp' ? beside.before(item) : beside.after(item)));
      event.target.focus();
      say.textContent = words.now(...place());
    } else if (held && event.key === 'Escape') {
      event.stopPropagation();
      const rest = items().filter(other => other !== item);
      glide(() => (rest[held.start] ? rest[held.start].before(item) : root.append(item)));
      event.target.focus();
      release(words.back);
    }
  });
  root.addEventListener('focusout', event => held && event.relatedTarget && !held.item.contains(event.relatedTarget) && release(words.drop));
  new MutationObserver(() => items().forEach(dress)).observe(root, { childList: true });
}
},

/* Bagan organisasi */
'org-chart': document => {
for (const root of document.querySelectorAll('.fms-org')) {
  const tree = root.querySelector('ul');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const count = item => item.querySelectorAll('li').length;

  for (const item of root.querySelectorAll('li')) {
    const below = item.querySelector(':scope > ul');
    if (!below) continue;
    [...below.children].forEach((child, n) => child.style.setProperty('--n', n));
    const name = item.querySelector('b').textContent;
    const button = Object.assign(document.createElement('button'), { type: 'button' });
    item.querySelector('p').append(button);
    const set = open => {
      item.classList.toggle('is-shut', !open);
      button.setAttribute('aria-expanded', open);
      button.setAttribute('aria-label', english ? `${name}, ${count(item)} people below` : `${name}, ${count(item)} orang di bawahnya`);
      button.textContent = open ? '\u2212' : count(item);
    };
    set(!item.hasAttribute('data-shut'));
    button.addEventListener('click', () => {
      const open = item.classList.contains('is-shut');
      set(open);
      item.classList.toggle('is-fresh', open);
      fit();
    });
  }

  /* A tree when it fits, an indented list when it does not. */
  const fit = () => {
    root.classList.remove('is-narrow');
    root.classList.toggle('is-narrow', tree.scrollWidth > root.clientWidth + 1);
  };
  fit();
  root.ownerDocument.fonts?.ready.then(fit); // letters change width when the font arrives
  let width = root.clientWidth;
  new ResizeObserver(() => {
    if (root.clientWidth === width) return;
    width = root.clientWidth;
    fit();
  }).observe(root);
}
},

/* Alur persetujuan */
'approval-flow': document => {
for (const root of document.querySelectorAll('.fms-flow')) {
  const steps = [...root.children];
  const lang = (root.closest('[lang]')?.lang || 'id').startsWith('en') ? 'en' : 'id';
  const words = lang === 'en'
    ? { yes: 'Approve', no: 'Reject', why: 'Why is it rejected?', send: 'Reject', cancel: 'Cancel', now: 'Waiting for a decision', today: t => `Today, ${t}`, stopped: 'Not needed' }
    : { yes: 'Setujui', no: 'Tolak', why: 'Kenapa ditolak?', send: 'Tolak', cancel: 'Batal', now: 'Menunggu keputusan', today: t => `Hari ini, ${t}`, stopped: 'Tidak dilanjutkan' };
  const marks = { ok: 'm5.500 12.500 4.500 4.500 8.500-10', bad: 'm7 7 10 10m0-10L7 17' };
  const dots = steps.map(step => {
    const dot = Object.assign(document.createElement('span'), { className: 'fms-flow-dot' });
    dot.setAttribute('aria-hidden', true);
    step.prepend(dot);
    return dot;
  });
  const paint = () =>
    steps.forEach((step, i) => {
      const { state } = step.dataset;
      dots[i].innerHTML = marks[state] ? `<svg viewBox="0 0 24 24"><path d="${marks[state]}"/></svg>` : i + 1;
      state === 'now' ? step.setAttribute('aria-current', 'step') : step.removeAttribute('aria-current');
    });

  const decide = (step, state, note) => {
    const i = steps.indexOf(step);
    const time = words.today(new Date().toLocaleTimeString(lang === 'id' ? 'id' : 'en', { hour: '2-digit', minute: '2-digit' }));
    step.dataset.state = state;
    step.classList.add('is-fresh');
    step.querySelector('form')?.remove();
    step.querySelector('time').textContent = time;
    if (note) step.querySelector('p').append(Object.assign(document.createElement('q'), { textContent: note }));
    root.classList.toggle('is-stopped', state === 'bad');
    const next = steps[i + 1];
    paint();
    if (state === 'bad') for (const rest of steps.slice(i + 1)) rest.querySelector('time').textContent = words.stopped;
    else if (next)
      setTimeout(() => {
        next.dataset.state = 'now';
        next.classList.add('is-fresh');
        next.querySelector('time').textContent = words.now;
        paint();
        ask(next);
      }, 480); // once the pipe has filled
    step.tabIndex = -1;
    step.focus({ preventScroll: true });
    root.dispatchEvent(new CustomEvent('fms:decide', { bubbles: true, detail: { step: i, approved: state === 'ok', note: note ?? '' } }));
  };
  /* Only the reader's own step has buttons, and saying no needs a reason. */
  const ask = step => {
    if (step.dataset.state !== 'now' || !step.querySelector('[data-me]')) return;
    const form = document.createElement('form');
    const choose = () => (form.innerHTML = `<button type="button" value="ok">${words.yes}</button><button type="button" value="no">${words.no}</button>`);
    choose();
    form.addEventListener('click', event => {
      const { value } = event.target.closest('button') ?? {};
      if (value === 'ok') decide(step, 'ok');
      if (value === 'back') {
        choose();
        form.querySelector('[value="no"]').focus();
      }
      if (value === 'no') {
        form.innerHTML = `<input required aria-label="${words.why}" placeholder="${words.why}"><button type="submit" value="send">${words.send}</button><button type="button" value="back">${words.cancel}</button>`;
        form.querySelector('input').focus();
      }
    });
    form.addEventListener('submit', event => {
      event.preventDefault();
      const reason = form.querySelector('input').value.trim();
      if (reason) decide(step, 'bad', reason);
    });
    step.append(form);
  };
  paint();
  steps.forEach(ask);
  const fit = () => root.classList.toggle('is-wide', root.clientWidth >= steps.length * 158);
  fit();
  new ResizeObserver(fit).observe(root);
}
},

/* Perbandingan gambar */
'image-compare': document => {
for (const root of document.querySelectorAll('.fms-compare')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const names = [...root.querySelectorAll('span')].map(name => name.textContent);
  const range = Object.assign(document.createElement('input'), { type: 'range', min: 0, max: 100, step: 1, value: root.dataset.at ?? 50 });
  range.setAttribute('aria-label', english ? 'Drag to compare' : 'Geser untuk membandingkan');
  const line = document.createElement('i');
  line.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 7l-5 5 5 5"/><path d="M15 7l5 5-5 5"/></svg>';
  root.append(range, line);

  const paint = at => {
    root.style.setProperty('--at', `${at}%`);
    root.classList.toggle('is-low', at < 24);
    root.classList.toggle('is-high', at > 76);
    range.setAttribute('aria-valuetext', `${names[0] ?? ''} ${Math.round(at)}%, ${names[1] ?? ''} ${100 - Math.round(at)}%`);
  };
  range.addEventListener('input', () => paint(+range.value));

  /* The whole picture is the handle, not only the knob. */
  let held = false;
  const follow = event => {
    const box = root.getBoundingClientRect();
    const at = Math.min(100, Math.max(0, ((event.clientX - box.left) / box.width) * 100));
    range.value = at;
    paint(at);
  };
  root.addEventListener('pointerdown', event => {
    if (event.button) return;
    held = true;
    root.setPointerCapture(event.pointerId);
    root.classList.add('is-held');
    follow(event);
  });
  root.addEventListener('pointermove', event => held && follow(event));
  for (const type of ['pointerup', 'pointercancel'])
    root.addEventListener(type, () => {
      if (held) root.dispatchEvent(new CustomEvent('fms:compare', { bubbles: true, detail: +range.value }));
      held = false;
      root.classList.remove('is-held');
      range.focus({ preventScroll: true }); // the arrow keys carry on from here
    });
  paint(+range.value);
}
},

/* Meter */
'gauge': document => {
for (const root of document.querySelectorAll('.fms-gauge')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const [min, max] = [+(root.dataset.min ?? 0), +(root.dataset.max ?? 100)];
  const stops = [min, ...(root.dataset.zones ?? '').split(',').filter(Boolean).map(Number), max];
  const names = (root.dataset.labels ?? '').split(',').filter(Boolean);
  const share = value => Math.min(1, Math.max(0, (value - min) / (max - min)));
  const title = root.querySelector('p').textContent.trim();
  const calm = matchMedia('(prefers-reduced-motion: reduce)');

  /* A half circle from left to right, with a small gap between the zones. */
  const point = f => [100 - 80 * Math.cos(Math.PI * f), 100 - 80 * Math.sin(Math.PI * f)].map(n => n.toFixed(2)).join(' ');
  const gap = +getComputedStyle(root).getPropertyValue('--motion') > 0 ? 0.052 : 0.006;
  const arcs = stops.slice(1).map((end, i) => {
    const [a, z] = [share(stops[i]) + (i ? gap : 0), share(end) - (i < stops.length - 2 ? gap : 0)];
    // Two zones are good and bad, three have a middle.
    const zone = stops.length === 3 && i === 1 ? 2 : Math.min(i, 2);
    return `<path data-zone="${zone}" d="M${point(a)}A80 80 0 0 1 ${point(Math.max(a, z))}"/>`;
  });
  root.insertAdjacentHTML('afterbegin', `<svg viewBox="0 0 200 114" aria-hidden="true">${arcs.join('')}<g><polygon points="96.500,100 99.200,38 100.800,38 103.500,100"/></g><circle cx="100" cy="100" r="10"/></svg><b aria-hidden="true"></b>`);
  const [svg, number, label] = root.children;
  root.setAttribute('role', 'meter');
  root.setAttribute('aria-valuemin', min);
  root.setAttribute('aria-valuemax', max);
  root.setAttribute('aria-label', title);

  /* The needle is a spring: it shoots past, comes back, and settles. */
  let [at, speed, frame] = [min, 0, 0];
  const draw = () => {
    svg.style.setProperty('--turn', `${(share(at) * 180 - 90).toFixed(2)}deg`);
    number.firstChild.data = Math.round(at).toLocaleString(english ? 'en' : 'id');
  };
  const set = () => {
    const value = Math.min(max, Math.max(min, +root.dataset.value || 0));
    const zone = Math.max(0, stops.findLastIndex((stop, i) => i < stops.length - 1 && value >= stop));
    [...svg.querySelectorAll('path')].forEach((arc, i) => arc.classList.toggle('is-on', i === zone));
    const unit = root.dataset.unit ?? '';
    number.innerHTML = ' ';
    if (unit) number.append(Object.assign(document.createElement('small'), { textContent: unit }));
    label.replaceChildren(title, ...(names[zone] ? [': ', Object.assign(document.createElement('strong'), { textContent: names[zone] })] : []));
    root.setAttribute('aria-valuenow', value);
    root.setAttribute('aria-valuetext', `${value.toLocaleString(english ? 'en' : 'id')}${unit}${names[zone] ? `, ${names[zone]}` : ''}`);
    const lively = +getComputedStyle(root).getPropertyValue('--motion') > 0;
    cancelAnimationFrame(frame);
    let before = performance.now();
    const step = now => {
      // Counted in sixtieths of a second, so a 120 Hz screen moves at the same pace.
      const k = Math.min(3, Math.max(0, now - before) * 0.06);
      before = now;
      speed = (speed + (value - at) * (lively ? 0.045 : 0.09) * k) * (lively ? 0.86 : 0.6) ** k;
      at += speed * k;
      const still = Math.abs(value - at) < (max - min) / 2000 && Math.abs(speed) < (max - min) / 2000;
      if (still) [at, speed] = [value, 0];
      draw();
      if (!still) frame = requestAnimationFrame(step);
    };
    if (calm.matches) {
      at = value;
      draw();
    } else frame = requestAnimationFrame(step);
  };
  set();
  // Change data-value from anywhere and the needle follows.
  new MutationObserver(set).observe(root, { attributeFilter: ['data-value'] });
}
},

/* Kode QR */
'qr-code': document => {
/* A QR code from any text up to version 20, after ISO/IEC 18004. Returns rows of true and false. */
const fmsQr = (text, level = 'M') => {
  // Correction words per block, and number of blocks, for versions 1 to 20.
  const [extra, blocks] = { M: [[10, 16, 26, 18, 24, 16, 18, 22, 22, 26, 30, 22, 22, 24, 24, 28, 28, 26, 26, 26], [1, 1, 1, 2, 2, 4, 4, 4, 5, 5, 5, 8, 9, 9, 10, 10, 11, 13, 14, 16]], H: [[17, 28, 22, 16, 22, 28, 26, 26, 24, 28, 24, 28, 22, 24, 24, 30, 28, 28, 26, 28], [1, 1, 2, 4, 4, 4, 5, 6, 8, 8, 11, 11, 16, 16, 18, 16, 19, 21, 25, 25]] }[level];
  const bytes = [...new TextEncoder().encode(text)];
  const room = v => {
    const marks = v > 1 ? Math.floor(v / 7) + 2 : 0;
    return Math.floor(((16 * v + 128) * v + 64 - (marks ? (25 * marks - 10) * marks - 55 : 0) - (v > 6 ? 36 : 0)) / 8);
  };
  const data = v => room(v) - extra[v - 1] * blocks[v - 1];
  let version = 1;
  while (version <= 20 && bytes.length + (version < 10 ? 2 : 3) > data(version)) version++;
  if (version > 20) return null;

  /* Text to words: mode, length, bytes, then padding. */
  let bits = '';
  const add = (value, length) => (bits += value.toString(2).padStart(length, '0'));
  add(4, 4);
  add(bytes.length, version < 10 ? 8 : 16);
  for (const byte of bytes) add(byte, 8);
  bits += '0'.repeat(Math.min(4, data(version) * 8 - bits.length));
  bits += '0'.repeat(-bits.length & 7);
  const words = bits.match(/.{8}/g).map(b => parseInt(b, 2));
  for (let pad = 236; words.length < data(version); pad ^= 253) words.push(pad);

  /* Reed-Solomon over GF(256). */
  const [power, log] = [[], []];
  for (let i = 0, x = 1; i < 255; i++) {
    [power[i], log[x]] = [x, i];
    x = (x << 1) ^ (x > 127 ? 285 : 0);
  }
  const times = (a, b) => (a && b ? power[(log[a] + log[b]) % 255] : 0);
  const count = extra[version - 1];
  let factor = [1];
  for (let i = 0; i < count; i++) factor = [...factor, 0].map((v, j) => v ^ times(factor[j - 1] ?? 0, power[i]));
  const correct = part => {
    const rest = [...part, ...Array(count).fill(0)];
    part.forEach((_, i) => {
      const lead = rest[i];
      factor.forEach((v, j) => (rest[i + j] ^= times(v, lead)));
    });
    return rest.slice(part.length);
  };
  const total = blocks[version - 1];
  const short = total - (room(version) % total);
  const size = Math.floor(room(version) / total) - count;
  let from = 0;
  const parts = Array.from({ length: total }, (_, i) => words.slice(from, (from += size + (i >= short))));
  const checks = parts.map(correct);
  const stream = [];
  for (let i = 0; i <= size; i++) for (const part of parts) if (i in part) stream.push(part[i]);
  for (let i = 0; i < count; i++) for (const check of checks) stream.push(check[i]);

  /* The fixed marks: three eyes, timing lines, small eyes, format and version. */
  const n = version * 4 + 17;
  const grid = Array.from({ length: n }, () => Array(n).fill(false));
  const fixed = Array.from({ length: n }, () => Array(n).fill(false));
  const set = (x, y, on) => {
    if (x < 0 || y < 0 || x >= n || y >= n) return;
    grid[y][x] = !!on;
    fixed[y][x] = true;
  };
  for (let i = 0; i < n; i++) {
    set(6, i, i % 2 === 0);
    set(i, 6, i % 2 === 0);
  }
  for (const [cx, cy] of [[3, 3], [n - 4, 3], [3, n - 4]])
    for (let dy = -4; dy <= 4; dy++)
      for (let dx = -4; dx <= 4; dx++) {
        const far = Math.max(Math.abs(dx), Math.abs(dy));
        set(cx + dx, cy + dy, far !== 2 && far !== 4);
      }
  const eyes = [];
  if (version > 1) {
    const many = Math.floor(version / 7) + 2;
    const step = Math.ceil((version * 4 + 4) / (many * 2 - 2)) * 2;
    for (let at = n - 7; eyes.length < many - 1; at -= step) eyes.unshift(at);
    eyes.unshift(6);
  }
  for (const [i, x] of eyes.entries())
    for (const [j, y] of eyes.entries()) {
      if ((!i && !j) || (!i && j === eyes.length - 1) || (i === eyes.length - 1 && !j)) continue;
      for (let dy = -2; dy <= 2; dy++) for (let dx = -2; dx <= 2; dx++) set(x + dx, y + dy, Math.max(Math.abs(dx), Math.abs(dy)) !== 1);
    }
  const format = mask => {
    const value = ((level === 'H' ? 2 : 0) << 3) | mask;
    let rest = value;
    for (let i = 0; i < 10; i++) rest = (rest << 1) ^ ((rest >>> 9) * 0x537);
    const code = ((value << 10) | rest) ^ 0x5412;
    const bit = i => (code >>> i) & 1;
    for (let i = 0; i < 6; i++) set(8, i, bit(i));
    set(8, 7, bit(6));
    set(8, 8, bit(7));
    set(7, 8, bit(8));
    for (let i = 9; i < 15; i++) set(14 - i, 8, bit(i));
    for (let i = 0; i < 8; i++) set(n - 1 - i, 8, bit(i));
    for (let i = 8; i < 15; i++) set(8, n - 15 + i, bit(i));
    set(8, n - 8, 1);
  };
  format(0);
  if (version > 6) {
    let rest = version;
    for (let i = 0; i < 12; i++) rest = (rest << 1) ^ ((rest >>> 11) * 0x1f25);
    const code = (version << 12) | rest;
    for (let i = 0; i < 18; i++) {
      const [a, b] = [n - 11 + (i % 3), Math.floor(i / 3)];
      set(a, b, (code >>> i) & 1);
      set(b, a, (code >>> i) & 1);
    }
  }

  /* The words, snaking up and down in columns of two. */
  let i = 0;
  for (let right = n - 1; right > 0; right -= 2) {
    if (right === 6) right = 5;
    for (let line = 0; line < n; line++)
      for (const x of [right, right - 1]) {
        const y = ((right + 1) & 2) === 0 ? n - 1 - line : line;
        if (fixed[y][x]) continue;
        grid[y][x] = !!((stream[i >>> 3] >>> (7 - (i & 7))) & 1);
        i++;
      }
  }

  /* Eight masks; keep the one that looks least like a mark. */
  const masks = [(x, y) => (x + y) % 2, (x, y) => y % 2, x => x % 3, (x, y) => (x + y) % 3, (x, y) => (Math.floor(x / 3) + Math.floor(y / 2)) % 2, (x, y) => ((x * y) % 2) + ((x * y) % 3), (x, y) => (((x * y) % 2) + ((x * y) % 3)) % 2, (x, y) => (((x + y) % 2) + ((x * y) % 3)) % 2];
  const flip = mask => grid.forEach((row, y) => row.forEach((on, x) => !fixed[y][x] && (grid[y][x] = on !== !masks[mask](x, y))));
  const score = () => {
    let points = 0;
    const lines = [...grid, ...grid.map((_, x) => grid.map(row => row[x]))].map(row => row.map(Number).join(''));
    for (const line of lines) {
      for (const run of line.match(/0{5,}|1{5,}/g) ?? []) points += run.length - 2;
      for (let at = 0; at < n - 10; at++) if (/^(00001011101|10111010000)/.test(line.slice(at, at + 11))) points += 40;
    }
    for (let y = 1; y < n; y++) for (let x = 1; x < n; x++) if (grid[y][x] === grid[y - 1][x] && grid[y][x] === grid[y][x - 1] && grid[y][x] === grid[y - 1][x - 1]) points += 3;
    const dark = grid.flat().filter(Boolean).length / (n * n);
    return points + Math.floor(Math.abs(dark * 20 - 10)) * 10;
  };
  let best = [Infinity, 0];
  for (let mask = 0; mask < 8; mask++) {
    format(mask);
    flip(mask);
    const points = score();
    if (points < best[0]) best = [points, mask];
    flip(mask);
  }
  format(best[1]);
  flip(best[1]);
  return grid;
};

for (const root of document.querySelectorAll('.fms-qr')) {
  const [paper, input, button] = ['output', 'input', 'button'].map(tag => root.querySelector(tag));
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const round = +getComputedStyle(root).getPropertyValue('--motion') > 0;
  let cells = [];

  const draw = () => {
    const text = input?.value || root.dataset.text || '';
    const grid = text && fmsQr(text, root.dataset.level);
    root.classList.toggle('is-long', !!text && !grid);
    if (!grid) return;
    const n = grid.length;
    paper.setAttribute('role', 'img');
    paper.setAttribute('aria-label', english ? `QR code for ${text}` : `Kode QR untuk ${text}`);
    if (cells.length !== n * n) {
      // The three eyes are drawn whole; every other square is its own piece.
      const eye = (x, y) => (x < 7 && y < 7) || (x > n - 8 && y < 7) || (x < 7 && y > n - 8);
      const corner = (x, y) => (round ? `<path d="M${x + 2.2} ${y}h2.6a2.2 2.2 0 0 1 2.2 2.2v2.6a2.2 2.2 0 0 1-2.2 2.2h-2.6a2.2 2.2 0 0 1-2.2-2.2v-2.6a2.2 2.2 0 0 1 2.2-2.2zm.3 1a1.5 1.5 0 0 0-1.5 1.5v2a1.5 1.5 0 0 0 1.5 1.5h2a1.5 1.5 0 0 0 1.5-1.5v-2a1.5 1.5 0 0 0-1.5-1.5z" fill-rule="evenodd"/><path d="M${x + 3} ${y + 2}h1a1 1 0 0 1 1 1v1a1 1 0 0 1-1 1h-1a1 1 0 0 1-1-1v-1a1 1 0 0 1 1-1z"/>` : `<path d="M${x} ${y}h7v7h-7zm1 1v5h5v-5zm1 1h3v3h-3z" fill-rule="evenodd"/>`);
      const [side, rx] = round ? [0.94, 0.32] : [1.02, 0];
      const shift = (1 - side) / 2;
      paper.innerHTML = `<svg viewBox="0 0 ${n} ${n}" xmlns="http://www.w3.org/2000/svg">${corner(0, 0)}${corner(n - 7, 0)}${corner(0, n - 7)}${grid.flatMap((row, y) => row.map((_, x) => (eye(x, y) ? '' : `<rect class="is-off" x="${(x + shift).toFixed(2)}" y="${(y + shift).toFixed(2)}" width="${side}" height="${side}" rx="${rx}" style="--d: ${Math.round(Math.hypot(x - n / 2, y - n / 2))}"/>`))).join('')}</svg>`;
      const squares = [...paper.querySelectorAll('rect')];
      cells = grid.flatMap((row, y) => row.map((_, x) => (eye(x, y) ? null : squares.shift())));
      void paper.offsetWidth;
    }
    grid.flat().forEach((on, i) => cells[i]?.classList.toggle('is-off', !on));
  };
  input?.addEventListener('input', draw);
  button?.addEventListener('click', () => {
    const copy = paper.firstElementChild.cloneNode(true);
    for (const cell of copy.querySelectorAll('rect')) {
      if (cell.classList.contains('is-off')) cell.remove();
      else for (const name of ['class', 'style']) cell.removeAttribute(name);
    }
    const n = copy.viewBox.baseVal.width || Math.sqrt(cells.length);
    copy.setAttribute('viewBox', `-4 -4 ${n + 8} ${n + 8}`); // the quiet edge a scanner needs
    copy.insertAdjacentHTML('afterbegin', `<path fill="#fff" d="M-4-4h${n + 8}v${n + 8}h-${n + 8}z"/>`);
    copy.setAttribute('fill', '#1b1408');
    const link = document.createElement('a');
    link.href = URL.createObjectURL(new Blob([new XMLSerializer().serializeToString(copy)], { type: 'image/svg+xml' }));
    link.download = `${root.dataset.file || 'qr'}.svg`;
    link.click();
    setTimeout(() => URL.revokeObjectURL(link.href), 1000);
  });
  draw();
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

/* Layar daftar akun */
'screen-register': document => {
for (const root of document.querySelectorAll('.fms-register')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { busy: 'Creating your account', failed: 'Could not sign up. Try again.', later: s => `Send again in ${s} seconds` }
    : { busy: 'Mendaftarkan', failed: 'Belum berhasil mendaftar. Coba lagi.', later: s => `Kirim ulang dalam ${s} detik` };
  const form = root.querySelector('form');
  const done = root.querySelector('.fms-register-done');
  const card = root.querySelector('.fms-register-card');
  const bars = card.querySelectorAll('p i');
  const rule = root.querySelector('.fms-register-rule');
  const fail = root.querySelector('.fms-register-fail');
  const send = form.querySelector('[type="submit"]');
  const again = done.querySelector('[data-resend]');
  const fields = [...form.querySelectorAll('input')];
  const { name, email, password } = form.elements;
  const text = { send: send.textContent, again: again.textContent };
  let timer;

  const valid = field => field.checkValidity() && !(field.minLength > 0 && field.value.length < field.minLength);
  const complain = (field, message) => {
    const id = `${field.id}-error`;
    const others = (field.getAttribute('aria-describedby') ?? '').split(' ').filter(other => other && other !== id);
    let note = field.parentElement.querySelector('em');
    if (message) {
      note ??= field.parentElement.appendChild(Object.assign(document.createElement('em'), { id }));
      note.textContent = message;
      others.push(id);
      field.setAttribute('aria-invalid', true);
    } else {
      note?.remove();
      field.removeAttribute('aria-invalid');
    }
    if (others.length) field.setAttribute('aria-describedby', others.join(' '));
    else field.removeAttribute('aria-describedby');
  };
  const check = field => complain(field, valid(field) ? '' : field.dataset.error);

  /* The card fills in with the form, and hops when another part is right. */
  const show = () => {
    const parts = name.value.trim().split(/\s+/).filter(Boolean);
    card.querySelector('[data-initials]').textContent = [parts[0], parts.length > 1 ? parts.at(-1) : ''].map(word => [...(word ?? '')][0] ?? '').join('').toUpperCase();
    for (const spot of root.querySelectorAll('[data-show]')) spot.textContent = form.elements[spot.dataset.show].value.trim();
    rule.style.setProperty('--typed', Math.min(password.value.length, password.minLength));
    rule.classList.toggle('is-met', valid(password));
    let more = false;
    fields.forEach((field, i) => {
      const on = valid(field);
      more ||= on && !bars[i].classList.contains('is-on');
      bars[i].classList.toggle('is-on', on);
    });
    if (!more) return;
    card.classList.remove('is-hop');
    void card.offsetWidth; // restart the animation
    card.classList.add('is-hop');
  };
  const go = step => {
    root.dataset.step = step;
    form.inert = step === 1;
    done.inert = step === 0;
    (step ? done.querySelector('h2') : email).focus({ preventScroll: true });
  };
  /* Keeps people from asking for ten emails in a row. */
  const rest = () => {
    let left = 30;
    const tick = () => {
      again.setAttribute('aria-disabled', left > 0);
      again.textContent = left > 0 ? words.later(left) : text.again;
      if (left-- <= 0) clearInterval(timer);
    };
    clearInterval(timer);
    timer = setInterval(tick, 1000);
    tick();
  };
  const tell = (type, detail) => {
    let wait;
    root.dispatchEvent(new CustomEvent(type, { bubbles: true, detail: { ...detail, until: promise => (wait = promise) } }));
    return wait;
  };

  form.addEventListener('input', ({ target }) => {
    if (target.hasAttribute('aria-invalid')) check(target);
    show();
  });
  form.addEventListener('focusout', ({ target, relatedTarget }) => {
    // Only adds errors here. A message from the server stays until the field changes.
    if (target.value && fields.includes(target) && !valid(target) && !target.parentElement.contains(relatedTarget)) check(target);
  });
  form.querySelector('.fms-register-field button').addEventListener('click', ({ currentTarget }) => {
    const open = password.type === 'password';
    password.type = open ? 'text' : 'password';
    currentTarget.setAttribute('aria-pressed', open);
  });
  form.addEventListener('submit', async event => {
    event.preventDefault();
    if (send.getAttribute('aria-disabled') === 'true') return;
    fail.textContent = '';
    fields.forEach(check);
    const wrong = fields.find(field => field.hasAttribute('aria-invalid'));
    if (wrong) return wrong.focus();
    send.setAttribute('aria-disabled', true);
    send.textContent = words.busy;
    try {
      // Call until(promise) to wait for your server. Reject with { field: 'email', message: '...' } to show the message there.
      await tell('fms:register', { name: name.value.trim(), email: email.value.trim(), password: password.value });
      rest();
      go(1);
    } catch (error) {
      const field = form.elements[error?.field];
      if (field) {
        complain(field, error.message);
        field.focus();
      } else fail.textContent = words.failed;
    }
    send.removeAttribute('aria-disabled');
    send.textContent = text.send;
  });
  again.addEventListener('click', () => {
    if (again.getAttribute('aria-disabled') === 'true') return;
    tell('fms:resend', { email: email.value.trim() });
    rest();
  });
  done.querySelector('[data-back]').addEventListener('click', () => go(0));
  show();
}
},

/* Layar lupa sandi */
'screen-reset': document => {
for (const root of document.querySelectorAll('.fms-reset')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { busy: 'One moment', failed: 'That did not work. Try again.', later: s => `Send again in ${s} seconds` }
    : { busy: 'Sebentar', failed: 'Belum berhasil. Coba lagi.', later: s => `Kirim ulang dalam ${s} detik` };
  const steps = [...root.querySelector('.fms-reset-track').children];
  const [ask, check, renew, done] = steps;
  const lock = root.querySelector('.fms-reset-lock');
  const [email, code, password] = [ask, check, renew].map(form => form.querySelector('.fms-reset-field input'));
  const again = check.querySelector('[data-resend]');
  const pips = lock.querySelectorAll('circle');
  const text = again.textContent;
  let busy = false;
  let timer;

  const complain = (field, message) => {
    const id = `${field.id}-error`;
    const others = (field.getAttribute('aria-describedby') ?? '').split(' ').filter(other => other && other !== id);
    let note = field.parentElement.querySelector('em');
    if (message) {
      note ??= field.parentElement.appendChild(Object.assign(document.createElement('em'), { id }));
      note.textContent = message;
      others.push(id);
      field.setAttribute('aria-invalid', true);
      field.focus({ preventScroll: true });
    } else {
      note?.remove();
      field.removeAttribute('aria-invalid');
    }
    if (others.length) field.setAttribute('aria-describedby', others.join(' '));
    else field.removeAttribute('aria-describedby');
  };
  const valid = field => field.checkValidity() && !(field.minLength > 0 && field.value.length < field.minLength);

  /* The lock follows the form: one light per digit, open after the code, and closing again as the new password grows. */
  const show = () => {
    const step = Number(root.dataset.step);
    pips.forEach((pip, i) => pip.classList.toggle('is-on', step > 1 || (step === 1 && i < code.value.length)));
    lock.style.setProperty('--open', step === 2 ? 1 - Math.min(1, password.value.length / password.minLength) : 0);
  };
  const go = step => {
    root.dataset.step = step;
    steps.forEach((panel, i) => (panel.inert = i !== step));
    show();
    (steps[step].querySelector('.fms-reset-field input') ?? steps[step].querySelector('h2')).focus({ preventScroll: true });
  };
  /* Keeps people from asking for ten codes in a row. */
  const rest = () => {
    let left = 30;
    const tick = () => {
      again.setAttribute('aria-disabled', left > 0);
      again.textContent = left > 0 ? words.later(left) : text;
      if (left-- <= 0) clearInterval(timer);
    };
    clearInterval(timer);
    timer = setInterval(tick, 1000);
    tick();
  };
  // Call until(promise) in your listener to wait for the server. A rejected promise shows its message under the field.
  const tell = (type, detail) => {
    let wait;
    root.dispatchEvent(new CustomEvent(type, { bubbles: true, detail: { ...detail, until: promise => (wait = promise) } }));
    return wait;
  };
  const run = async (field, type, detail, next) => {
    if (busy) return;
    if (!valid(field)) return complain(field, field.dataset.error);
    const send = field.form.querySelector('[type="submit"]');
    const label = send?.textContent;
    complain(field, '');
    busy = true;
    if (send) send.textContent = words.busy;
    root.setAttribute('aria-busy', true);
    try {
      await tell(type, detail);
      next();
    } catch (error) {
      if (field === code) code.value = '';
      show();
      complain(field, error?.message || (field === code ? field.dataset.error : words.failed));
    }
    busy = false;
    if (send) send.textContent = label;
    root.removeAttribute('aria-busy');
  };

  ask.addEventListener('submit', event => {
    event.preventDefault();
    run(email, 'fms:ask', { email: email.value.trim() }, () => {
      check.querySelector('[data-email]').textContent = renew.querySelector('.fms-reset-user').value = email.value.trim();
      code.value = '';
      rest();
      go(1);
    });
  });
  code.addEventListener('input', () => {
    code.value = code.value.replace(/\D/g, '').slice(0, 6);
    if (code.value) complain(code, '');
    show();
    // Without until(promise) every code passes, so check it on your server.
    if (code.value.length === 6) run(code, 'fms:check', { email: email.value.trim(), code: code.value }, () => go(2));
  });
  check.addEventListener('submit', event => event.preventDefault());
  again.addEventListener('click', () => {
    if (again.getAttribute('aria-disabled') === 'true') return;
    tell('fms:ask', { email: email.value.trim() });
    rest();
  });
  check.querySelector('[data-back]').addEventListener('click', () => {
    complain(code, '');
    code.value = '';
    go(0);
  });
  password.addEventListener('input', () => {
    if (password.hasAttribute('aria-invalid') && valid(password)) complain(password, '');
    show();
  });
  renew.querySelector('.fms-reset-field button').addEventListener('click', ({ currentTarget }) => {
    const open = password.type === 'password';
    password.type = open ? 'text' : 'password';
    currentTarget.setAttribute('aria-pressed', open);
  });
  renew.addEventListener('submit', event => {
    event.preventDefault();
    run(password, 'fms:save', { email: email.value.trim(), code: code.value, password: password.value }, () => {
      password.value = code.value = '';
      go(3);
    });
  });
  done.querySelector('[data-finish]').addEventListener('click', () => {
    root.dispatchEvent(new CustomEvent('fms:done', { bubbles: true }));
    go(0);
  });
  email.addEventListener('input', () => email.hasAttribute('aria-invalid') && valid(email) && complain(email, ''));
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

/* Layar dashboard */
'screen-dashboard': document => {
for (const root of document.querySelectorAll('.fms-dash')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const tongue = english ? 'en' : 'id';
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  /* Sample numbers. Send your own with a fms:data event: the same three keys, or only the one that changed. */
  let data = {
    hari: {
      omzet: [1284000, 12], pesanan: [42, 6], nota: [30571, 4], proses: [8, -11],
      labels: ['07.00', '09.00', '11.00', '13.00', '15.00', '17.00'],
      now: [42, 88, 61, 74, 196, 312, 248, 97, 52, 40, 48, 26],
      before: [38, 70, 66, 80, 150, 262, 230, 110, 60, 44, 36, 30],
      times: ['07.00', '08.00', '09.00', '10.00', '11.00', '12.00', '13.00', '14.00', '15.00', '16.00', '17.00', '18.00'],
      top: [['Kartu nama', 17], ['Stiker label', 11], ['Brosur lipat', 9], ['Amplop', 8]],
    },
    minggu: {
      omzet: [9640000, 7], pesanan: [318, 5], nota: [30314, 2], proses: [9, 3],
      labels: ['Sen', 'Rab', 'Jum', 'Min'],
      now: [1180, 1024, 1296, 1284, 1610, 1870, 1376],
      before: [1090, 1130, 1160, 1210, 1420, 1690, 1310],
      times: ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'],
      top: [['Kartu nama', 121], ['Amplop', 104], ['Stiker label', 73], ['Kaos polos', 41]],
    },
    bulan: {
      omzet: [38920000, -3], pesanan: [1297, -1], nota: [30007, -2], proses: [9, -5],
      labels: ['Minggu 1', 'Minggu 2', 'Minggu 3', 'Minggu 4'],
      now: [9310, 10240, 9730, 9640],
      before: [10020, 9980, 10110, 10030],
      times: ['Minggu 1', 'Minggu 2', 'Minggu 3', 'Minggu 4'],
      top: [['Kartu nama', 486], ['Amplop', 431], ['Brosur lipat', 298], ['Stiker label', 277]],
    },
  };
  const number = value => Math.round(value).toLocaleString(tongue);
  const money = value => `${english ? 'IDR' : 'Rp'}\u00a0${number(value)}`;
  const write = { omzet: money, pesanan: number, nota: money, proses: value => `${number(value)} ${english ? 'min' : 'menit'}` };
  const against = english ? { hari: 'yesterday', minggu: 'last week', bulan: 'last month' } : { hari: 'kemarin', minggu: 'minggu lalu', bulan: 'bulan lalu' };
  root.querySelector('header p').textContent = new Date().toLocaleDateString(tongue, { weekday: 'long', day: 'numeric', month: 'long' });

  const figure = root.querySelector('figure');
  figure.innerHTML = '<svg viewBox="0 0 100 100" preserveAspectRatio="none" role="img"><path class="is-area"/><path class="is-before"/><path/></svg><i></i><output></output>';
  const [svg, line, tip] = figure.children;
  const [area, old, curve] = svg.children;
  const steps = 132;
  /* Many points between the numbers: a smooth curve that never rises above or dips below them. */
  const spread = list => {
    const rise = list.slice(1).map((v, i) => v - list[i]);
    const lean = list.map((_, i) => {
      const [a, b] = [rise[i - 1] ?? rise[i], rise[i] ?? rise[i - 1]];
      return a * b > 0 ? (2 * a * b) / (a + b) : 0;
    });
    return Array.from({ length: steps + 1 }, (_, n) => {
      const at = (n / steps) * (list.length - 1);
      const i = Math.min(list.length - 2, Math.floor(at));
      const t = at - i;
      const [t2, t3] = [t * t, t * t * t];
      return (2 * t3 - 3 * t2 + 1) * list[i] + (t3 - 2 * t2 + t) * lean[i] + (3 * t2 - 2 * t3) * list[i + 1] + (t3 - t2) * lean[i + 1];
    });
  };
  const draw = (path, list, top, close) => path.setAttribute('d', `${list.map((v, i) => `${i ? 'L' : 'M'}${((i / steps) * 100).toFixed(2)} ${(97 - (v / top) * 88).toFixed(2)}`).join('')}${close ? 'V100H0Z' : ''}`);

  let range = '';
  let shown = null;
  let frame = 0;
  const show = next => {
    range = next;
    const d = data[next];
    for (const cell of root.querySelectorAll('.fms-dash-figures li')) {
      const [, change] = d[cell.dataset.key];
      const small = cell.querySelector('small');
      const up = change > 0;
      const good = cell.dataset.good === 'down' ? !up : up;
      small.textContent = english ? `${up ? 'Up' : 'Down'} ${Math.abs(change)}% on ${against[next]}` : `${up ? 'Naik' : 'Turun'} ${Math.abs(change)}% dari ${against[next]}`;
      small.className = good ? 'is-good' : 'is-bad';
    }
    const most = Math.max(...d.top.map(([, n]) => n));
    const list = root.querySelector('ol');
    d.top.forEach(([name, n], i) => {
      const row = list.children[i] ?? list.appendChild(document.createElement('li'));
      row.replaceChildren(name, Object.assign(document.createElement('b'), { textContent: number(n) }));
      row.style.setProperty('--share', n / most);
    });
    while (list.children.length > d.top.length) list.lastChild.remove();
    for (const label of figure.querySelectorAll('span')) label.remove();
    d.labels.forEach((text, i) => {
      const label = Object.assign(document.createElement('span'), { textContent: text });
      const at = d.times.findIndex(time => time.startsWith(text));
      const share = (at < 0 ? i / (d.labels.length - 1) : at / (d.times.length - 1)) * 100;
      label.style.left = `${share}%`;
      label.style.translate = `${-share}%`; // the first starts at the edge, the last ends at it
      tip.before(label);
    });
    const peak = d.now.indexOf(Math.max(...d.now));
    svg.setAttribute('aria-label', english ? `Busiest: ${d.times[peak]}, ${money(d.now[peak] * 1000)}` : `Paling ramai: ${d.times[peak]}, ${money(d.now[peak] * 1000)}`);

    /* Numbers count on and both curves bend together. */
    const top = Math.max(...d.now, ...d.before);
    const goal = { now: spread(d.now.map(v => v / top)), before: spread(d.before.map(v => v / top)), ...Object.fromEntries(Object.keys(write).map(key => [key, d[key][0]])) };
    const from = shown ?? { ...goal, now: goal.now.map(() => 0), before: goal.before };
    const start = performance.now();
    cancelAnimationFrame(frame);
    const tick = time => {
      const t = calm.matches ? 1 : Math.min(1, Math.max(0, (time - start) / 520));
      const ease = 1 - (1 - t) ** 3;
      const mix = (a, b) => a + (b - a) * ease;
      shown = { now: goal.now.map((v, i) => mix(from.now[i], v)), before: goal.before.map((v, i) => mix(from.before[i], v)) };
      for (const key in write) {
        shown[key] = mix(from[key], goal[key]);
        root.querySelector(`[data-key="${key}"] b`).textContent = write[key](shown[key]);
      }
      draw(curve, shown.now, 1);
      draw(area, shown.now, 1, true);
      draw(old, shown.before, 1);
      if (t < 1) frame = requestAnimationFrame(tick);
    };
    tick(start);
    root.dispatchEvent(new CustomEvent('fms:range', { bubbles: true, detail: next }));
  };

  figure.addEventListener('pointermove', event => {
    const d = data[range];
    const box = svg.getBoundingClientRect();
    const i = Math.round(Math.min(1, Math.max(0, (event.clientX - box.left) / box.width)) * (d.now.length - 1));
    const x = (i / (d.now.length - 1)) * box.width;
    tip.textContent = `${d.times[i]}, ${money(d.now[i] * 1000)}`;
    line.style.transform = `translateX(${x}px)`;
    line.style.setProperty('--dot', `${((97 - (d.now[i] / Math.max(...d.now, ...d.before)) * 88) / 100) * box.height}px`);
    tip.style.transform = `translateX(${Math.min(box.width - tip.offsetWidth, Math.max(0, x - tip.offsetWidth / 2))}px)`;
    figure.classList.add('is-on');
  });
  figure.addEventListener('pointerleave', () => figure.classList.remove('is-on'));
  root.addEventListener('change', event => event.target.matches('header input') && show(event.target.value));
  root.addEventListener('fms:data', ({ detail }) => {
    data = { ...data, ...detail };
    show(range);
  });
  show(root.querySelector('header input:checked').value);
}
},

/* Layar daftar data */
'screen-list': document => {
for (const root of document.querySelectorAll('.fms-people')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { visits: 'Visits', total: 'Total', last: 'Last here', orders: 'Latest orders', back: 'All customers', chat: 'Send WhatsApp', none: q => `No customer matches "${q}".`, empty: 'Nobody in this group yet.' }
    : { visits: 'Datang', total: 'Total', last: 'Terakhir', orders: 'Pesanan terakhir', back: 'Semua pelanggan', chat: 'Kirim WhatsApp', none: q => `Tidak ada pelanggan bernama "${q}".`, empty: 'Belum ada di kelompok ini.' };
  /* Sample customers. Send your own list with a fms:data event. */
  let people = [
    { name: 'Rani Wijaya', phone: '0812 5550 1234', group: 'rutin', visits: 28, total: 1640000, last: 'Hari ini', orders: [['24 Des', 84000], ['21 Des', 62000], ['19 Des', 47000]] },
    { name: 'Bagas Pratama', phone: '0811 5550 3456', group: 'rutin', visits: 17, total: 912000, last: 'Kemarin', orders: [['23 Des', 58000], ['20 Des', 51000]] },
    { name: 'Sinta Maharani', phone: '0878 5550 2211', group: 'baru', visits: 1, total: 46000, last: '22 Des', orders: [['22 Des', 46000]] },
    { name: 'Yoga Saputra', phone: '0857 5550 9012', group: 'lama', visits: 9, total: 487000, last: '4 Okt', orders: [['4 Okt', 71000], ['27 Sep', 39000]] },
    { name: 'Dewi Lestari', phone: '0813 5550 7788', group: 'rutin', visits: 41, total: 3120000, last: '21 Des', orders: [['21 Des', 212000], ['14 Des', 138000], ['7 Des', 96000]] },
    { name: 'Hadi Gunawan', phone: '0822 5550 6677', group: 'baru', visits: 2, total: 73000, last: '20 Des', orders: [['20 Des', 35000], ['18 Des', 38000]] },
    { name: 'Putri Ayuningtyas', phone: '0819 5550 4040', group: 'lama', visits: 6, total: 254000, last: '18 Agu', orders: [['18 Agu', 42000]] },
  ];
  const money = value => `${english ? 'IDR' : 'Rp'}\u00a0${value.toLocaleString(english ? 'en' : 'id')}`;
  const [find, list, empty, page] = ['input', 'ul', '.fms-people-side > p', 'article'].map(s => root.querySelector(s));
  const make = (tag, text, more) => Object.assign(document.createElement(tag), { textContent: text ?? '' }, more);
  const face = person => {
    const box = make('span', person.name.split(' ').map(word => word[0]).slice(0, 2).join(''), { className: 'fms-people-face' });
    box.dataset.n = person.name.length % 3;
    box.setAttribute('aria-hidden', true);
    return box;
  };
  let group = '';
  let chosen = people[0];

  const paint = () => {
    const q = find.value.trim().toLowerCase();
    const hits = people.filter(p => (!group || p.group === group) && (!q || p.name.toLowerCase().includes(q) || p.phone.replace(/\D/g, '').includes(q.replace(/\D/g, '') || '-')));
    list.replaceChildren(...hits.map(person => {
      const row = make('li');
      const button = make('button', '', { type: 'button' });
      button.append(face(person), make('b', person.name), make('small', person.phone), make('span', person.last));
      if (person === chosen) button.setAttribute('aria-current', true);
      button.addEventListener('click', () => open(person));
      row.append(button);
      return row;
    }));
    empty.hidden = hits.length > 0;
    empty.textContent = q ? words.none(find.value.trim()) : words.empty;
  };
  const show = () => {
    const back = make('button', words.back, { type: 'button' });
    back.dataset.back = '';
    back.addEventListener('click', close);
    const facts = make('dl');
    for (const [term, value] of [[words.visits, `${chosen.visits}${english ? '×' : ' kali'}`], [words.total, money(chosen.total)], [words.last, chosen.last]]) {
      const cell = make('div');
      cell.append(make('dt', term), make('dd', value));
      facts.append(cell);
    }
    const orders = make('ol');
    for (const [day, value] of chosen.orders) {
      const row = make('li', day);
      row.append(make('b', money(value)));
      orders.append(row);
    }
    const chat = make('a', words.chat, { href: `https://wa.me/${chosen.phone.replace(/\D/g, '').replace(/^0/, '62')}`, target: '_blank', rel: 'noopener' });
    const parts = [back, face(chosen), make('h2', chosen.name), make('small', chosen.phone), facts, make('h3', words.orders), orders, chat];
    page.replaceChildren(...parts);
    page.setAttribute('aria-label', chosen.name);
  };
  const open = person => {
    const changed = person !== chosen;
    chosen = person;
    for (const button of list.querySelectorAll('button')) button.toggleAttribute('aria-current', button.querySelector('b').textContent === person.name);
    show();
    if (changed) for (const part of page.children) part.classList.add('is-new');
    root.classList.add('is-open');
    page.scrollTop = 0;
    page.focus({ preventScroll: true });
    root.dispatchEvent(new CustomEvent('fms:open', { bubbles: true, detail: person }));
  };
  const close = () => {
    root.classList.remove('is-open');
    list.querySelector('[aria-current]')?.focus();
  };

  find.addEventListener('input', paint);
  root.querySelector('[role="group"]').addEventListener('click', event => {
    const button = event.target.closest('button');
    if (!button) return;
    group = button.dataset.show;
    for (const other of button.parentElement.children) other.setAttribute('aria-pressed', other === button);
    paint();
  });
  root.querySelector('[data-add]').addEventListener('click', () => root.dispatchEvent(new CustomEvent('fms:add', { bubbles: true })));
  page.addEventListener('keydown', event => event.key === 'Escape' && close());
  root.addEventListener('fms:data', ({ detail }) => {
    people = detail;
    chosen = people[0];
    paint();
    if (chosen) show();
  });
  paint();
  show();
}
},

/* Layar form */
'screen-form': document => {
for (const root of document.querySelectorAll('.fms-page-form')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { dirty: 'Not saved yet', saving: 'Saving', saved: 'Saved', failed: 'Could not save. Try again.', check: n => `${n} to check` }
    : { dirty: 'Belum disimpan', saving: 'Menyimpan', saved: 'Tersimpan', failed: 'Gagal menyimpan. Coba lagi.', check: n => `${n} perlu dicek` };
  const status = root.querySelector('output');
  const send = root.querySelector('[type="submit"]');
  const plate = root.querySelector('figure i');
  const fields = [...root.elements].filter(field => field.name);
  const shown = new Map([...root.querySelectorAll('[data-show]')].map(spot => [spot, spot.textContent]));
  const digits = text => text.replace(/\D/g, '').slice(0, 9);
  const group = text => (text ? Number(text).toLocaleString(english ? 'en' : 'id') : '');
  let start = '';
  let spin = 0;

  const values = () => Object.fromEntries(fields.map(field => [field.name, field.type === 'checkbox' ? field.checked : field.name === 'harga' ? Number(digits(field.value)) : field.value.trim()]));
  const dirty = () => JSON.stringify(values()) !== start;
  const say = (text, saved = false) => {
    status.textContent = text;
    status.classList.toggle('is-saved', saved);
  };
  const preview = () => {
    const now = values();
    for (const [spot, empty] of shown) {
      const value = now[spot.dataset.show];
      if (typeof value === 'boolean') spot.hidden = !value;
      else {
        spot.textContent = value ? (typeof value === 'number' ? `Rp\u00a0${group(String(value))}` : value) : empty;
        spot.classList.toggle('is-empty', !value);
      }
    }
    // Every category has its own plate.
    const kind = root.elements.kategori?.selectedIndex ?? 0;
    const looks = [['var(--brand)', '#8a5a2b'], ['#f4c65a', '#c98324'], ['#e8806a', '#7a3b2e'], ['#8ccbd9', '#a8652f'], ['#b6cf8a', '#d59a3a']];
    if (kind) plate?.style.setProperty('--plate', looks[kind % looks.length][0]);
    else plate?.style.removeProperty('--plate');
    plate?.style.setProperty('--food', looks[kind % looks.length][1]);
  };
  const complain = (field, on) => {
    const spot = field.closest('[data-front]') ?? field;
    const wrong = on && field.required && !field.value.trim();
    let note = spot.nextElementSibling;
    if (note?.tagName !== 'EM') note = null;
    if (!wrong) {
      field.removeAttribute('aria-invalid');
      field.removeAttribute('aria-describedby');
      note?.remove();
    } else if (!note) {
      note = Object.assign(document.createElement('em'), { id: `${field.id}-error`, textContent: field.dataset.missing || field.validationMessage });
      spot.after(note);
      field.setAttribute('aria-invalid', true);
      field.setAttribute('aria-describedby', note.id);
    }
    return wrong;
  };

  for (const area of root.querySelectorAll('textarea[maxlength]')) {
    const count = document.createElement('span');
    count.dataset.count = '';
    area.after(count);
    const show = () => (count.textContent = `${area.value.length}/${area.maxLength}`);
    area.addEventListener('input', show);
    root.addEventListener('reset', () => setTimeout(show));
    show();
  }
  root.addEventListener('input', ({ target }) => {
    if (target.name === 'harga') {
      const before = digits(target.value.slice(0, target.selectionStart)).length;
      target.value = group(digits(target.value));
      let at = 0;
      for (let seen = 0; seen < before && at < target.value.length; at++) if (/\d/.test(target.value[at])) seen++;
      target.setSelectionRange(at, at);
    }
    if (target.name === 'nama') plate?.style.setProperty('--spin', `${(spin += 24)}deg`);
    if (target.hasAttribute('aria-invalid')) complain(target, true);
    preview();
    say(dirty() ? words.dirty : '');
  });
  root.addEventListener('focusout', ({ target }) => target.name && target.value && complain(target, true));
  root.addEventListener('reset', () =>
    setTimeout(() => {
      for (const field of fields) complain(field, false);
      preview();
      start = JSON.stringify(values());
      say('');
    }),
  );
  root.addEventListener('submit', async event => {
    event.preventDefault();
    const wrong = fields.filter(field => complain(field, true));
    if (wrong.length) {
      say(words.check(wrong.length));
      return wrong[0].focus();
    }
    // Call until(promise) to wait for your server. A rejected promise keeps the form as it is.
    let wait;
    root.dispatchEvent(new CustomEvent('fms:save', { bubbles: true, detail: { values: values(), until: promise => (wait = promise) } }));
    say(words.saving);
    send.setAttribute('aria-disabled', true);
    try {
      await wait;
      start = JSON.stringify(values());
      say(words.saved, true);
    } catch {
      say(words.failed);
    }
    send.removeAttribute('aria-disabled');
  });
  // With data-guard, leaving the page with unsaved changes asks first.
  addEventListener('beforeunload', event => root.isConnected && 'guard' in root.dataset && dirty() && event.preventDefault());
  preview();
  start = JSON.stringify(values());
}
},

/* Layar pengaturan */
'screen-settings': document => {
for (const root of document.querySelectorAll('.fms-prefs')) {
  const form = root.querySelector('form');
  const links = [...root.querySelectorAll('nav a')];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { saved: 'Saved', type: name => `Type ${name} to confirm`, cancel: 'Cancel' } : { saved: 'Tersimpan', type: name => `Ketik ${name} untuk melanjutkan`, cancel: 'Batal' };
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const field = name => form.elements[name];

  /* A setting that depends on another one switches off together with it. */
  const tie = () => {
    for (const row of form.querySelectorAll('[data-needs]')) {
      const off = !field(row.dataset.needs).checked;
      row.classList.toggle('is-off', off);
      row.querySelector('input, select').disabled = off;
    }
  };
  /* Every change saves itself, and says so at its own row. */
  form.addEventListener('change', async ({ target }) => {
    if (!target.name) return;
    tie();
    const row = target.closest('label');
    const value = target.type === 'checkbox' ? target.checked : target.type === 'range' ? +target.value : target.value;
    let wait;
    root.dispatchEvent(new CustomEvent('fms:setting', { bubbles: true, detail: { name: target.name, value, until: promise => (wait = promise) } }));
    try {
      await wait;
    } catch {
      if (target.type === 'checkbox') target.checked = !target.checked; // refused: back to how it was
      return tie();
    }
    row.querySelector('output')?.remove();
    const note = Object.assign(document.createElement('output'), { textContent: words.saved });
    row.append(note);
    setTimeout(() => note.remove(), 1800);
  });
  form.addEventListener('submit', event => event.preventDefault());

  /* The menu marks the section being read. */
  const parts = links.map(link => root.querySelector(link.getAttribute('href')));
  let told = -1; // the section somebody asked for, until they scroll themselves
  const mark = () => {
    const top = root.getBoundingClientRect().top + 110;
    const end = root.scrollTop + root.clientHeight >= root.scrollHeight - 4;
    let at = parts.findLastIndex(part => part.getBoundingClientRect().top <= top);
    if (end && root.scrollTop > 0) at = parts.length - 1;
    if (told >= 0) at = told;
    links.forEach((link, i) => (i === Math.max(0, at) ? link.setAttribute('aria-current', true) : link.removeAttribute('aria-current')));
  };
  for (const kind of ['wheel', 'touchmove', 'keydown']) root.addEventListener(kind, () => (told = -1), { passive: true });
  root.addEventListener('scroll', mark, { passive: true });
  links.forEach((link, i) =>
    link.addEventListener('click', event => {
      event.preventDefault();
      told = i;
      mark();
      parts[i].scrollIntoView({ behavior: calm.matches ? 'auto' : 'smooth', block: 'start' });
      parts[i].querySelector('input, select, button')?.focus({ preventScroll: true });
    }),
  );

  /* Deleting asks for the name, typed out. */
  for (const button of root.querySelectorAll('[data-word]')) {
    const box = button.parentElement;
    const label = button.textContent;
    let input = null;
    const close = () => {
      input?.remove();
      input = null;
      box.querySelector('[data-cancel]')?.remove();
      button.disabled = false;
      button.classList.remove('is-ready');
      button.textContent = label;
      button.focus();
    };
    button.addEventListener('click', () => {
      if (input) {
        root.dispatchEvent(new CustomEvent('fms:delete', { bubbles: true }));
        return close();
      }
      input = Object.assign(document.createElement('input'), { placeholder: words.type(button.dataset.word), autocomplete: 'off' });
      input.setAttribute('aria-label', input.placeholder);
      const cancel = Object.assign(document.createElement('button'), { type: 'button', textContent: words.cancel });
      cancel.dataset.cancel = '';
      cancel.addEventListener('click', close);
      button.before(input, cancel);
      button.disabled = true;
      input.addEventListener('input', () => {
        const right = input.value.trim() === button.dataset.word;
        button.disabled = !right;
        button.classList.toggle('is-ready', right);
      });
      input.addEventListener('keydown', event => event.key === 'Escape' && close());
      input.focus();
    });
  }
  tie();
  mark();
}
},

/* Layar faktur */
'screen-invoice': document => {
for (const root of document.querySelectorAll('.fms-bill')) {
  const paper = root.querySelector('article');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { sub: 'Subtotal', tax: n => `Tax ${n}%`, total: 'Total', paid: 'PAID', mark: 'Mark as paid', undo: 'Undo', copy: 'Copy link', copied: 'Link copied' }
    : { sub: 'Subtotal', tax: n => `Pajak ${n}%`, total: 'Total', paid: 'LUNAS', mark: 'Tandai lunas', undo: 'Batalkan lunas', copy: 'Salin tautan', copied: 'Tautan disalin' };
  const number = value => Math.round(value).toLocaleString(english ? 'en' : 'id');
  const cell = (tag, text) => Object.assign(document.createElement(tag), { textContent: text });

  /* Only price and count are written down; the rest is worked out here. */
  let sum = 0;
  for (const row of root.querySelectorAll('tbody tr')) {
    const [name, count] = row.children;
    const [price, many] = [+row.dataset.price, +count.textContent.replace(/\D/g, '')];
    sum += price * many;
    name.append(cell('small', `${number(price)} × ${number(many)}`));
    row.append(cell('td', number(price)), cell('td', number(price * many)));
  }
  const table = root.querySelector('table');
  const sheet = document.createElement('div');
  sheet.className = 'fms-bill-sheet'; // the stamp is placed from here, over the empty part beside the totals
  table.replaceWith(sheet);
  sheet.append(table);
  const foot = root.querySelector('tfoot');
  const rate = +(foot.dataset.tax ?? 0);
  const lines = [[words.sub, sum], ...(rate ? [[words.tax(rate), (sum * rate) / 100]] : []), [words.total, sum * (1 + rate / 100), true]];
  for (const [label, value, last] of lines) {
    const row = document.createElement('tr');
    const head = cell('th', label);
    head.scope = 'row';
    head.colSpan = 1;
    const amount = cell('td', last ? `${english ? 'IDR' : 'Rp'}\u00a0${number(value)}` : number(value));
    amount.colSpan = 3;
    row.append(head, amount);
    foot.append(row);
  }

  const pay = root.querySelector('[data-paid]');
  let stamp = null;
  pay?.addEventListener('click', () => {
    if (stamp) {
      stamp.remove();
      stamp = null;
      paper.classList.remove('is-hit');
    } else {
      stamp = cell('div', words.paid);
      stamp.className = 'fms-bill-stamp is-new';
      stamp.setAttribute('role', 'status');
      stamp.append(cell('small', new Date().toLocaleDateString(english ? 'en' : 'id', { day: 'numeric', month: 'long', year: 'numeric' })));
      sheet.append(stamp);
      paper.classList.add('is-hit');
    }
    pay.textContent = stamp ? words.undo : words.mark;
    root.dispatchEvent(new CustomEvent('fms:paid', { bubbles: true, detail: !!stamp }));
  });
  root.querySelector('[data-print]')?.addEventListener('click', () => print());
  root.querySelector('[data-copy]')?.addEventListener('click', async ({ currentTarget: button }) => {
    try {
      await navigator.clipboard.writeText(root.dataset.link || location.href);
      button.textContent = words.copied;
      setTimeout(() => (button.textContent = words.copy), 1800);
    } catch {} // the browser may refuse; the address bar still has the link
  });
}
},

/* Layar profil */
'screen-profile': document => {
for (const root of document.querySelectorAll('.fms-me')) {
  const form = root.querySelector('form');
  const cover = root.querySelector('.fms-me-cover');
  const face = root.querySelector('.fms-me-face');
  const [save, duty] = [form.querySelector('[type="submit"]'), form.querySelector('[data-duty]')];
  const texts = [...form.querySelectorAll('[data-field]')];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { edit: 'Edit profile', save: 'Save', cancel: 'Cancel', busy: 'Saving…', need: name => `${name} is required`, fail: 'Not saved yet. Try again.', on: 'On duty', off: 'On a break', change: 'press to change', from: 'Back on duty', to: 'Took a break' }
    : { edit: 'Ubah profil', save: 'Simpan', cancel: 'Batal', busy: 'Menyimpan…', need: name => `${name} wajib diisi`, fail: 'Belum tersimpan. Coba lagi.', on: 'Sedang bertugas', off: 'Istirahat', change: 'tekan untuk mengganti', from: 'Kembali bertugas', to: 'Mulai istirahat' };
  const send = (name, detail) => root.dispatchEvent(new CustomEvent(name, { bubbles: true, detail }));
  const initials = name => name.trim().split(/\s+/).map(word => word[0]).slice(0, 2).join('').toUpperCase();

  /* The photo and the cover shrink with the first bit of scrolling. */
  const fold = () => root.style.setProperty('--at', Math.min(1, Math.max(0, root.scrollTop / 74)).toFixed(3));
  root.addEventListener('scroll', fold, { passive: true });
  const title = () => (cover.dataset.name = texts[0].textContent);
  title();

  /* Edit in place. Nothing is kept until the server says yes. */
  let inputs = [];
  const cancel = Object.assign(document.createElement('button'), { type: 'button', textContent: words.cancel });
  const alert = document.createElement('p');
  alert.setAttribute('role', 'alert');
  const edit = on => {
    alert.remove();
    for (const input of inputs) input.remove();
    inputs = !on ? [] : texts.map(text => {
      const input = Object.assign(document.createElement('input'), { name: text.dataset.field, value: text.textContent, autocomplete: 'off' });
      input.setAttribute('aria-label', text.dataset.label);
      input.addEventListener('input', () => input.removeAttribute('aria-invalid'));
      text.after(input);
      return input;
    });
    for (const text of texts) text.hidden = on;
    save.textContent = on ? words.save : words.edit;
    if (duty) duty.hidden = on;
    if (on) {
      save.after(cancel);
      inputs[0].focus();
    } else cancel.remove();
  };
  cancel.addEventListener('click', () => {
    edit(false);
    save.focus();
  });
  form.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !inputs.length || save.ariaBusy) return;
    event.stopPropagation();
    cancel.click();
  });
  form.addEventListener('submit', async event => {
    event.preventDefault();
    if (save.ariaBusy) return;
    if (!inputs.length) return edit(true);
    const empty = inputs.filter(input => !input.value.trim());
    for (const input of empty) {
      input.value = '';
      input.placeholder = words.need(input.getAttribute('aria-label'));
      input.setAttribute('aria-invalid', true);
    }
    if (empty.length) return empty[0].focus();
    let wait;
    const detail = Object.fromEntries(inputs.map(input => [input.name, input.value.trim()]));
    send('fms:save', { ...detail, until: promise => (wait = promise) });
    alert.remove();
    save.ariaBusy = true;
    save.textContent = wait ? words.busy : words.save;
    try {
      await wait;
      texts.forEach((text, i) => (text.textContent = inputs[i].value.trim()));
      title();
      const letters = face.querySelector('span');
      if (letters) letters.textContent = initials(texts[0].textContent);
      edit(false);
      save.focus();
    } catch {
      alert.textContent = words.fail;
      inputs.at(-1).after(alert);
      save.textContent = words.save;
    }
    save.ariaBusy = null;
  });

  /* A new photo shows at once; the file itself goes out with the event. */
  let shown = null;
  face.querySelector('input').addEventListener('change', ({ target }) => {
    const [file] = target.files;
    if (!file) return;
    if (shown) URL.revokeObjectURL(shown);
    shown = URL.createObjectURL(file);
    let photo = face.querySelector('img');
    if (!photo) {
      photo = Object.assign(document.createElement('img'), { alt: '' });
      face.querySelector('span')?.replaceWith(photo);
    }
    photo.src = shown;
    send('fms:photo', file);
  });

  if (duty) {
    const light = document.createElement('i');
    light.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 10h12v5a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5zM16 11h1.5a2.5 2.5 0 0 1 0 5H16"/><path d="M8 6.5V4M12 6.5V4"/></svg>';
    face.append(light);
    const say = () => {
      const rest = root.classList.contains('is-break');
      duty.textContent = rest ? words.off : words.on;
      duty.setAttribute('aria-label', `${duty.textContent}, ${words.change}`);
    };
    say();
    duty.addEventListener('click', () => {
      const rest = root.classList.toggle('is-break');
      root.classList.remove('is-ping');
      void root.offsetWidth;
      root.classList.add('is-ping');
      say();
      /* What just happened also lands in the list of today. */
      const line = document.createElement('li');
      line.className = 'is-new';
      line.append(
        Object.assign(document.createElement('b'), { textContent: rest ? words.to : words.from }),
        Object.assign(document.createElement('time'), { textContent: new Date().toLocaleTimeString(english ? 'en-GB' : 'id', { hour: '2-digit', minute: '2-digit' }) }),
      );
      root.querySelector('[role="tabpanel"] ul')?.prepend(line);
      send('fms:duty', !rest);
    });
  }

  const tabs = [...root.querySelectorAll('[role="tab"]')];
  const panels = [...root.querySelectorAll('[role="tabpanel"]')];
  const id = `fms-me-${Math.random().toString(36).slice(2, 8)}`;
  const pick = (at, moved) => {
    const before = tabs.findIndex(tab => tab.ariaSelected === 'true');
    tabs.forEach((tab, i) => {
      tab.setAttribute('aria-selected', i === at);
      tab.tabIndex = i === at ? 0 : -1;
      panels[i].hidden = i !== at;
      panels[i].classList.toggle('is-new', !!moved && i === at);
    });
    if (!moved) return;
    panels[at].style.setProperty('--from', at < before ? -1 : 1);
    tabs[at].focus({ preventScroll: true });
  };
  tabs.forEach((tab, i) => {
    tab.id = `${id}-tab-${i}`;
    panels[i].id = `${id}-${i}`;
    panels[i].tabIndex = 0;
    tab.setAttribute('aria-controls', panels[i].id);
    panels[i].setAttribute('aria-labelledby', tab.id);
    tab.addEventListener('click', () => pick(i, true));
    tab.addEventListener('keydown', event => {
      const to = { ArrowRight: i + 1, ArrowLeft: i - 1, Home: 0, End: tabs.length - 1 }[event.key];
      if (to === undefined) return;
      event.preventDefault();
      pick((to + tabs.length) % tabs.length, true);
    });
  });
  pick(0);
}
},

/* Layar daftar harga */
'screen-price-list': document => {
for (const root of document.querySelectorAll('.fms-prices')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { less: 'Fewer', more: 'Add', out: 'Sold out', count: n => `${n} ${n === 1 ? 'item' : 'items'}`, see: 'show order', hide: 'hide order', sent: 'Order sent', fail: 'Not sent yet. Try again.', none: q => `Nothing matches "${q}".` }
    : { less: 'Kurangi', more: 'Tambah', out: 'Habis', count: n => `${n} pilihan`, see: 'lihat pesanan', hide: 'tutup pesanan', sent: 'Pesanan terkirim', fail: 'Belum terkirim. Coba lagi.', none: q => `Tidak ada produk bernama "${q}".` };
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const lively = () => !calm.matches && getComputedStyle(root).getPropertyValue('--motion') > 0;
  const number = value => value.toLocaleString(english ? 'en' : 'id');
  const money = value => `${english ? 'IDR' : 'Rp'}\u00a0${number(value)}`;
  const make = (tag, text = '', more) => Object.assign(document.createElement(tag), { textContent: text }, more);
  const send = (name, detail) => root.dispatchEvent(new CustomEvent(name, { bubbles: true, detail }));
  const [find, nav, cart, order] = ['[type="search"]', 'nav', 'aside', '[data-order]'].map(s => root.querySelector(s));
  root.tabIndex = -1;

  /* The markup only holds names, notes, and prices. Dots, amounts, and buttons are added here. */
  const items = [...root.querySelectorAll('[data-price]')].map(row => {
    const title = row.querySelector('b');
    const name = title.textContent;
    const item = { row, name, price: +row.dataset.price, count: 0, words: row.textContent.toLowerCase(), output: make('output', '0') };
    const note = [...row.childNodes].filter(node => node.nodeType === 3).map(node => node.data).join('').trim();
    const tools = make('span');
    tools.setAttribute('role', 'group');
    tools.setAttribute('aria-label', name);
    const [less, more] = [-1, 1].map(by => {
      const button = make('button', '', { type: 'button' });
      button.dataset[by > 0 ? 'more' : 'less'] = '';
      button.setAttribute('aria-label', `${by > 0 ? words.more : words.less} ${name}`);
      button.addEventListener('click', () => {
        item.count = Math.min(99, Math.max(0, item.count + by));
        if (!item.count) more.focus();
        paint();
        if (by > 0) fly(button);
        send('fms:cart', picked());
      });
      return button;
    });
    tools.append(less, item.output, more);
    row.replaceChildren(title, make('i'), make('data', number(item.price), { value: item.price }), make('small', note), tools, make('em', words.out));
    return item;
  });
  const picked = () => items.filter(item => item.count).map(({ name, price, count }) => ({ name, price, count }));

  const lines = make('div');
  lines.dataset.lines = '';
  lines.append(make('ul'));
  const sum = make('button', '', { type: 'button' });
  sum.dataset.sum = '';
  const [many, total] = [make('span'), make('b')];
  sum.append(many, total);
  order.before(lines, sum);

  let [shown, frame, done] = [0, 0, null];
  const roll = to => {
    cancelAnimationFrame(frame);
    const [from, start, still] = [shown, performance.now(), !lively()];
    const step = now => {
      const t = still ? 1 : Math.min(1, Math.max(0, now - start) / 360);
      shown = Math.round(from + (to - from) * (1 - (1 - t) ** 3));
      total.textContent = money(shown);
      if (t < 1) frame = requestAnimationFrame(step);
    };
    step(start);
  };
  const unfold = open => {
    cart.classList.toggle('is-open', open);
    sum.setAttribute('aria-expanded', open);
    sum.setAttribute('aria-label', `${many.textContent}, ${money(sum.value | 0)}, ${open ? words.hide : words.see}`);
  };
  const paint = () => {
    const now = picked();
    const amount = now.reduce((all, item) => all + item.price * item.count, 0);
    for (const item of items) {
      item.row.classList.toggle('is-picked', item.count > 0);
      if (item.output.textContent !== String(item.count)) item.output.textContent = item.count;
    }
    if (now.length) {
      lines.firstChild.replaceChildren(...now.map(item => {
        const line = make('li');
        line.append(make('b', `${item.count}×`), item.name, make('span', number(item.price * item.count)));
        return line;
      }));
      many.textContent = words.count(now.reduce((all, item) => all + item.count, 0));
      sum.value = amount;
      roll(amount);
    } else shown = 0;
    cart.classList.toggle('is-empty', !now.length && !done);
    order.disabled = !now.length;
    unfold(now.length > 0 && cart.classList.contains('is-open'));
  };
  sum.addEventListener('click', () => unfold(!cart.classList.contains('is-open')));

  /* What was picked jumps into the order. */
  const fly = from => {
    if (!lively()) return;
    const drop = make('i', '', { className: 'fms-prices-drop' });
    root.append(drop);
    const [zero, a, box] = [drop, from, root].map(e => e.getBoundingClientRect());
    const [x, y] = [a.x + a.width / 2 - 9 - zero.x, a.y + a.height / 2 - 9 - zero.y];
    const [X, Y] = [box.x + cart.offsetLeft + 24 - zero.x, box.y + cart.offsetTop - root.scrollTop + 22 - zero.y];
    const end = () => {
      drop.remove();
      cart.classList.remove('is-bump');
      void cart.offsetWidth;
      cart.classList.add('is-bump');
    };
    drop.animate([
      { transform: `translate(${x}px, ${y}px)`, easing: 'cubic-bezier(.2, .6, .5, 1)' },
      { offset: .35, transform: `translate(${x + (X - x) * .3}px, ${Math.min(y, Y) - 44}px)`, easing: 'cubic-bezier(.5, 0, .9, .5)' },
      { transform: `translate(${X}px, ${Y}px) scale(.5)` },
    ], 460).finished.then(end, end);
  };

  /* Send the order. It is only emptied once the kitchen has it. */
  order.addEventListener('click', async () => {
    if (order.ariaBusy) return;
    let wait;
    send('fms:order', { items: picked(), total: +sum.value, until: promise => (wait = promise) });
    order.ariaBusy = true;
    let ok = true;
    try {
      await wait;
    } catch {
      ok = false;
    }
    order.ariaBusy = null;
    done?.remove();
    const note = (done = make('div', ok ? words.sent : words.fail, { className: `fms-prices-done${ok ? '' : ' is-bad'}` }));
    note.setAttribute('role', 'status');
    cart.append(note);
    if (ok) {
      if (cart.contains(document.activeElement)) root.focus({ preventScroll: true });
      for (const item of items) item.count = 0;
      paint();
    }
    setTimeout(() => {
      if (done !== note) return;
      done = null;
      paint();
      setTimeout(() => note.remove(), ok ? 260 : 0);
    }, ok ? 2200 : 2800);
  });

  /* The kitchen ran out: { name, out } */
  root.addEventListener('fms:stock', ({ detail }) => {
    const item = items.find(other => other.name === detail.name);
    if (!item) return;
    item.row.toggleAttribute('data-out', detail.out);
    if (detail.out) item.count = 0;
    paint();
  });

  const links = [...nav.querySelectorAll('a')];
  const parts = links.map(link => root.querySelector(link.hash));
  let told = null; // the group somebody asked for, until they scroll themselves
  const mark = () => {
    const open = parts.filter(part => !part.hidden);
    const edge = nav.getBoundingClientRect().bottom + 24;
    const end = root.scrollTop > 0 && root.scrollTop + root.clientHeight >= root.scrollHeight - 4;
    const now = told ?? (end ? open.at(-1) : null) ?? open.findLast(part => part.getBoundingClientRect().top <= edge) ?? open[0];
    links.forEach((link, i) => {
      const on = parts[i] === now;
      if (on === link.hasAttribute('aria-current')) return;
      if (!on) return link.removeAttribute('aria-current');
      link.setAttribute('aria-current', true);
      nav.scrollTo({ left: link.offsetLeft - 40, behavior: calm.matches ? 'auto' : 'smooth' });
    });
  };
  for (const kind of ['wheel', 'touchmove', 'keydown']) root.addEventListener(kind, () => (told = null), { passive: true });
  root.addEventListener('scroll', mark, { passive: true });
  links.forEach((link, i) =>
    link.addEventListener('click', event => {
      event.preventDefault();
      told = parts[i];
      parts[i].scrollIntoView({ behavior: calm.matches ? 'auto' : 'smooth', block: 'start' });
      mark();
    }),
  );

  const none = make('p', '', { className: 'fms-prices-none', hidden: true });
  none.setAttribute('role', 'status');
  parts.at(-1).after(none);
  find.addEventListener('input', () => {
    const q = find.value.trim().toLowerCase();
    for (const item of items) item.row.hidden = !item.words.includes(q);
    parts.forEach((part, i) => (part.hidden = links[i].hidden = !part.querySelector('[data-price]:not([hidden])')));
    none.hidden = parts.some(part => !part.hidden);
    none.textContent = none.hidden ? '' : words.none(find.value.trim());
    told = null;
    mark();
  });
  paint();
  mark();
}
},

/* Navbar */
'navbar': document => {
for (const root of document.querySelectorAll('.fms-navbar')) {
  const nav = root.querySelector('nav');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const burger = Object.assign(document.createElement('button'), { type: 'button', className: 'fms-navbar-burger', ariaLabel: english ? 'Menu' : 'Menu', innerHTML: '<i></i><i></i>' });
  const panel = Object.assign(document.createElement('div'), { className: 'fms-navbar-panel' });
  const menus = [...nav.querySelectorAll('button')].map((button, i) => {
    const list = button.parentElement.querySelector('ul');
    list.id ||= `fms-navbar-${i}`;
    list.toggleAttribute('data-wide', list.children.length > 3);
    list.hidden = true;
    button.setAttribute('aria-expanded', false);
    button.setAttribute('aria-controls', list.id);
    return { button, list };
  });
  burger.setAttribute('aria-expanded', false);
  root.append(burger, panel);
  let small;
  let now = null;
  let wait;

  const shown = on => {
    root.classList.toggle('is-shown', on);
    burger.setAttribute('aria-expanded', on);
  };
  const open = menu => {
    clearTimeout(wait);
    if (menu === now) return;
    const old = now;
    now = menu;
    for (const each of menus) {
      each.button.setAttribute('aria-expanded', each === menu);
      if (small || menu) each.list.hidden = each !== menu;
    }
    if (small) return;
    root.classList.toggle('is-open', !!menu);
    if (!menu) return;
    const { offsetWidth: w, offsetHeight: h } = menu.list;
    const x = menu.button.getBoundingClientRect().left - root.getBoundingClientRect().left + menu.button.offsetWidth / 2 - w / 2;
    root.classList.toggle('is-moving', !!old);
    panel.style.cssText = `width: ${w}px; height: ${h}px; --x: ${Math.max(0, Math.min(root.offsetWidth - w, x))}px`;
    if (old && !still) menu.list.animate([{ transform: `translateX(${Math.sign(menus.indexOf(menu) - menus.indexOf(old)) * 40}px)`, opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 260, easing: 'cubic-bezier(.2, .8, .3, 1)' });
  };

  /* Narrow bars fold everything into the menu button. */
  const fit = () => {
    const next = root.clientWidth < 620;
    if (next === small) return;
    open(null);
    small = next;
    root.classList.toggle('is-small', small);
    shown(false);
    for (const { button, list } of menus) {
      list.hidden = true;
      (small ? button.parentElement : panel).append(list);
    }
  };
  new ResizeObserver(fit).observe(root);
  fit();
  root.ownerDocument.fonts?.ready.then(fit); // letters change width when the font arrives

  burger.addEventListener('click', () => shown(!root.classList.contains('is-shown')));
  for (const menu of menus) {
    menu.button.addEventListener('click', () => open(menu === now ? null : menu));
    menu.button.addEventListener('pointerenter', event => event.pointerType === 'mouse' && !small && open(menu));
  }
  root.addEventListener('pointerleave', event => {
    if (event.pointerType === 'mouse' && !small) wait = setTimeout(() => open(null), 220);
  });
  panel.addEventListener('pointerenter', () => clearTimeout(wait));
  root.addEventListener('keydown', event => {
    if (event.key === 'ArrowDown' && now && event.target === now.button) {
      event.preventDefault();
      now.list.querySelector('a').focus();
    }
    if (event.key !== 'Escape') return;
    const back = now?.button ?? burger;
    if (now) open(null);
    else shown(false);
    back.focus();
  });
  root.addEventListener('focusout', event => {
    if (!event.relatedTarget || root.contains(event.relatedTarget)) return;
    open(null);
    shown(false);
  });
  addEventListener('pointerdown', event => {
    if (event.composedPath().includes(root)) return;
    open(null);
    shown(false);
  });
}
},

/* Breadcrumb */
'breadcrumb': document => {
for (const root of document.querySelectorAll('.fms-crumbs')) {
  const trail = root.querySelector('ol');
  const items = [...trail.children];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const last = items.at(-1);
  last.innerHTML = `<span>${last.innerHTML}</span>`;
  last.title = last.textContent.trim();
  const more = Object.assign(document.createElement('li'), { hidden: true, innerHTML: `<button type="button" aria-expanded="false" aria-label="${english ? 'Hidden levels' : 'Tingkat yang disembunyikan'}">\u2026</button>` });
  const list = document.createElement('ul');
  const button = more.firstChild;
  items[0].after(more);
  root.append(list);

  const toggle = open => {
    root.classList.toggle('is-open', open);
    button.setAttribute('aria-expanded', open);
  };
  /* Hides levels from the second one on until the rest fits, and lists them under the dots. */
  const fit = () => {
    const middle = items.slice(1, -1);
    for (const item of middle) item.hidden = false;
    more.hidden = true;
    const full = () => {
      last.style.flexShrink = 0;
      const wide = trail.scrollWidth > trail.clientWidth;
      last.style.flexShrink = '';
      return wide;
    };
    const gone = [];
    while (middle.length && full()) {
      const item = middle.shift();
      item.hidden = true;
      more.hidden = false;
      gone.push(item);
    }
    if (!gone.length) toggle(false);
    list.replaceChildren(...gone.map(item => {
      const row = document.createElement('li');
      row.append(item.firstElementChild.cloneNode(true));
      return row;
    }));
    list.style.left = `${more.offsetLeft}px`;
  };

  button.addEventListener('click', () => {
    toggle(!root.classList.contains('is-open'));
    if (root.classList.contains('is-open')) list.querySelector('a')?.focus({ preventScroll: true });
  });
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    toggle(false);
    button.focus();
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  new ResizeObserver(fit).observe(root);
  root.ownerDocument.fonts?.ready.then(fit); // letters change width when the font arrives
  fit();
}
},

/* Command palette */
'command-palette': document => {
for (const root of document.querySelectorAll('.fms-command')) {
  const opener = root.querySelector('button');
  const dialog = root.querySelector('dialog');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { hint: 'Type what you need', recent: 'Recent', none: query => `Nothing matches "${query}".` } : { hint: 'Ketik yang dicari', recent: 'Terakhir dipakai', none: query => `Tidak ada yang cocok dengan "${query}".` };
  const mac = /Mac|iPhone|iPad/.test(navigator.platform);
  opener.querySelector('kbd').textContent = mac ? '\u2318 K' : 'Ctrl K';

  const items = [...dialog.querySelectorAll('a, button')].map((el, i) => {
    el.id = `fms-command-${i}`;
    el.setAttribute('role', 'option');
    el.tabIndex = -1;
    return { el, name: el.textContent.trim(), more: el.dataset.words ?? '', group: el.closest('ul').dataset.group, keys: el.dataset.keys };
  });
  const list = Object.assign(document.createElement('div'), { className: 'fms-command-list', id: 'fms-command-list', role: 'listbox', ariaLabel: dialog.getAttribute('aria-label') });
  const field = Object.assign(document.createElement('label'), { innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5"/></svg><input type="text" role="combobox" aria-expanded="true" aria-controls="fms-command-list" autocomplete="off" spellcheck="false">' });
  const input = field.querySelector('input');
  const glow = Object.assign(document.createElement('i'), { className: 'fms-command-glow' });
  input.placeholder = words.hint;
  input.setAttribute('aria-label', dialog.getAttribute('aria-label'));
  dialog.replaceChildren(field, list);
  let shown = [];
  let at = 0;
  let recent = [];

  /* Letters may be skipped: "lpb" finds Laporan bulanan. Lower scores come first. */
  const score = (text, query) => {
    const hay = text.toLowerCase();
    const whole = hay.indexOf(query);
    if (whole >= 0) return { value: whole ? 10 + whole : 0, spots: [...query].map((_, i) => whole + i) };
    const spots = [];
    let from = 0;
    for (const letter of query.replace(/\s/g, '')) {
      const next = hay.indexOf(letter, from);
      if (next < 0) return null;
      spots.push(next);
      from = next + 1;
    }
    return { value: 100 + spots.at(-1) - spots[0], spots };
  };
  const point = (i, scroll = true) => {
    at = i;
    shown.forEach((item, n) => item.el.setAttribute('aria-selected', n === at));
    const el = shown[at]?.el;
    glow.hidden = !el;
    if (!el) return input.removeAttribute('aria-activedescendant');
    input.setAttribute('aria-activedescendant', el.id);
    glow.style.cssText = `height: ${el.offsetHeight}px; transform: translateY(${el.offsetTop}px)`;
    if (scroll) el.scrollIntoView({ block: 'nearest' });
  };
  const draw = () => {
    const query = input.value.trim().toLowerCase();
    const found = items
      .map(item => ({ item, hit: query ? score(item.name, query) ?? (score(item.more, query)?.value < 100 ? { value: 60, spots: [] } : null) : { value: 0, spots: [] } }))
      .filter(entry => entry.hit)
      .sort((a, b) => a.hit.value - b.hit.value);
    const groups = new Map();
    for (const { item, hit } of found) {
      const name = !query && recent.includes(item) ? words.recent : item.group;
      item.el.innerHTML = `<span>${[...item.name].map((letter, i) => (hit.spots.includes(i) ? `<mark>${letter}</mark>` : letter.replace('<', '&lt;'))).join('')}</span>` + (item.keys ? `<kbd>${item.keys}</kbd>` : '');
      groups.set(name, [...(groups.get(name) ?? []), item]);
    }
    const order = [...groups].sort((a, b) => (b[0] === words.recent) - (a[0] === words.recent));
    shown = order.flatMap(([, group]) => group);
    list.replaceChildren(glow, ...order.flatMap(([name, group]) => {
      const title = Object.assign(document.createElement('h4'), { textContent: name, role: 'presentation' });
      const rows = Object.assign(document.createElement('div'), { role: 'group', ariaLabel: name });
      rows.append(title, ...group.map(item => item.el));
      return [rows];
    }));
    if (!shown.length) list.append(Object.assign(document.createElement('p'), { textContent: words.none(input.value.trim()) }));
    point(0);
  };
  const open = () => {
    if (dialog.open) return;
    input.value = '';
    dialog.showModal();
    draw();
    input.focus();
  };
  const run = item => {
    recent = [item, ...recent.filter(other => other !== item)].slice(0, 3);
    dialog.close();
    root.dispatchEvent(new CustomEvent('fms:command', { bubbles: true, detail: item.el.value || item.el.href }));
  };

  opener.addEventListener('click', open);
  input.addEventListener('input', draw);
  input.addEventListener('keydown', event => {
    const to = { ArrowDown: at + 1, ArrowUp: at - 1 + shown.length }[event.key];
    if (to !== undefined && shown.length) {
      event.preventDefault();
      point(to % shown.length);
    }
    if (event.key === 'Enter') {
      event.preventDefault();
      shown[at]?.el.click();
    }
  });
  list.addEventListener('pointermove', event => {
    const i = shown.findIndex(item => item.el === event.target.closest('[role="option"]'));
    if (i >= 0 && i !== at) point(i, false);
  });
  list.addEventListener('click', event => {
    const item = shown.find(each => each.el === event.target.closest('[role="option"]'));
    if (item) run(item);
  });
  dialog.addEventListener('click', event => event.target === dialog && dialog.close());
  addEventListener('keydown', event => {
    if (event.key.toLowerCase() !== 'k' || !(event.metaKey || event.ctrlKey)) return;
    event.preventDefault();
    if (dialog.open) dialog.close();
    else open();
  });
}
},

/* Daftar isi */
'toc': document => {
for (const root of document.querySelectorAll('.fms-toc')) {
  const nav = root.querySelector('nav');
  const links = [...nav.querySelectorAll('a')];
  const heads = links.map(link => root.querySelector(link.getAttribute('href')) ?? root.getRootNode().querySelector(link.getAttribute('href')));
  // Works for the page itself, or for one scrolling box around the text.
  const box = root.querySelector('article');
  const scrolls = box.scrollHeight > box.clientHeight + 2 && /auto|scroll/.test(getComputedStyle(box).overflowY);
  const top = () => (scrolls ? box.getBoundingClientRect().top : 0);
  let held = 0;

  const mark = i => {
    const link = links[i];
    if (link.getAttribute('aria-current')) return;
    for (const other of links) other.removeAttribute('aria-current');
    link.setAttribute('aria-current', 'location');
    nav.style.setProperty('--y', link.offsetTop);
    nav.style.setProperty('--h', link.offsetHeight);
    if (nav.scrollWidth > nav.clientWidth) nav.scrollTo({ left: link.offsetLeft - 20, behavior: 'smooth' });
  };
  const spy = () => {
    if (Date.now() < held) return;
    const end = scrolls ? box.scrollTop + box.clientHeight >= box.scrollHeight - 2 : innerHeight + scrollY >= root.ownerDocument.documentElement.scrollHeight - 2;
    const line = top() + 30;
    mark(end ? links.length - 1 : Math.max(0, heads.findLastIndex(head => head.getBoundingClientRect().top <= line)));
  };

  nav.addEventListener('click', event => {
    const i = links.indexOf(event.target.closest('a'));
    if (i < 0) return;
    event.preventDefault();
    held = Date.now() + 700; // the headings passed on the way do not light up
    mark(i);
    const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
    (scrolls ? box : root.ownerDocument.defaultView).scrollBy({ top: heads[i].getBoundingClientRect().top - top() - 4, behavior: still ? 'auto' : 'smooth' });
    heads[i].tabIndex = -1;
    heads[i].focus({ preventScroll: true });
  });
  (scrolls ? box : root.ownerDocument.defaultView).addEventListener('scroll', spy, { passive: true });
  new ResizeObserver(() => {
    root.classList.toggle('is-narrow', root.clientWidth < 420);
    const now = links.find(link => link.getAttribute('aria-current'));
    now?.removeAttribute('aria-current');
    if (now) mark(links.indexOf(now));
    else spy();
  }).observe(root);
}
},

/* Footer */
'footer': document => {
for (const root of document.querySelectorAll('.fms-footer')) {
  const name = root.querySelector('b');
  for (const letter of name.getAttribute('aria-label')) name.append(Object.assign(document.createElement('i'), { textContent: letter, ariaHidden: 'true' }));
  name.setAttribute('role', 'img');
}
},

/* Grid */
'grid': document => {
for (const root of document.querySelectorAll('.fms-grid')) {
  const list = root.querySelector('ul');
  const size = root.querySelector('input[type="range"]');
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const columns = () => getComputedStyle(list).gridTemplateColumns.split(' ').length;
  const look = () => new Map([...list.children].map(item => [item, [item.offsetLeft, item.offsetTop]]));
  let [count, places, wait] = [0, new Map(), 0];

  /* Tiles glide only when they change column. While the width itself changes they simply follow it. */
  const settle = always => {
    const before = places;
    const [was, now] = [count, columns()];
    places = look();
    count = now;
    if (calm.matches || !was || (was === now && !always)) return;
    const style = getComputedStyle(root);
    const lively = +style.getPropertyValue('--motion') > 0;
    const time = { duration: lively ? 480 : 200, easing: lively ? style.getPropertyValue('--spring') : 'ease-out' };
    root.classList.add('is-gliding'); // a tile on its way in from the side must not widen the page
    clearTimeout(wait);
    wait = setTimeout(() => root.classList.remove('is-gliding'), time.duration + 60);
    for (const [item, [x, y]] of places) {
      const from = before.get(item);
      if (!from) item.animate([{ opacity: 0, transform: 'scale(.7)' }, { opacity: 1, transform: 'none' }], time);
      else if (from[0] !== x || from[1] !== y) {
        const now = new DOMMatrix(getComputedStyle(item).transform); // still on its way from the last change
        item.animate([{ transform: `translate(${from[0] - x + now.e}px, ${from[1] - y + now.f}px)` }, { transform: 'none' }], time);
      }
    }
  };
  size?.addEventListener('input', () => {
    root.style.setProperty('--min', `${size.value}px`);
    settle();
  });
  if (size) root.style.setProperty('--min', `${size.value}px`);
  new ResizeObserver(() => settle()).observe(list);
  new MutationObserver(() => settle(true)).observe(list, { childList: true });
}
},

/* Divider */
'divider': document => {
for (const root of document.querySelectorAll('.fms-divider:not([data-vertical])')) {
  if (!(+getComputedStyle(root).getPropertyValue('--motion') > 0) || matchMedia('(prefers-reduced-motion: reduce)').matches) continue;
  const middle = 22;
  const string = '<svg aria-hidden="true"><path d="M1 22H4000"/></svg>';
  const plain = !root.textContent.trim();
  root.insertAdjacentHTML('afterbegin', string);
  if (!plain) root.insertAdjacentHTML('beforeend', string);
  root.classList.add('is-string');
  root.classList.toggle('is-plain', plain);

  for (const svg of root.querySelectorAll('svg')) {
    const path = svg.firstElementChild;
    let [at, pull, held, wait] = [0, 0, false, 0];
    const draw = y => {
      const wide = svg.clientWidth - 1;
      path.setAttribute('d', Math.abs(y) < 0.2 ? 'M1 22H4000' : `M1 ${middle}Q${at.toFixed(1)} ${(middle + y * 2).toFixed(1)} ${wide} ${middle}`);
    };
    /* Let go and it swings back: a cosine that dies out. */
    const release = () => {
      if (!held) return;
      held = false;
      const [start, from] = [performance.now(), pull];
      cancelAnimationFrame(wait);
      const swing = now => {
        const t = (now - start) / 1000;
        const y = from * Math.cos(t * 46) * Math.exp(-t * 4.6);
        draw(y);
        if (t < 1.4 && !held) wait = requestAnimationFrame(swing);
        else if (!held) draw(0);
      };
      wait = requestAnimationFrame(swing);
    };
    let last = null;
    svg.addEventListener('pointermove', event => {
      const box = svg.getBoundingClientRect();
      const y = event.clientY - box.top - middle;
      const crossed = last !== null && Math.sign(y) !== Math.sign(last);
      last = y;
      if (!held && (crossed || Math.abs(y) < 4)) {
        held = true;
        cancelAnimationFrame(wait);
      }
      if (!held) return;
      at = Math.min(box.width * 0.85, Math.max(box.width * 0.15, event.clientX - box.left));
      pull = y;
      if (Math.abs(y) > 15) release();
      else draw(y);
    });
    for (const type of ['pointerleave', 'pointercancel', 'pointerup'])
      svg.addEventListener(type, () => {
        last = null;
        release();
      });
  }
}
},

/* Panel geser */
'split-pane': document => {
for (const root of document.querySelectorAll('.fms-panes')) {
  const [first] = root.children;
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const min = +(root.dataset.min ?? 110);
  const start = parseFloat(root.style.getPropertyValue('--at')) || 50;
  const bar = Object.assign(document.createElement('div'), { tabIndex: 0, role: 'separator' });
  bar.setAttribute('role', 'separator');
  bar.setAttribute('aria-label', english ? 'Resize panels' : 'Ubah ukuran panel');
  bar.setAttribute('aria-valuemin', 0);
  bar.setAttribute('aria-valuemax', 100);
  first.after(bar);

  const key = root.dataset.key && `fms-panes-${root.dataset.key}`;
  let [at, open] = [start, start];
  try {
    if (key && localStorage.getItem(key) !== null) at = +localStorage.getItem(key);
  } catch {} // storage can be blocked

  const tall = () => root.classList.contains('is-tall');
  const length = () => (tall() ? root.clientHeight : root.clientWidth);
  const limits = () => {
    const low = Math.min(45, (min / length()) * 100);
    return [low, 100 - low];
  };
  const paint = value => {
    root.style.setProperty('--at', `${value.toFixed(2)}%`);
    root.classList.toggle('is-shut', value === 0);
    bar.setAttribute('aria-valuenow', Math.round(value));
  };
  /* Past half of the smallest size the first panel folds away; Enter or a pull brings it back. */
  const settle = (value, glide = true) => {
    const [low, high] = limits();
    at = value < low / 2 ? 0 : Math.min(high, Math.max(low, value));
    if (at) open = at;
    root.classList.toggle('is-gliding', glide);
    paint(at);
    if (glide) setTimeout(() => root.classList.remove('is-gliding'), 700);
    try {
      if (key) localStorage.setItem(key, at.toFixed(2));
    } catch {}
    root.dispatchEvent(new CustomEvent('fms:resize', { bubbles: true, detail: at }));
  };

  let from = null;
  bar.addEventListener('pointerdown', event => {
    if (event.button) return;
    bar.setPointerCapture(event.pointerId);
    bar.classList.add('is-held');
    root.classList.remove('is-gliding');
    from = { pointer: tall() ? event.clientY : event.clientX, at };
  });
  bar.addEventListener('pointermove', event => {
    if (!from) return;
    const value = from.at + (((tall() ? event.clientY : event.clientX) - from.pointer) / length()) * 100;
    const [low, high] = limits();
    // Pulling past the limit gets heavier, like rubber.
    from.now = value < low / 2 ? 0 : value < low ? low - (low - value) * 0.35 : value > high ? high + (value - high) * 0.25 : value;
    paint(from.now);
  });
  const drop = () => {
    bar.classList.remove('is-held');
    if (from?.now !== undefined) settle(from.now);
    from = null;
  };
  bar.addEventListener('pointerup', drop);
  bar.addEventListener('pointercancel', drop);
  bar.addEventListener('dblclick', () => settle(start));
  bar.addEventListener('keydown', event => {
    const step = { ArrowLeft: -4, ArrowUp: -4, ArrowRight: 4, ArrowDown: 4 }[event.key];
    const [low, high] = limits();
    if (step) settle(at === 0 ? (step > 0 ? low : 0) : at + step < low && at > low ? low : at === low && step < 0 ? 0 : at + step);
    else if (event.key === 'Home') settle(low);
    else if (event.key === 'End') settle(high);
    else if (event.key === 'Enter') settle(at ? 0 : open);
    else return;
    event.preventDefault();
  });

  // On a narrow screen the panels stack and the bar lies down.
  new ResizeObserver(() => {
    const flip = root.dataset.stack === 'always' || (root.dataset.stack !== 'never' && root.clientWidth < 420);
    root.classList.toggle('is-tall', flip);
    bar.setAttribute('aria-orientation', flip ? 'horizontal' : 'vertical');
    if (!from) paint(at);
  }).observe(root);
}
},

/* Header halaman */
'page-header': document => {
for (const root of document.querySelectorAll('.fms-pagehead')) {
  const bar = root.querySelector(':scope > div');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');

  /* Actions that do not fit move into a menu, last one first. */
  const actions = [...(bar?.querySelectorAll('button:not([data-main])') ?? [])];
  const main = bar?.querySelector('[data-main]');
  const more = Object.assign(document.createElement('button'), {
    type: 'button',
    innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="5.5" cy="12" r="2.1"/><circle cx="12" cy="12" r="2.1"/><circle cx="18.5" cy="12" r="2.1"/></svg>',
  });
  more.dataset.more = '';
  more.setAttribute('aria-label', english ? 'More actions' : 'Aksi lainnya');
  more.setAttribute('aria-expanded', false);
  const menu = document.createElement('div');
  menu.setAttribute('popover', 'manual');

  const toggle = open => {
    if (open === (more.getAttribute('aria-expanded') === 'true')) return;
    more.setAttribute('aria-expanded', open);
    if (!open) return menu.hidePopover?.();
    menu.showPopover?.();
    const at = more.getBoundingClientRect();
    menu.style.left = `${Math.max(8, Math.min(at.right, innerWidth - 8) - menu.offsetWidth)}px`;
    menu.style.top = `${at.bottom + 6 + menu.offsetHeight > innerHeight ? Math.max(8, at.top - 6 - menu.offsetHeight) : at.bottom + 6}px`;
    menu.querySelector('button').focus();
  };
  const fit = () => {
    root.classList.toggle('is-wide', root.clientWidth >= 560);
    if (!bar || !actions.length) return;
    const focused = menu.contains(root.getRootNode().activeElement);
    toggle(false);
    more.remove();
    for (const action of actions) main ? main.before(action) : bar.append(action);
    const gap = parseFloat(getComputedStyle(bar).columnGap) || 0;
    const need = list => list.reduce((sum, item) => sum + item.offsetWidth + gap, -gap);
    let wide = 0;
    if (main) {
      main.style.flex = 'none'; // it may stretch, so measure what its text needs
      wide = main.offsetWidth + gap;
      main.style.flex = '';
    }
    const shown = [...actions];
    if (need(shown) + wide > bar.clientWidth) {
      const room = bar.clientWidth - wide - gap - actions[0].offsetHeight; // the menu button is square
      while (shown.length && need(shown) > room) shown.pop();
      shown.length ? shown.at(-1).after(more) : bar.prepend(more);
      menu.replaceChildren(...actions.slice(shown.length));
      if (focused) more.focus();
    }
  };
  if (bar) {
    bar.append(menu);
    more.addEventListener('click', () => toggle(more.getAttribute('aria-expanded') !== 'true'));
    menu.addEventListener('click', () => toggle(false));
    addEventListener('pointerdown', event => !event.composedPath().includes(more) && !event.composedPath().includes(menu) && toggle(false));
    addEventListener('scroll', () => toggle(false), { capture: true, passive: true });
    root.addEventListener('keydown', event => {
      const items = [...menu.querySelectorAll('button')];
      const at = items.indexOf(event.target);
      if (event.key === 'Escape' && more.getAttribute('aria-expanded') === 'true') {
        event.stopPropagation();
        toggle(false);
        more.focus();
      } else if (at >= 0 && (event.key === 'ArrowDown' || event.key === 'ArrowUp')) {
        event.preventDefault();
        items[(at + (event.key === 'ArrowDown' ? 1 : -1) + items.length) % items.length].focus();
      }
    });
  }
  fit();
  root.ownerDocument.fonts?.ready.then(fit); // letters change width when the font arrives
  let width = root.clientWidth;
  new ResizeObserver(() => {
    if (root.clientWidth === width) return;
    width = root.clientWidth;
    requestAnimationFrame(fit);
  }).observe(root);

  /* Stuck to the top: smaller, while the space it gave up stays reserved below. */
  if ('sticky' in root.dataset) {
    const above = root.parentElement ?? root.getRootNode().host;
    let offset = root.getBoundingClientRect().top - above.getBoundingClientRect().top;
    addEventListener('scroll', ({ target }) => {
      const box = target.nodeType === 1 ? target : null; // null: the page itself scrolled
      if (box && !box.contains(root)) return;
      const edge = (box?.getBoundingClientRect().top ?? 0) + (parseFloat(getComputedStyle(root).top) || 0);
      const [top, start] = [root.getBoundingClientRect().top, above.getBoundingClientRect().top];
      if (top > edge + 1) offset = top - start;
      const stuck = start + offset < edge - 1;
      if (stuck === root.classList.contains('is-stuck')) return;
      const tall = root.offsetHeight;
      root.classList.toggle('is-stuck', stuck);
      root.style.marginBottom = stuck ? `${tall - root.offsetHeight}px` : '';
    }, { capture: true, passive: true });
  }
}
},

/* Kerangka aplikasi */
'app-shell': document => {
for (const root of document.querySelectorAll('.fms-shell')) {
  const frame = root.firstElementChild;
  const nav = frame.querySelector('nav');
  const main = frame.querySelector('main');
  const fold = frame.querySelector('[data-fold]');
  const patch = document.createElement('i');
  patch.className = 'is-still';
  nav.prepend(patch);

  const follow = () => {
    const link = nav.querySelector('[aria-current]');
    patch.hidden = !link;
    if (!link) return;
    patch.style.width = `${link.offsetWidth}px`;
    patch.style.height = `${link.offsetHeight}px`;
    patch.style.transform = `translate(${link.offsetLeft}px, ${link.offsetTop}px)`;
  };
  follow();
  // The menu changes shape with the width; the patch jumps along instead of flying across.
  new ResizeObserver(() => {
    patch.classList.add('is-still');
    follow();
    requestAnimationFrame(() => patch.classList.remove('is-still'));
  }).observe(nav);

  nav.addEventListener('click', event => {
    const link = event.target.closest('a');
    if (!link || link.hasAttribute('aria-current')) return;
    nav.querySelector('[aria-current]')?.removeAttribute('aria-current');
    link.setAttribute('aria-current', 'page');
    follow();
    // Cancel this event to load the page yourself, for example with fetch or a router.
    const go = root.dispatchEvent(new CustomEvent('fms:navigate', { bubbles: true, cancelable: true, detail: link.getAttribute('href') }));
    if (!go) event.preventDefault();
  });

  const key = root.dataset.key && `fms-shell-${root.dataset.key}`;
  const set = folded => {
    frame.classList.toggle('is-folded', folded);
    fold?.setAttribute('aria-expanded', !folded);
    // Folded links show only an icon, so their name moves to a tooltip.
    for (const link of nav.querySelectorAll('a')) folded ? (link.title = link.textContent.trim()) : link.removeAttribute('title');
  };
  try {
    set(key ? localStorage.getItem(key) === '1' : false);
  } catch {
    set(false); // storage can be blocked
  }
  fold?.addEventListener('click', () => {
    const folded = !frame.classList.contains('is-folded');
    set(folded);
    try {
      if (key) localStorage.setItem(key, folded ? '1' : '0');
    } catch {}
  });
  main.tabIndex = -1;
}
},

/* Kolom samping */
'sidebar-layout': document => {
for (const root of document.querySelectorAll('.fms-aside')) {
  const [side, content] = root.children;
  const button = root.querySelector('[data-hide]');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const hide = button?.textContent.trim();
  const show = button?.dataset.show || (english ? 'Show filters' : 'Tampilkan saringan');
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  new ResizeObserver(() => root.classList.toggle('is-tall', content.offsetTop > side.offsetTop + side.offsetHeight - 4)).observe(root);

  button?.setAttribute('aria-expanded', true);
  button?.addEventListener('click', () => {
    const alone = root.classList.toggle('is-alone');
    button.textContent = alone ? show : hide;
    button.setAttribute('aria-expanded', !alone);
    root.dispatchEvent(new CustomEvent('fms:side', { bubbles: true, detail: !alone }));
    // Below each other there is no edge to slide under, so the side only fades.
    if (!alone && root.classList.contains('is-tall') && !calm.matches) side.animate([{ opacity: 0 }, { opacity: 1 }], 250);
  });
}
},

/* Dua kolom */
'split-layout': document => {
for (const root of document.querySelectorAll('.fms-duo')) {
  const figure = root.querySelector('figure');
  const slips = [...root.querySelectorAll('figure li')].map(element => ({ element, angle: 0, speed: 0 }));
  const lively = +getComputedStyle(root).getPropertyValue('--motion') > 0 && !matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (!lively || !slips.length) continue;

  /* Each slip is a pendulum. A passing pointer pushes the ones it brushes. */
  let [running, before] = [false, 0];
  const swing = now => {
    // Counted in sixtieths of a second, so a 120 Hz screen moves at the same pace.
    const k = Math.min(3, Math.max(0, now - before) * 0.06);
    before = now;
    let awake = false;
    for (const slip of slips) {
      slip.speed = (slip.speed - slip.angle * 0.022 * k) * 0.965 ** k;
      slip.angle += slip.speed * k;
      if (Math.abs(slip.speed) + Math.abs(slip.angle) > 0.05) awake = true;
      else slip.angle = slip.speed = 0;
      slip.element.style.setProperty('--swing', slip.angle.toFixed(2));
    }
    running = awake;
    if (awake) requestAnimationFrame(swing);
  };
  const push = (x, force) => {
    for (const slip of slips) {
      const box = slip.element.getBoundingClientRect();
      const far = Math.abs(x - box.left - box.width / 2) / box.width;
      if (far < 1) slip.speed = Math.max(-2.6, Math.min(2.6, slip.speed - force * (1 - far) * 0.09));
    }
    if (!running) {
      running = true;
      before = performance.now();
      requestAnimationFrame(swing);
    }
  };
  figure.addEventListener('pointermove', event => push(event.clientX, event.movementX));
  figure.addEventListener('pointerdown', event => push(event.clientX, 26));
}
},

/* Tengah layar */
'center-layout': document => {
for (const root of document.querySelectorAll('.fms-center')) {
  const form = root.querySelector('form');
  const input = root.querySelector('input');
  if (!form || !input) continue;
  const play = name => {
    input.classList.remove('is-typed', 'is-empty');
    void input.offsetWidth; // start the animation again
    input.classList.add(name);
  };
  form.noValidate = true;
  input.addEventListener('input', () => {
    input.value = input.value.replace(/\D/g, '');
    if (input.value) play('is-typed');
  });
  form.addEventListener('submit', event => {
    event.preventDefault();
    if (!+input.value) {
      play('is-empty');
      input.focus();
      return;
    }
    root.dispatchEvent(new CustomEvent('fms:enter', { bubbles: true, detail: input.value }));
  });
}
},

/* Bento */
'bento': document => {
for (const root of document.querySelectorAll('.fms-bento')) {
  // The outer element measures the width, an inner one holds the columns.
  const grid = document.createElement('div');
  grid.append(...root.children);
  root.append(grid);
  const tiles = [...grid.children];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? ['Enlarge', 'Shrink'] : ['Perbesar', 'Kecilkan'];
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const icon = big => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${big ? 'M19.5 4.5 14 10m0-4.5V10h4.5M4.5 19.5 10 14m0 4.5V14H5.5' : 'M14 10l5.5-5.5M15 4.5h4.5V9M10 14l-5.5 5.5M9 19.5H4.5V15'}"/></svg>`;

  const paint = () => {
    for (const tile of tiles) {
      const big = tile.classList.contains('is-big');
      const button = tile.querySelector('button');
      button.innerHTML = icon(big);
      button.setAttribute('aria-expanded', big);
      button.setAttribute('aria-label', `${words[+big]} ${tile.querySelector('h3')?.textContent ?? ''}`.trim());
    }
  };
  /* Every tile starts from where it was: the box stretches, its text only moves. */
  const change = act => {
    const before = new Map(tiles.map(tile => [tile, tile.getBoundingClientRect()]));
    act();
    paint();
    if (calm.matches) return;
    const style = getComputedStyle(root);
    const lively = +style.getPropertyValue('--motion') > 0;
    const time = { duration: lively ? 520 : 220, easing: lively ? 'cubic-bezier(.34, 1.3, .5, 1)' : 'cubic-bezier(.3, 0, .2, 1)' };
    for (const [tile, from] of before) {
      const to = tile.getBoundingClientRect();
      const [dx, dy, sx, sy] = [from.left - to.left, from.top - to.top, from.width / to.width, from.height / to.height];
      if (dx || dy) tile.animate([{ transform: `translate(${dx}px, ${dy}px)` }, { transform: 'none' }], time);
      if (Math.abs(sx - 1) + Math.abs(sy - 1) < 0.02) continue;
      tile.animate([{ transform: `scale(${sx}, ${sy})`, transformOrigin: '0 0' }, { transform: 'none', transformOrigin: '0 0' }], { ...time, pseudoElement: '::before' });
      for (const part of tile.children) part.animate([{ opacity: 0 }, { opacity: 0, offset: 0.25 }, { opacity: 1 }], { duration: time.duration * 0.7 });
    }
  };

  for (const tile of tiles) {
    tile.classList.toggle('is-big', tile.dataset.size === '2x2');
    if (tile.dataset.size === '2x2') delete tile.dataset.size;
    const value = tile.querySelector('b');
    value?.style.setProperty('--long', Math.max(2, value.textContent.trim().length)); // long numbers get smaller type
    tile.insertAdjacentHTML('beforeend', '<button type="button"></button>');
    tile.addEventListener('click', event => {
      if (event.target.closest('a, input, select, textarea')) return;
      const big = !tile.classList.contains('is-big');
      change(() => tiles.forEach(other => other.classList.toggle('is-big', other === tile && big)));
      root.dispatchEvent(new CustomEvent('fms:focus', { bubbles: true, detail: big ? tiles.indexOf(tile) : -1 }));
    });
  }
  paint();
}
},

/* Masonry */
'masonry': document => {
for (const root of document.querySelectorAll('.fms-masonry')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? ['Read all', 'Show less'] : ['Baca semua', 'Ringkas'];
  let [columns, wait] = [0, 0];

  const lay = glide => {
    const style = getComputedStyle(root);
    const gap = parseFloat(style.columnGap) || 0;
    const min = parseFloat(style.getPropertyValue('--min')) || 210;
    const count = Math.max(1, Math.floor((root.clientWidth + gap) / (min + gap)));
    const wide = (root.clientWidth - gap * (count - 1)) / count;
    const cards = [...root.children];
    if (glide || (columns > 0 && columns !== count)) {
      root.classList.add('is-gliding');
      clearTimeout(wait);
      wait = setTimeout(() => root.classList.remove('is-gliding'), 900);
    }
    columns = count;
    for (const card of cards) card.style.width = `${wide}px`;
    const tall = cards.map(card => card.offsetHeight);
    const ends = Array(count).fill(0);
    cards.forEach((card, i) => {
      // Near equal columns count as equal, so the next card goes left first.
      const at = ends.findIndex(end => end <= Math.min(...ends) + 12);
      card.style.transform = `translate(${at * (wide + gap)}px, ${ends[at]}px)`;
      ends[at] += tall[i] + gap;
    });
    root.style.height = `${Math.max(0, Math.max(...ends) - gap)}px`;
  };
  root.classList.add('is-laid');

  /* Long text is cut at four lines, with a button that opens it. */
  for (const text of root.querySelectorAll('p')) {
    text.classList.add('is-cut');
    lay();
    if (text.scrollHeight <= text.clientHeight + 2) {
      text.classList.remove('is-cut');
      continue;
    }
    const button = Object.assign(document.createElement('button'), { type: 'button', textContent: words[0] });
    button.setAttribute('aria-expanded', false);
    button.addEventListener('click', () => {
      const open = !text.classList.toggle('is-cut');
      button.textContent = words[+open];
      button.setAttribute('aria-expanded', open);
      lay(true);
    });
    text.after(button);
  }
  lay();

  let width = root.clientWidth;
  new ResizeObserver(() => {
    if (root.clientWidth === width) return;
    width = root.clientWidth;
    lay();
  }).observe(root);
  new MutationObserver(() => lay(true)).observe(root, { childList: true });
  root.addEventListener('load', () => lay(true), true); // pictures arrive later than their cards
  document.fonts?.ready.then(() => lay());
}
},

/* Baris geser */
'rail': document => {
for (const root of document.querySelectorAll('.fms-rail')) {
  const list = root.querySelector('ul');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const icon = d => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${d}"/></svg>`;
  const nav = document.createElement('nav');
  nav.setAttribute('aria-label', english ? 'Scroll' : 'Geser');
  nav.innerHTML = `<button type="button" aria-label="${english ? 'Back' : 'Sebelumnya'}">${icon('m14.500 6-6 6 6 6')}</button><button type="button" aria-label="${english ? 'Next' : 'Berikutnya'}">${icon('m9.500 6 6 6-6 6')}</button>`;
  list.before(nav);
  list.tabIndex = 0;
  if (!list.getAttribute('aria-label')) list.setAttribute('aria-label', root.getAttribute('aria-label') || root.querySelector('h2')?.textContent || '');
  const [back, next] = nav.children;
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const lively = () => !calm.matches && +getComputedStyle(root).getPropertyValue('--motion') > 0;

  const edges = () => {
    const [left, right] = [list.scrollLeft, list.scrollWidth - list.clientWidth - list.scrollLeft];
    list.style.setProperty('--left', `${Math.min(26, Math.max(0, left))}px`);
    list.style.setProperty('--right', `${Math.min(26, Math.max(0, right))}px`);
    back.setAttribute('aria-disabled', left < 2);
    next.setAttribute('aria-disabled', right < 2);
    nav.hidden = list.scrollWidth <= list.clientWidth + 2;
  };
  const step = way => list.scrollBy({ left: way * Math.max(list.firstElementChild.offsetWidth, list.clientWidth * 0.75), behavior: calm.matches ? 'auto' : 'smooth' });
  back.addEventListener('click', () => step(-1));
  next.addEventListener('click', () => step(1));

  /* Cards lean into the speed and straighten up when it stops. */
  let [last, lean, frame, before] = [list.scrollLeft, 0, 0, 0];
  const settle = now => {
    // Counted in sixtieths of a second, so a 120 Hz screen moves at the same pace.
    const k = Math.min(3, Math.max(0.1, (now - before) * 0.06));
    before = now;
    const speed = (list.scrollLeft - last) / k;
    last = list.scrollLeft;
    lean += (Math.max(-9, Math.min(9, speed * 0.32)) - lean) * (1 - 0.78 ** k);
    const still = Math.abs(lean) < 0.05 && !speed;
    list.style.setProperty('--lean', still ? 0 : lean.toFixed(2));
    frame = still ? 0 : requestAnimationFrame(settle);
  };
  list.addEventListener('scroll', () => {
    edges();
    if (frame || !lively()) return;
    before = performance.now();
    frame = requestAnimationFrame(settle);
  }, { passive: true });

  /* A mouse can pull the row; let go and it glides on. Fingers already do this. */
  let grab = null;
  list.addEventListener('pointerdown', event => {
    if (event.pointerType !== 'mouse' || event.button) return;
    grab = { x: event.clientX, from: list.scrollLeft, speed: 0, at: event.clientX, moved: false };
  });
  addEventListener('pointermove', event => {
    if (!grab) return;
    const by = event.clientX - grab.x;
    if (!grab.moved && Math.abs(by) < 5) return;
    grab.moved = true;
    list.classList.add('is-held');
    grab.speed = grab.speed * 0.6 + (event.clientX - grab.at) * 0.4;
    grab.at = event.clientX;
    list.scrollLeft = grab.from - by;
  });
  const drop = () => {
    if (!grab) return;
    const { moved, speed } = grab;
    grab = null;
    if (!moved) return;
    let [glide, then] = [speed, performance.now()];
    const coast = now => {
      const k = Math.min(6, Math.max(0, now - then) * 0.06);
      then = now;
      list.scrollLeft -= glide * k;
      glide *= 0.94 ** k;
      if (Math.abs(glide) > 0.6 && !grab && !calm.matches) return requestAnimationFrame(coast);
      // Finish on the nearest card before snapping is switched on again.
      const wide = list.firstElementChild.offsetWidth + (parseFloat(getComputedStyle(list).columnGap) || 0);
      list.scrollTo({ left: Math.max(0, Math.round((list.scrollLeft + 26) / wide) * wide - 26), behavior: calm.matches ? 'auto' : 'smooth' });
      setTimeout(() => !grab && list.classList.remove('is-held'), 420);
    };
    requestAnimationFrame(coast);
    // Letting go over a link is not a click on it.
    const stop = event => event.preventDefault();
    list.addEventListener('click', stop, true);
    setTimeout(() => list.removeEventListener('click', stop, true), 60);
  };
  addEventListener('pointerup', drop);
  addEventListener('pointercancel', drop);
  list.addEventListener('dragstart', event => event.preventDefault());
  new ResizeObserver(edges).observe(list);
  edges();
}
},

/* Hero */
'hero': document => {
for (const root of document.querySelectorAll('.fms-hero')) {
  const slot = root.querySelector('output');
  if (!slot) continue;
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const money = value => `${english ? 'IDR' : 'Rp'}\u00a0${value.toLocaleString(english ? 'en' : 'id')}`;
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const order = new Map();
  const paper = document.createElement('div');
  paper.className = 'fms-hero-paper';
  slot.append(paper);

  /* The paper grows by one line and feeds out of the slot; past the bottom it keeps rolling. */
  const print = feed => {
    const before = paper.offsetHeight;
    const rows = [...order].map(([name, { price, count }]) => {
      const row = document.createElement('div');
      row.append(Object.assign(document.createElement('span'), { textContent: `${count} ${name}` }), money(price * count));
      return row;
    });
    const total = document.createElement('div');
    total.append(Object.assign(document.createElement('b'), { textContent: 'Total' }), money([...order.values()].reduce((sum, { price, count }) => sum + price * count, 0)));
    paper.replaceChildren(...rows, total);
    const over = Math.min(0, slot.clientHeight - paper.offsetHeight - 7);
    paper.style.translate = `0 ${over}px`;
    if (!feed || calm.matches) return;
    const style = getComputedStyle(root);
    const lively = +style.getPropertyValue('--motion') > 0;
    const grown = paper.offsetHeight - before;
    paper.animate([{ transform: `translateY(${-(grown || 6)}px)` }, { transform: 'none' }], { duration: lively ? 420 : 200, easing: lively ? 'steps(9)' : 'ease-out' });
  };
  root.addEventListener('click', event => {
    const button = event.target.closest('[data-price]');
    if (!button) return;
    const name = button.textContent.trim();
    const line = order.get(name) ?? { price: +button.dataset.price, count: 0 };
    order.set(name, { ...line, count: line.count + 1 });
    print(true);
  });
  const first = root.querySelector('[data-price]');
  if (first) order.set(first.textContent.trim(), { price: +first.dataset.price, count: 2 });
  print(false);
}
},

/* Kartu harga */
'price-cards': document => {
for (const root of document.querySelectorAll('.fms-pricing')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { free: 'Free', forever: 'No time limit', month: 'per month', year: total => `per month, ${total} billed yearly` }
    : { free: 'Gratis', forever: 'Tanpa batas waktu', month: 'per bulan', year: total => `per bulan, ditagih ${total} setahun` };
  const money = value => `${english ? 'IDR' : 'Rp'}\u00a0${value.toLocaleString(english ? 'en' : 'id')}`;
  const prices = [...root.querySelectorAll('data')];

  const paint = () => {
    const time = root.querySelector('fieldset input:checked')?.value ?? 'month';
    for (const price of prices) {
      const value = +price.dataset[time];
      const text = value ? money(value) : words.free;
      let note = price.nextElementSibling;
      if (note?.tagName !== 'SMALL') {
        note = document.createElement('small');
        price.after(note);
      }
      note.textContent = !value ? words.forever : time === 'year' ? words.year(money(value * 12)) : words.month;
      price.value = value;
      price.setAttribute('aria-label', text);
      price.setAttribute('role', 'text');

      // Counted from the right, so the ones stay the ones when a number gets shorter.
      const cells = [...text].map((sign, i) => ({ sign, at: text.length - i, digit: value && /\d/.test(sign) }));
      const old = new Map([...price.children].map(cell => [cell.dataset.at, cell]));
      price.replaceChildren(
        ...cells.map(({ sign, at, digit }) => {
          const key = `${digit ? 'n' : sign}${at}`;
          if (old.has(key)) return old.get(key);
          const cell = document.createElement('span');
          cell.dataset.at = key;
          cell.setAttribute('aria-hidden', true);
          if (digit) cell.innerHTML = `<i style="--n: 0; --at: ${at}">${[...'901234567890'].map(n => `<b>${n}</b>`).join('')}</i>`;
          else cell.textContent = sign;
          return cell;
        }),
      );
      void price.offsetHeight; // new reels start at zero
      cells.forEach(({ sign, digit }, i) => digit && price.children[i].firstElementChild.style.setProperty('--n', sign));
    }
    root.dispatchEvent(new CustomEvent('fms:period', { bubbles: true, detail: time }));
  };
  root.addEventListener('change', paint);
  paint();
}
},

/* Bingkai perangkat */
'device-frame': document => {
for (const root of document.querySelectorAll('.fms-devices')) {
  const devices = [...root.querySelectorAll('.fms-device')].slice(0, 2);
  if (devices.length < 2) continue;
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const buttons = devices.map(device => {
    const button = Object.assign(document.createElement('button'), { type: 'button' });
    button.setAttribute('aria-label', `${english ? 'Bring to front' : 'Bawa ke depan'}: ${device.getAttribute('aria-label') ?? device.dataset.url ?? ''}`);
    return button;
  });

  /* The one behind is covered by a button; the one in front can be used. */
  const set = (front, moved) => {
    devices.forEach((device, i) => {
      const behind = i !== front;
      device.classList.toggle('is-front', !behind);
      device.classList.toggle('is-behind', behind);
      device.firstElementChild.inert = behind;
      if (behind) device.append(buttons[i]);
      else buttons[i].remove();
      if (!moved) return;
      device.style.setProperty('--away', i ? 1 : -1);
      device.classList.remove('is-swapping');
      void device.offsetWidth;
      device.classList.add('is-swapping');
    });
  };
  buttons.forEach((button, i) =>
    button.addEventListener('click', () => {
      set(i, true);
      buttons[1 - i].focus({ preventScroll: true });
    }),
  );
  set(1);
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
