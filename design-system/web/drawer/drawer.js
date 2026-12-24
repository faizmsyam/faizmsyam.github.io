for (const root of document.querySelectorAll('.fms-drawer')) {
  const dialog = root.querySelector('dialog');
  const form = dialog.querySelector('form');
  const out = root.dataset.side === 'left' ? -1 : 1; // the way out: right or left
  let drag = null;

  const push = (x, wide = dialog.offsetWidth) => {
    dialog.style.setProperty('--x', `${x}px`);
    dialog.style.setProperty('--shade', Math.max(0, 1 - Math.abs(x) / wide).toFixed(3));
  };
  const close = answer => {
    if (dialog.classList.contains('is-leaving')) return;
    const done = () => {
      dialog.classList.remove('is-leaving');
      dialog.close(answer);
      push(0);
    };
    dialog.classList.add('is-leaving');
    push(out * (dialog.offsetWidth + 30));
    if (getComputedStyle(dialog).transitionDuration === '0s') done();
    else setTimeout(done, 220);
  };

  root.querySelector('button').addEventListener('click', () => {
    dialog.returnValue = '';
    push(0, 1);
    dialog.showModal();
  });
  form.addEventListener('submit', event => {
    event.preventDefault();
    close(event.submitter?.value || 'ok');
  });
  for (const button of form.querySelectorAll('[data-close]')) button.addEventListener('click', () => close(''));
  dialog.addEventListener('cancel', event => {
    event.preventDefault();
    close('');
  });
  dialog.addEventListener('close', () => {
    if (!dialog.returnValue) return;
    const detail = {};
    for (const [name, value] of new FormData(form)) (detail[name] ??= []).push(value);
    root.dispatchEvent(new CustomEvent('fms:apply', { bubbles: true, detail }));
  });

  /* Drag the panel back to where it came from. It resists the other way. */
  dialog.addEventListener('pointerdown', event => {
    if (event.target === dialog && (event.offsetX < 0 || event.offsetX > dialog.offsetWidth)) return close('');
    if (event.button || event.target.closest('input, select, textarea')) return;
    drag = { id: event.pointerId, x: event.clientX, y: event.clientY, at: event.timeStamp, last: event.clientX, speed: 0, on: false };
  });
  dialog.addEventListener('pointermove', event => {
    if (event.pointerId !== drag?.id) return;
    const moved = event.clientX - drag.x;
    if (!drag.on) {
      if (Math.abs(event.clientY - drag.y) > 10) drag = null;
      if (!drag || Math.abs(moved) < 8) return;
      drag.on = true;
      dialog.setPointerCapture(event.pointerId);
      dialog.classList.add('is-dragging');
    }
    drag.speed = 0.7 * drag.speed + (0.3 * (event.clientX - drag.last)) / Math.max(1, event.timeStamp - drag.at);
    drag.last = event.clientX;
    drag.at = event.timeStamp;
    push(moved * out > 0 ? moved : moved * 0.12);
  });
  const release = event => {
    if (event.pointerId !== drag?.id) return;
    const { on, speed, x } = drag;
    drag = null;
    if (!on) return;
    dialog.classList.remove('is-dragging');
    const moved = (event.clientX - x) * out;
    if (event.type === 'pointerup' && (moved > dialog.offsetWidth * 0.4 || (speed * out > 0.5 && moved > 20))) close('');
    else push(0);
    // The drag must not also tick the checkbox it ended on.
    const swallow = click => {
      click.stopPropagation();
      click.preventDefault();
    };
    addEventListener('click', swallow, { capture: true, once: true });
    setTimeout(() => removeEventListener('click', swallow, { capture: true }), 60);
  };
  dialog.addEventListener('pointerup', release);
  dialog.addEventListener('pointercancel', release);
}
