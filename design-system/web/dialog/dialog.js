for (const opener of document.querySelectorAll('.fms-dialog-open')) {
  const dialog = opener.nextElementSibling;

  opener.addEventListener('click', () => {
    dialog.returnValue = '';
    dialog.showModal();
    // Read layout sizes, not the animated ones, to find where the button sits.
    const from = opener.getBoundingClientRect();
    dialog.style.setProperty('--x', `${from.left + from.width / 2 - dialog.offsetLeft}px`);
    dialog.style.setProperty('--y', `${from.top + from.height / 2 - dialog.offsetTop}px`);
  });
  dialog.addEventListener('click', event => event.target === dialog && dialog.close('cancel'));
  dialog.addEventListener('close', () => {
    dialog.dispatchEvent(new CustomEvent('fms:answer', { bubbles: true, detail: dialog.returnValue || 'cancel' }));
  });
}
