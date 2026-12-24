for (const root of document.querySelectorAll('.fms-mode')) {
  const buttons = [...root.querySelectorAll('button')];
  const page = root.getRootNode().host ?? root.ownerDocument.documentElement;
  const dark = matchMedia('(prefers-color-scheme: dark)');
  let mode = 'system';
  try {
    mode = localStorage.getItem('fms-mode') || 'system';
  } catch {
    /* storage can be blocked; the choice then lasts until the page closes */
  }

  /* fms.css reads data-theme. Put the same two lines in <head> to avoid a flash. */
  const apply = () => (page.dataset.theme = mode === 'system' ? (dark.matches ? 'dark' : 'light') : mode);
  const show = () => {
    root.style.setProperty('--at', buttons.findIndex(button => button.value === mode));
    for (const button of buttons) {
      button.setAttribute('aria-checked', button.value === mode);
      button.tabIndex = button.value === mode ? 0 : -1;
    }
  };
  const pick = value => {
    mode = value;
    try {
      localStorage.setItem('fms-mode', value);
    } catch {
      /* see above */
    }
    show();
    apply();
    root.dispatchEvent(new CustomEvent('fms:mode', { bubbles: true, detail: value }));
  };

  root.addEventListener('click', event => {
    const button = event.target.closest('button');
    if (button) pick(button.value);
  });
  root.addEventListener('keydown', event => {
    const dir = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[event.key];
    if (!dir) return;
    event.preventDefault();
    const next = buttons[(buttons.indexOf(event.target) + dir + buttons.length) % buttons.length];
    next.focus();
    pick(next.value);
  });
  dark.addEventListener('change', () => mode === 'system' && apply());
  show();
  if (mode !== 'system') apply();
}
