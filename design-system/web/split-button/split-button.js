for (const root of document.querySelectorAll('.fms-split')) {
  const main = root.querySelector('button');
  const list = root.querySelector('ul');
  const items = [...list.querySelectorAll('button')];
  const more = Object.assign(document.createElement('button'), { type: 'button', ariaLabel: list.getAttribute('aria-label'), innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>' });
  more.setAttribute('aria-haspopup', 'menu');
  more.setAttribute('aria-expanded', false);
  main.after(more);
  list.setAttribute('role', 'menu');
  for (const item of items) {
    item.setAttribute('role', 'menuitemradio');
    item.tabIndex = -1;
    item.parentElement.setAttribute('role', 'none');
  }
  const mark = () => items.forEach(item => item.setAttribute('aria-checked', item.value === main.value));

  const toggle = (open, focus = true) => {
    root.classList.toggle('is-open', open);
    more.setAttribute('aria-expanded', open);
    if (open) {
      const box = more.getBoundingClientRect();
      root.classList.toggle('is-up', innerHeight - box.bottom < list.offsetHeight + 14 && box.top > list.offsetHeight + 14);
      setTimeout(() => (items.find(item => item.value === main.value) ?? items[0]).focus({ preventScroll: true }), 30);
    } else if (focus) more.focus({ preventScroll: true });
  };
  const pick = item => {
    toggle(false, false);
    main.focus({ preventScroll: true });
    if (item.value === main.value) return;
    main.value = item.value;
    mark();
    // The new name rolls in while the button changes its width.
    const from = main.offsetWidth;
    main.textContent = item.querySelector('b').textContent;
    const to = main.offsetWidth;
    if (matchMedia('(prefers-reduced-motion: reduce)').matches || !(+getComputedStyle(root).getPropertyValue('--motion') > 0)) return;
    const word = Object.assign(document.createElement('span'), { textContent: main.textContent });
    main.replaceChildren(word);
    main.animate([{ width: `${from}px` }, { width: `${to}px` }], { duration: 320, easing: 'cubic-bezier(.3, 1.3, .4, 1)' });
    word.animate([{ transform: 'translateY(110%)' }, { transform: 'none' }], { duration: 380, easing: 'cubic-bezier(.3, 1.4, .4, 1)' });
  };

  more.addEventListener('click', () => toggle(!root.classList.contains('is-open')));
  main.addEventListener('click', () => root.dispatchEvent(new CustomEvent('fms:action', { bubbles: true, detail: main.value })));
  list.addEventListener('click', event => {
    const item = event.target.closest('button');
    if (item) pick(item);
  });
  root.addEventListener('keydown', event => {
    const open = root.classList.contains('is-open');
    if (event.key === 'Escape' && open) {
      event.stopPropagation();
      return toggle(false);
    }
    const dir = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (!dir) return;
    event.preventDefault();
    if (!open) return toggle(true);
    items[(items.indexOf(event.target) + dir + items.length) % items.length].focus();
  });
  root.addEventListener('focusout', event => root.classList.contains('is-open') && !root.contains(event.relatedTarget) && event.relatedTarget && toggle(false, false));
  addEventListener('pointerdown', event => root.classList.contains('is-open') && !event.composedPath().includes(root) && toggle(false, false));
  mark();
}
