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
