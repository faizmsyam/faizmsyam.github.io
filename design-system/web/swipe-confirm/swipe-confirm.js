for (const track of document.querySelectorAll('.fms-swipe')) {
  const label = track.querySelector('.fms-swipe-label');
  const thumb = track.querySelector('.fms-swipe-thumb');
  const idle = label.textContent;
  const limit = () => track.clientWidth - thumb.offsetWidth - 12;
  let origin = null;
  let x = 0;

  const move = value => {
    x = Math.min(limit(), Math.max(0, value));
    track.style.setProperty('--x', `${x}px`);
    track.style.setProperty('--p', x / limit());
  };
  const finish = () => {
    track.dataset.state = 'done';
    move(limit());
    label.textContent = track.dataset.done;
    track.dispatchEvent(new CustomEvent('fms:confirm', { bubbles: true }));
    if (!track.dataset.reset) return;
    setTimeout(() => {
      delete track.dataset.state;
      label.textContent = idle;
      move(0);
    }, +track.dataset.reset);
  };
  const release = () => {
    if (origin === null) return;
    origin = null;
    track.classList.remove('is-dragging');
    if (x > limit() * 0.82) finish();
    else move(0);
  };

  thumb.addEventListener('pointerdown', event => {
    if (track.dataset.state) return;
    origin = event.clientX - x;
    thumb.setPointerCapture(event.pointerId);
    track.classList.add('is-dragging');
  });
  thumb.addEventListener('pointermove', event => origin !== null && move(event.clientX - origin));
  thumb.addEventListener('pointerup', release);
  thumb.addEventListener('pointercancel', release);
  thumb.addEventListener('keydown', event => {
    if (event.key === 'Enter' && !track.dataset.state) finish();
  });
}
