for (const stack of document.querySelectorAll('.fms-toasts')) {
  const order = () => [...stack.children].reverse().forEach((toast, n) => toast.style.setProperty('--n', n));
  const close = (toast, x = 0) => {
    if (toast.classList.contains('is-leaving')) return;
    toast.classList.add('is-leaving');
    toast.style.setProperty('--x', `${x}px`);
    setTimeout(() => {
      toast.remove();
      order();
    }, 250);
  };

  // stack.push({ text: 'Tersimpan', tone: 'success', action: 'Urungkan', onAction: () => {} })
  stack.push = ({ text, tone = 'success', action, onAction, life = 5000 }) => {
    const toast = Object.assign(document.createElement('div'), { className: 'fms-toast' });
    toast.style.setProperty('--c', tone === 'danger' ? 'var(--bad)' : 'var(--ok)');
    toast.style.setProperty('--life', `${life}ms`);
    toast.append(document.createElement('i'), Object.assign(document.createElement('span'), { textContent: text }));
    if (action) {
      const button = Object.assign(document.createElement('button'), { type: 'button', textContent: action });
      button.addEventListener('click', () => {
        onAction?.();
        close(toast);
      });
      toast.append(button);
    }
    // The shrinking line is the timer, so hovering pauses both.
    toast.addEventListener('animationend', event => event.animationName === 'fms-toast-time' && close(toast));

    let from = null;
    toast.addEventListener('pointerdown', event => {
      if (event.target.closest('button')) return;
      from = event.clientX;
      toast.setPointerCapture(event.pointerId);
      toast.classList.add('is-dragging');
    });
    toast.addEventListener('pointermove', event => from !== null && toast.style.setProperty('--x', `${event.clientX - from}px`));
    for (const type of ['pointerup', 'pointercancel']) toast.addEventListener(type, event => {
      if (from === null) return;
      const moved = event.clientX - from;
      from = null;
      toast.classList.remove('is-dragging');
      if (Math.abs(moved) > 80) close(toast, Math.sign(moved) * 420);
      else toast.style.setProperty('--x', '0px');
    });
    stack.append(toast);
    order();
    return toast;
  };

  for (const button of document.querySelectorAll('.fms-toast-demo button')) {
    button.addEventListener('click', () => stack.push({ ...button.dataset }));
  }
}
