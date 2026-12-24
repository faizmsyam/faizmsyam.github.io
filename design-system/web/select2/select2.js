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
