const NEXT = [['Pisang goreng keju', 'Meja 7'], ['Kopi susu gula aren', 'Bawa pulang'], ['Teh melati', 'Meja 1']];

for (const box of document.querySelectorAll('.fms-pull')) {
  const grip = box.querySelector('header');
  const list = box.querySelector('ul');
  const TRIGGER = 74;
  let from = null;
  let y = 0;
  let turn = 0;
  const move = value => {
    y = value;
    box.classList.toggle('is-open', y > 0);
    box.style.setProperty('--y', `${y}px`);
    box.style.setProperty('--pull', y / TRIGGER);
  };

  const refresh = async () => {
    if (box.classList.contains('is-loading')) return;
    box.classList.add('is-loading');
    move(TRIGGER);
    // Demo data. Real one: listen to fms:refresh and call event.detail.until(promise).
    let job = new Promise(done => setTimeout(done, 1300)).then(() => {
      const [name, place] = NEXT[turn++ % NEXT.length];
      const row = Object.assign(document.createElement('li'), { className: 'is-new' });
      row.append(Object.assign(document.createElement('b'), { textContent: name }), Object.assign(document.createElement('span'), { textContent: place }));
      list.prepend(row);
      while (list.children.length > 4) list.lastElementChild.remove();
    });
    box.dispatchEvent(new CustomEvent('fms:refresh', { bubbles: true, detail: { until: promise => (job = promise) } }));
    await Promise.resolve(job).catch(() => {});
    box.classList.remove('is-loading');
    move(0);
  };

  grip.addEventListener('pointerdown', event => {
    if (event.target.closest('button') || box.classList.contains('is-loading')) return;
    from = event.clientY;
    grip.setPointerCapture(event.pointerId);
    box.classList.add('is-dragging');
  });
  grip.addEventListener('pointermove', event => {
    if (from !== null) move(130 * (1 - Math.exp(-Math.max(0, event.clientY - from) / 130)));
  });
  for (const type of ['pointerup', 'pointercancel']) grip.addEventListener(type, () => {
    if (from === null) return;
    from = null;
    box.classList.remove('is-dragging');
    if (y >= TRIGGER) refresh();
    else move(0);
  });
  grip.querySelector('button').addEventListener('click', refresh);
}
