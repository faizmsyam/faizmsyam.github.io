for (const list of document.querySelectorAll('.fms-swipe-list')) {
  const OPEN = -164;
  const set = (row, x) => {
    row.style.setProperty('--x', `${x}px`);
    row.classList.toggle('is-moved', x !== 0);
  };
  const remove = (row, action) => {
    set(row, -row.offsetWidth);
    setTimeout(() => row.classList.add('is-gone'), 160);
    setTimeout(() => {
      list.dispatchEvent(new CustomEvent('fms:action', { bubbles: true, detail: { action, title: row.querySelector('b').textContent } }));
      row.remove();
    }, 460);
  };

  for (const row of list.children) {
    const face = row.querySelector('.fms-swipe-row');
    let from = null;
    let start = 0;
    let x = 0;

    face.addEventListener('pointerdown', event => {
      from = event.clientX;
      start = x;
      for (const other of list.children) if (other !== row) set(other, 0);
    });
    face.addEventListener('pointermove', event => {
      if (from === null) return;
      const moved = event.clientX - from;
      if (!row.classList.contains('is-dragging')) {
        if (Math.abs(moved) < 6) return;
        face.setPointerCapture(event.pointerId);
        row.classList.add('is-dragging');
      }
      x = Math.min(0, start + moved);
      set(row, x);
    });
    for (const type of ['pointerup', 'pointercancel']) face.addEventListener(type, () => {
      if (from === null) return;
      from = null;
      row.classList.remove('is-dragging');
      // A long swipe deletes right away, a short one parks on the buttons.
      if (x < -row.offsetWidth * 0.62) return remove(row, 'delete');
      x = x < OPEN / 2 ? OPEN : 0;
      set(row, x);
    });
    row.addEventListener('click', event => {
      const action = event.target.closest('[data-do]')?.dataset.do;
      if (action) remove(row, action);
    });
  }
}
