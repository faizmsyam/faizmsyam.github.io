for (const root of document.querySelectorAll('.fms-menu')) {
  const opener = root.querySelector('button');
  const main = root.querySelector('ul');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const lively = !still && +getComputedStyle(root).getPropertyValue('--motion') > 0;
  const panel = Object.assign(document.createElement('div'), { className: 'fms-menu-pop' });
  const arrow = d => `<svg class="fms-menu-in" viewBox="0 0 24 24" aria-hidden="true"><path d="${d}"/></svg>`;
  main.replaceWith(panel);
  panel.append(main);
  opener.setAttribute('aria-haspopup', 'menu');
  opener.setAttribute('aria-expanded', false);

  /* A list inside a list becomes its own page of the panel. */
  for (const list of [...main.querySelectorAll('ul')]) {
    const parent = list.parentElement.querySelector('button');
    const back = Object.assign(document.createElement('li'), { innerHTML: '<button type="button" class="fms-menu-back"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m14.5 6-6 6 6 6"/></svg></button>' });
    back.firstChild.append(parent.textContent.trim());
    list.prepend(back);
    parent.insertAdjacentHTML('beforeend', arrow('m9.5 6 6 6-6 6'));
    parent.setAttribute('aria-haspopup', 'menu');
    parent.page = list;
    back.firstChild.page = list.parentElement.closest('ul');
    list.hidden = true;
    panel.append(list);
  }
  const glow = new Map();
  for (const list of panel.children) {
    list.setAttribute('role', 'menu');
    list.setAttribute('aria-label', opener.textContent.trim());
    for (const li of list.children) li.setAttribute('role', li.querySelector('hr') ? 'separator' : 'none');
    for (const button of list.querySelectorAll('button')) {
      button.setAttribute('role', 'menuitem');
      button.tabIndex = -1;
    }
    const light = Object.assign(document.createElement('li'), { className: 'fms-menu-glow', role: 'none' });
    list.prepend(light);
    glow.set(list, light);
  }
  const page = () => [...panel.children].find(list => !list.hidden);
  const rows = () => [...page().querySelectorAll('button')];

  const light = row => {
    const mark = glow.get(page());
    mark.classList.toggle('is-on', !!row);
    if (!row) return;
    mark.classList.toggle('is-danger', 'danger' in row.dataset);
    mark.style.height = `${row.offsetHeight}px`;
    mark.style.transform = `translateY(${row.offsetTop - glow.get(page()).offsetTop}px)`;
  };
  const turn = (list, focus) => {
    const from = page();
    if (list === from) return;
    const dir = list === main ? -1 : 1;
    const high = panel.offsetHeight;
    from.hidden = true;
    list.hidden = false;
    if (!still) {
      panel.style.height = `${high}px`;
      void panel.offsetHeight;
      root.classList.add('is-moving');
      panel.style.height = `${list.offsetHeight}px`;
      list.animate([{ transform: `translateX(${dir * (lively ? 60 : 14)}px)`, opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 240, easing: 'cubic-bezier(.2, .8, .3, 1)' }).finished.then(() => {
        root.classList.remove('is-moving');
        panel.style.height = '';
      }, () => {});
    }
    (focus ?? rows()[list === main ? 0 : 1]).focus({ preventScroll: true });
  };
  const toggle = (open, focus = true) => {
    if (open === root.classList.contains('is-open')) return;
    if (open) {
      for (const list of panel.children) list.hidden = list !== main;
      const box = root.getBoundingClientRect();
      root.classList.toggle('is-up', innerHeight - box.bottom < panel.offsetHeight + 14 && box.top > panel.offsetHeight + 14);
      setTimeout(() => rows()[0].focus({ preventScroll: true }), 30);
    }
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    if (!open && focus) opener.focus({ preventScroll: true });
  };
  const pick = row => {
    if (row.page) return turn(row.page, row.classList.contains('fms-menu-back') ? rowOf(row.page, page()) : null);
    toggle(false);
    root.dispatchEvent(new CustomEvent('fms:pick', { bubbles: true, detail: row.value }));
  };
  const rowOf = (list, child) => [...list.querySelectorAll('button')].find(button => button.page === child);

  opener.addEventListener('click', () => toggle(!root.classList.contains('is-open')));
  panel.addEventListener('click', event => {
    const row = event.target.closest('button');
    if (row) pick(row);
  });
  panel.addEventListener('pointermove', event => event.pointerType === 'mouse' && event.target.closest('button')?.focus({ preventScroll: true }));
  panel.addEventListener('focusin', event => light(event.target.closest('button')));
  let typed = '';
  let pause;
  root.addEventListener('keydown', event => {
    if (!root.classList.contains('is-open')) {
      if (event.key === 'ArrowDown') {
        event.preventDefault();
        toggle(true);
      }
      return;
    }
    const all = rows();
    const at = all.indexOf(root.getRootNode().activeElement);
    const row = all[at];
    const to = { ArrowDown: at + 1, ArrowUp: at - 1 + all.length, Home: 0, End: all.length - 1 }[event.key];
    if (to !== undefined) {
      event.preventDefault();
      return all[to % all.length].focus();
    }
    if (event.key === 'ArrowRight' && row?.page && !row.classList.contains('fms-menu-back')) return pick(row);
    if ((event.key === 'ArrowLeft' || event.key === 'Escape') && page() !== main) {
      event.stopPropagation();
      return pick(all[0]);
    }
    if (event.key === 'Escape') {
      event.stopPropagation();
      return toggle(false);
    }
    if (event.key.length !== 1 || event.ctrlKey || event.metaKey || event.key === ' ') return;
    // Typing a letter jumps to the next row that starts with it.
    typed += event.key.toLowerCase();
    clearTimeout(pause);
    pause = setTimeout(() => (typed = ''), 600);
    [...all.slice(at + 1), ...all.slice(0, at + 1)].find(button => button.textContent.trim().toLowerCase().startsWith(typed))?.focus();
  });
  root.addEventListener('focusout', event => event.relatedTarget && !root.contains(event.relatedTarget) && toggle(false, false));
  addEventListener('pointerdown', event => !event.composedPath().includes(root) && toggle(false, false));
}
