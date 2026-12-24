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
