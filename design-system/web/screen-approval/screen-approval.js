for (const sign of document.querySelectorAll('.fms-sign')) {
  const pad = sign.querySelector('.fms-sign-pad');
  const [paper, board] = sign.querySelectorAll('canvas');
  const pen = board.getContext('2d');
  const clear = sign.querySelector('[data-clear]');
  const no = sign.querySelector('[data-no]');
  const yes = sign.querySelector('[data-yes]');
  const stamp = sign.querySelector('.fms-sign-stamp');
  const status = sign.querySelector('.fms-sign-status');
  let last = null;
  let length = 0;
  let ink = null; // box around the strokes: left, top, right, bottom

  const size = canvas => {
    const scale = devicePixelRatio || 1;
    canvas.width = canvas.clientWidth * scale;
    canvas.height = canvas.clientHeight * scale;
    canvas.getContext('2d').scale(scale, scale);
  };
  const wipe = () => {
    size(board);
    size(paper);
    length = 0;
    ink = [Infinity, Infinity, -Infinity, -Infinity];
    pad.classList.remove('has-ink');
    clear.hidden = true;
    yes.disabled = true;
  };
  const at = event => {
    const box = board.getBoundingClientRect();
    return { x: event.clientX - box.left, y: event.clientY - box.top, w: 3.4 };
  };

  board.addEventListener('pointerdown', event => {
    event.preventDefault();
    board.setPointerCapture(event.pointerId);
    last = at(event);
    pen.strokeStyle = getComputedStyle(sign).color;
    pen.lineCap = 'round';
    pad.classList.add('has-ink');
    clear.hidden = false;
  });
  board.addEventListener('pointermove', event => {
    if (!last) return;
    for (const step of event.getCoalescedEvents?.() ?? [event]) {
      const next = at(step);
      const moved = Math.hypot(next.x - last.x, next.y - last.y);
      // Fast strokes get thinner, like a real pen.
      next.w = last.w + (Math.max(1.6, 4.6 - moved * 0.22) - last.w) * 0.35;
      pen.lineWidth = next.w;
      pen.beginPath();
      pen.moveTo(last.x, last.y);
      pen.lineTo(next.x, next.y);
      pen.stroke();
      length += moved;
      ink = [Math.min(ink[0], next.x), Math.min(ink[1], next.y), Math.max(ink[2], next.x), Math.max(ink[3], next.y)];
      last = next;
    }
    yes.disabled = length < 60;
  });
  for (const type of ['pointerup', 'pointercancel']) board.addEventListener(type, () => (last = null));
  clear.addEventListener('click', wipe);

  const close = answer => {
    sign.dataset.answer = answer;
    stamp.textContent = answer === 'yes' ? 'Disetujui' : 'Ditolak';
    status.textContent = `Dokumen ${stamp.textContent.toLowerCase()}`;
    if (answer === 'yes') {
      // Cut out only the strokes and fit them on the signature line.
      const scale = board.width / board.clientWidth;
      const [x, y, w, h] = [ink[0] - 6, ink[1] - 6, ink[2] - ink[0] + 12, ink[3] - ink[1] + 12];
      const fit = Math.min(1, paper.clientWidth / w, paper.clientHeight / h);
      paper.getContext('2d').drawImage(board, x * scale, y * scale, w * scale, h * scale, 0, paper.clientHeight - h * fit, w * fit, h * fit);
    }
    sign.classList.add('is-closed');
    no.textContent = 'Ulangi';
    yes.disabled = true;
    yes.textContent = stamp.textContent;
    sign.dispatchEvent(new CustomEvent('fms:answer', { bubbles: true, detail: { approved: answer === 'yes', image: answer === 'yes' ? board.toDataURL() : null } }));
  };
  yes.addEventListener('click', () => close('yes'));
  no.addEventListener('click', () => {
    if (!sign.classList.contains('is-closed')) return close('no');
    sign.classList.remove('is-closed');
    delete sign.dataset.answer;
    no.textContent = 'Tolak';
    yes.textContent = 'Setujui';
    status.textContent = '';
  });
  // A canvas loses its drawing when resized, so start over with a clean pad.
  new ResizeObserver(() => sign.classList.contains('is-closed') || wipe()).observe(board);
}
