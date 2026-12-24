for (const button of document.querySelectorAll('.fms-hold')) {
  const [label, fill] = button.children;
  const idle = label.textContent;
  const setText = text => (label.textContent = fill.textContent = text);
  const start = () => button.dataset.state !== 'done' && button.classList.add('is-holding');
  const stop = () => button.classList.remove('is-holding');

  button.addEventListener('pointerdown', start);
  for (const type of ['pointerup', 'pointerleave', 'pointercancel', 'blur', 'keyup']) button.addEventListener(type, stop);
  button.addEventListener('keydown', event => {
    if ((event.key === ' ' || event.key === 'Enter') && !event.repeat) start();
  });
  button.addEventListener('contextmenu', event => event.preventDefault());

  // The fill only finishes its transition when the press lasted long enough.
  fill.addEventListener('transitionend', () => {
    if (!button.classList.contains('is-holding')) return;
    stop();
    button.dataset.state = 'done';
    setText(button.dataset.done);
    button.dispatchEvent(new CustomEvent('fms:confirm', { bubbles: true }));
    if (!button.dataset.reset) return;
    setTimeout(() => {
      delete button.dataset.state;
      setText(idle);
    }, +button.dataset.reset);
  });
}
