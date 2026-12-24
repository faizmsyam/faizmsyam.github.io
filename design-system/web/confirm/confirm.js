for (const root of document.querySelectorAll('.fms-confirm')) {
  const button = root.querySelector('button, input[type="submit"]');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = { ask: root.dataset.ask || (english ? 'Are you sure?' : 'Yakin?'), yes: root.dataset.yes || (english ? 'Yes' : 'Ya'), no: root.dataset.no || (english ? 'Cancel' : 'Batal') };
  let bubble = null;
  let agreed = false;
  button.setAttribute('aria-haspopup', 'dialog');
  button.setAttribute('aria-expanded', false);

  const place = () => {
    const at = button.getBoundingClientRect();
    const middle = at.left + at.width / 2;
    const below = at.top < bubble.offsetHeight + 18;
    const left = Math.min(Math.max(10, middle - bubble.offsetWidth / 2), innerWidth - bubble.offsetWidth - 10);
    bubble.classList.toggle('is-below', below);
    bubble.style.left = `${left}px`;
    bubble.style.top = `${below ? at.bottom + 9 : at.top - bubble.offsetHeight - 9}px`;
    bubble.style.setProperty('--tip', `${Math.min(Math.max(16, middle - left), bubble.offsetWidth - 16)}px`);
  };
  const close = focus => {
    bubble?.remove();
    bubble = null;
    button.setAttribute('aria-expanded', false);
    if (focus) button.focus();
  };
  const ask = () => {
    bubble = Object.assign(document.createElement('div'), { className: 'fms-confirm-ask', role: 'alertdialog', innerHTML: '<span></span><button type="button"></button><button type="button" data-yes></button>' });
    const [text, no, yes] = bubble.children;
    text.textContent = words.ask;
    no.textContent = words.no;
    yes.textContent = words.yes;
    bubble.setAttribute('aria-label', words.ask);
    if ('popover' in bubble) bubble.popover = 'manual';
    root.append(bubble);
    bubble.showPopover?.();
    button.setAttribute('aria-expanded', true);
    place();
    no.focus();
    no.addEventListener('click', () => close(true));
    yes.addEventListener('click', () => {
      close(true);
      // The first click was held back; this one goes through, so forms and other handlers just work.
      agreed = true;
      button.click();
      agreed = false;
      root.dispatchEvent(new CustomEvent('fms:confirm', { bubbles: true }));
    });
  };

  button.addEventListener(
    'click',
    event => {
      if (agreed) return;
      event.preventDefault();
      event.stopImmediatePropagation();
      if (bubble) close();
      else ask();
    },
    true
  );
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !bubble) return;
    event.stopPropagation();
    close(true);
  });
  addEventListener('pointerdown', event => bubble && !event.composedPath().includes(root) && close());
  addEventListener('scroll', () => bubble && place(), { capture: true, passive: true });
  addEventListener('resize', () => bubble && place());
}

/* Sample: the row folds away once deleting is confirmed. */
for (const list of document.querySelectorAll('.fms-confirm-list')) {
  list.addEventListener('fms:confirm', event => {
    const row = event.target.closest('li');
    row.style.height = `${row.offsetHeight}px`;
    requestAnimationFrame(() => row.classList.add('is-gone'));
    row.style.height = '';
    setTimeout(() => row.remove(), 300);
  });
}
