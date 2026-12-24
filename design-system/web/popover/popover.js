for (const root of document.querySelectorAll('.fms-popover')) {
  const [button, panel] = root.children;
  const hover = root.dataset.on === 'hover';
  let wait;
  panel.setAttribute('role', 'dialog');
  button.setAttribute('aria-haspopup', 'dialog');
  button.setAttribute('aria-expanded', false);
  if ('popover' in panel) panel.popover = 'manual';

  /* Above the button when it fits, otherwise below. Slides sideways to stay on screen. */
  const place = () => {
    const at = button.getBoundingClientRect();
    const [wide, tall] = [panel.offsetWidth, panel.offsetHeight];
    const below = root.dataset.side === 'below' ? innerHeight - at.bottom > tall + 20 || at.top < tall + 20 : at.top < tall + 20;
    const middle = at.left + at.width / 2;
    const left = Math.min(Math.max(10, middle - wide / 2), innerWidth - wide - 10);
    panel.classList.toggle('is-below', below);
    panel.style.left = `${left}px`;
    panel.style.top = `${below ? at.bottom + 12 : at.top - tall - 12}px`;
    panel.style.setProperty('--tip', `${Math.min(Math.max(20, middle - left), wide - 20)}px`);
    if (at.bottom < 0 || at.top > innerHeight) set(false);
  };
  const isOpen = () => panel.classList.contains('is-open');
  const set = open => {
    clearTimeout(wait);
    if (open === isOpen()) return;
    panel.classList.toggle('is-open', open);
    button.setAttribute('aria-expanded', open);
    if (open) panel.showPopover?.();
    else panel.hidePopover?.();
    if (open) place();
    root.dispatchEvent(new CustomEvent('fms:toggle', { bubbles: true, detail: open }));
  };

  button.addEventListener('click', () => set(hover || !isOpen()));
  addEventListener('scroll', () => isOpen() && place(), { capture: true, passive: true });
  addEventListener('resize', () => isOpen() && place());
  addEventListener('pointerdown', event => !event.composedPath().includes(root) && set(false));
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !isOpen()) return;
    event.stopPropagation();
    set(false);
    button.focus();
  });
  root.addEventListener('focusout', event => event.relatedTarget && !root.contains(event.relatedTarget) && set(false));
  if (hover) {
    const later = (open, ms) => {
      clearTimeout(wait);
      wait = setTimeout(() => set(open), ms);
    };
    root.addEventListener('pointerenter', event => event.pointerType === 'mouse' && later(true, 220));
    root.addEventListener('pointerleave', event => event.pointerType === 'mouse' && later(false, 180));
  }
}
