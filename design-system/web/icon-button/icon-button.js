for (const root of document.querySelectorAll('.fms-icons'))
  root.addEventListener('click', event => {
    const button = event.target.closest('[aria-pressed]');
    if (!button) return;
    const on = button.getAttribute('aria-pressed') !== 'true';
    button.setAttribute('aria-pressed', on);
    button.dispatchEvent(new CustomEvent('fms:toggle', { bubbles: true, detail: on }));
  });
