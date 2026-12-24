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
