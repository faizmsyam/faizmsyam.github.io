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
