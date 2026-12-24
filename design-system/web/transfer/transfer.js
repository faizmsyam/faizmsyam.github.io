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
