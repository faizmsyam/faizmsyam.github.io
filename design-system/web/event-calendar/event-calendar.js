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
