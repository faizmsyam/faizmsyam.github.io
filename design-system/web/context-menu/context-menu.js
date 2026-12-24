for (const root of document.querySelectorAll('.fms-context')) {
  const area = root.querySelector('.fms-context-area');
  const menu = root.querySelector('menu');
  const rows = [...menu.querySelectorAll('button')];
  let target;
  let press;

  menu.setAttribute('role', 'menu');
  for (const li of menu.children) li.setAttribute('role', li.querySelector('hr') ? 'separator' : 'none');
  for (const row of rows) {
    row.setAttribute('role', 'menuitem');
    row.tabIndex = -1;
  }
  // The top layer keeps the menu above everything and free of clipping parents.
  if (menu.showPopover) menu.popover = 'manual';

  const close = focus => {
    if (!target) return;
    menu.classList.remove('is-open');
    if (menu.matches(':popover-open')) menu.hidePopover();
    target.classList.remove('is-target');
    if (focus) target.focus({ preventScroll: true });
    target = null;
  };
  const open = (item, x, y) => {
    close();
    target = item;
    item.classList.add('is-target');
    menu.classList.add('is-open');
    menu.showPopover?.();
    const { offsetWidth: w, offsetHeight: h } = menu;
    const left = x + w + 8 > innerWidth ? x - w : x;
    const top = y + h + 8 > innerHeight ? y - h : y;
    menu.style.cssText = `left: ${Math.max(8, left)}px; top: ${Math.max(8, top)}px; transform-origin: ${left < x ? '100%' : '0'} ${top < y ? '100%' : '0'}`;
    rows[0].focus({ preventScroll: true });
  };

  area.addEventListener('contextmenu', event => {
    const item = event.target.closest('li');
    if (!item) return;
    event.preventDefault();
    const box = item.getBoundingClientRect();
    // The menu key has no pointer position.
    open(item, event.clientX || box.left + box.width / 2, event.clientY || box.top + box.height / 2);
  });
  // iPhone has no contextmenu event, so a long press opens it there.
  area.addEventListener('pointerdown', event => {
    const item = event.target.closest('li');
    if (!item || event.pointerType === 'mouse') return;
    press = setTimeout(() => open(item, event.clientX, event.clientY), 480);
  });
  for (const type of ['pointerup', 'pointercancel', 'pointermove']) area.addEventListener(type, event => (type !== 'pointermove' || Math.hypot(event.movementX, event.movementY) > 6) && clearTimeout(press));

  menu.addEventListener('click', event => {
    const row = event.target.closest('button');
    if (!row) return;
    const detail = { value: row.value, target: target.dataset.value };
    close(true);
    root.dispatchEvent(new CustomEvent('fms:pick', { bubbles: true, detail }));
  });
  menu.addEventListener('keydown', event => {
    const at = rows.indexOf(event.target);
    const to = { ArrowDown: at + 1, ArrowUp: at - 1 + rows.length, Home: 0, End: rows.length - 1 }[event.key];
    if (to !== undefined) rows[to % rows.length].focus();
    else if (event.key === 'Escape' || event.key === 'Tab') close(true);
    else return;
    event.preventDefault();
    event.stopPropagation();
  });
  addEventListener('pointerdown', event => !event.composedPath().includes(menu) && close());
  addEventListener('scroll', () => close(), { passive: true, capture: true });
  addEventListener('blur', () => close());
}
