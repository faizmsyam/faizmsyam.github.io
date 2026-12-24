for (const opener of document.querySelectorAll('.fms-sheet-open')) {
  const sheet = opener.nextElementSibling;
  const grip = sheet.querySelector('.fms-sheet-grip');
  let from = null;
  let last = { y: 0, t: 0 };
  let speed = 0;

  opener.addEventListener('click', () => {
    sheet.style.setProperty('--drag', '0px');
    sheet.showModal();
  });
  sheet.addEventListener('click', event => {
    if (event.target === sheet && event.clientY < sheet.getBoundingClientRect().top) sheet.close();
    const item = event.target.closest('li button');
    if (!item) return;
    sheet.close();
    sheet.dispatchEvent(new CustomEvent('fms:pick', { bubbles: true, detail: item.textContent.trim() }));
  });

  grip.addEventListener('pointerdown', event => {
    from = event.clientY;
    last = { y: event.clientY, t: event.timeStamp };
    grip.setPointerCapture(event.pointerId);
    sheet.classList.add('is-dragging');
  });
  grip.addEventListener('pointermove', event => {
    if (from === null) return;
    const dy = event.clientY - from;
    speed = (event.clientY - last.y) / Math.max(1, event.timeStamp - last.t);
    last = { y: event.clientY, t: event.timeStamp };
    // Pulling up meets resistance, pulling down follows the finger.
    sheet.style.setProperty('--drag', `${dy < 0 ? -Math.sqrt(-dy) * 2 : dy}px`);
  });
  for (const type of ['pointerup', 'pointercancel']) grip.addEventListener(type, event => {
    if (from === null) return;
    const dy = event.clientY - from;
    from = null;
    sheet.classList.remove('is-dragging');
    if (dy > sheet.offsetHeight * 0.35 || (dy > 20 && speed > 0.6)) sheet.close();
    else sheet.style.setProperty('--drag', '0px');
  });
}
