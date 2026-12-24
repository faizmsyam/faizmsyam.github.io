for (const root of document.querySelectorAll('.fms-pagehead')) {
  const bar = root.querySelector(':scope > div');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');

  /* Actions that do not fit move into a menu, last one first. */
  const actions = [...(bar?.querySelectorAll('button:not([data-main])') ?? [])];
  const main = bar?.querySelector('[data-main]');
  const more = Object.assign(document.createElement('button'), {
    type: 'button',
    innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="5.5" cy="12" r="2.1"/><circle cx="12" cy="12" r="2.1"/><circle cx="18.5" cy="12" r="2.1"/></svg>',
  });
  more.dataset.more = '';
  more.setAttribute('aria-label', english ? 'More actions' : 'Aksi lainnya');
  more.setAttribute('aria-expanded', false);
  const menu = document.createElement('div');
  menu.setAttribute('popover', 'manual');

  const toggle = open => {
    if (open === (more.getAttribute('aria-expanded') === 'true')) return;
    more.setAttribute('aria-expanded', open);
    if (!open) return menu.hidePopover?.();
    menu.showPopover?.();
    const at = more.getBoundingClientRect();
    menu.style.left = `${Math.max(8, Math.min(at.right, innerWidth - 8) - menu.offsetWidth)}px`;
    menu.style.top = `${at.bottom + 6 + menu.offsetHeight > innerHeight ? Math.max(8, at.top - 6 - menu.offsetHeight) : at.bottom + 6}px`;
    menu.querySelector('button').focus();
  };
  const fit = () => {
    root.classList.toggle('is-wide', root.clientWidth >= 560);
    if (!bar || !actions.length) return;
    const focused = menu.contains(root.getRootNode().activeElement);
    toggle(false);
    more.remove();
    for (const action of actions) main ? main.before(action) : bar.append(action);
    const gap = parseFloat(getComputedStyle(bar).columnGap) || 0;
    const need = list => list.reduce((sum, item) => sum + item.offsetWidth + gap, -gap);
    let wide = 0;
    if (main) {
      main.style.flex = 'none'; // it may stretch, so measure what its text needs
      wide = main.offsetWidth + gap;
      main.style.flex = '';
    }
    const shown = [...actions];
    if (need(shown) + wide > bar.clientWidth) {
      const room = bar.clientWidth - wide - gap - actions[0].offsetHeight; // the menu button is square
      while (shown.length && need(shown) > room) shown.pop();
      shown.length ? shown.at(-1).after(more) : bar.prepend(more);
      menu.replaceChildren(...actions.slice(shown.length));
      if (focused) more.focus();
    }
  };
  if (bar) {
    bar.append(menu);
    more.addEventListener('click', () => toggle(more.getAttribute('aria-expanded') !== 'true'));
    menu.addEventListener('click', () => toggle(false));
    addEventListener('pointerdown', event => !event.composedPath().includes(more) && !event.composedPath().includes(menu) && toggle(false));
    addEventListener('scroll', () => toggle(false), { capture: true, passive: true });
    root.addEventListener('keydown', event => {
      const items = [...menu.querySelectorAll('button')];
      const at = items.indexOf(event.target);
      if (event.key === 'Escape' && more.getAttribute('aria-expanded') === 'true') {
        event.stopPropagation();
        toggle(false);
        more.focus();
      } else if (at >= 0 && (event.key === 'ArrowDown' || event.key === 'ArrowUp')) {
        event.preventDefault();
        items[(at + (event.key === 'ArrowDown' ? 1 : -1) + items.length) % items.length].focus();
      }
    });
  }
  fit();
  root.ownerDocument.fonts?.ready.then(fit); // letters change width when the font arrives
  let width = root.clientWidth;
  new ResizeObserver(() => {
    if (root.clientWidth === width) return;
    width = root.clientWidth;
    requestAnimationFrame(fit);
  }).observe(root);

  /* Stuck to the top: smaller, while the space it gave up stays reserved below. */
  if ('sticky' in root.dataset) {
    const above = root.parentElement ?? root.getRootNode().host;
    let offset = root.getBoundingClientRect().top - above.getBoundingClientRect().top;
    addEventListener('scroll', ({ target }) => {
      const box = target.nodeType === 1 ? target : null; // null: the page itself scrolled
      if (box && !box.contains(root)) return;
      const edge = (box?.getBoundingClientRect().top ?? 0) + (parseFloat(getComputedStyle(root).top) || 0);
      const [top, start] = [root.getBoundingClientRect().top, above.getBoundingClientRect().top];
      if (top > edge + 1) offset = top - start;
      const stuck = start + offset < edge - 1;
      if (stuck === root.classList.contains('is-stuck')) return;
      const tall = root.offsetHeight;
      root.classList.toggle('is-stuck', stuck);
      root.style.marginBottom = stuck ? `${tall - root.offsetHeight}px` : '';
    }, { capture: true, passive: true });
  }
}
