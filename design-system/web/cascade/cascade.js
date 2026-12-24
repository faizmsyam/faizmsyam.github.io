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
