for (const root of document.querySelectorAll('.fms-navbar')) {
  const nav = root.querySelector('nav');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const burger = Object.assign(document.createElement('button'), { type: 'button', className: 'fms-navbar-burger', ariaLabel: english ? 'Menu' : 'Menu', innerHTML: '<i></i><i></i>' });
  const panel = Object.assign(document.createElement('div'), { className: 'fms-navbar-panel' });
  const menus = [...nav.querySelectorAll('button')].map((button, i) => {
    const list = button.parentElement.querySelector('ul');
    list.id ||= `fms-navbar-${i}`;
    list.toggleAttribute('data-wide', list.children.length > 3);
    list.hidden = true;
    button.setAttribute('aria-expanded', false);
    button.setAttribute('aria-controls', list.id);
    return { button, list };
  });
  burger.setAttribute('aria-expanded', false);
  root.append(burger, panel);
  let small;
  let now = null;
  let wait;

  const shown = on => {
    root.classList.toggle('is-shown', on);
    burger.setAttribute('aria-expanded', on);
  };
  const open = menu => {
    clearTimeout(wait);
    if (menu === now) return;
    const old = now;
    now = menu;
    for (const each of menus) {
      each.button.setAttribute('aria-expanded', each === menu);
      if (small || menu) each.list.hidden = each !== menu;
    }
    if (small) return;
    root.classList.toggle('is-open', !!menu);
    if (!menu) return;
    const { offsetWidth: w, offsetHeight: h } = menu.list;
    const x = menu.button.getBoundingClientRect().left - root.getBoundingClientRect().left + menu.button.offsetWidth / 2 - w / 2;
    root.classList.toggle('is-moving', !!old);
    panel.style.cssText = `width: ${w}px; height: ${h}px; --x: ${Math.max(0, Math.min(root.offsetWidth - w, x))}px`;
    if (old && !still) menu.list.animate([{ transform: `translateX(${Math.sign(menus.indexOf(menu) - menus.indexOf(old)) * 40}px)`, opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 260, easing: 'cubic-bezier(.2, .8, .3, 1)' });
  };

  /* Narrow bars fold everything into the menu button. */
  const fit = () => {
    const next = root.clientWidth < 620;
    if (next === small) return;
    open(null);
    small = next;
    root.classList.toggle('is-small', small);
    shown(false);
    for (const { button, list } of menus) {
      list.hidden = true;
      (small ? button.parentElement : panel).append(list);
    }
  };
  new ResizeObserver(fit).observe(root);
  fit();
  root.ownerDocument.fonts?.ready.then(fit); // letters change width when the font arrives

  burger.addEventListener('click', () => shown(!root.classList.contains('is-shown')));
  for (const menu of menus) {
    menu.button.addEventListener('click', () => open(menu === now ? null : menu));
    menu.button.addEventListener('pointerenter', event => event.pointerType === 'mouse' && !small && open(menu));
  }
  root.addEventListener('pointerleave', event => {
    if (event.pointerType === 'mouse' && !small) wait = setTimeout(() => open(null), 220);
  });
  panel.addEventListener('pointerenter', () => clearTimeout(wait));
  root.addEventListener('keydown', event => {
    if (event.key === 'ArrowDown' && now && event.target === now.button) {
      event.preventDefault();
      now.list.querySelector('a').focus();
    }
    if (event.key !== 'Escape') return;
    const back = now?.button ?? burger;
    if (now) open(null);
    else shown(false);
    back.focus();
  });
  root.addEventListener('focusout', event => {
    if (!event.relatedTarget || root.contains(event.relatedTarget)) return;
    open(null);
    shown(false);
  });
  addEventListener('pointerdown', event => {
    if (event.composedPath().includes(root)) return;
    open(null);
    shown(false);
  });
}
