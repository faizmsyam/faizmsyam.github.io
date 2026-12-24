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
