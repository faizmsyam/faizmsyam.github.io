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
