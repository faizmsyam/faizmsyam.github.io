for (const stack of document.querySelectorAll('.fms-stack')) {
  const pile = stack.querySelector('.fms-stack-cards');
  const order = () => [...pile.children].forEach((card, n) => card.style.setProperty('--n', Math.min(n, 3)));

  const lean = (card, x) => {
    const yes = x > 0;
    card.dataset.word = yes ? 'Setuju' : 'Tolak';
    for (const [name, value] of [['--x', `${x}px`], ['--turn', `${x / 16}deg`], ['--o', Math.min(1, Math.abs(x) / 70)], ['--c', yes ? 'var(--ok)' : 'var(--bad)']]) card.style.setProperty(name, value);
  };
  const answer = (card, dir) => {
    card.classList.add('is-thrown');
    lean(card, dir * 420);
    stack.dispatchEvent(new CustomEvent('fms:answer', { bubbles: true, detail: { approved: dir > 0, title: card.querySelector('h3').textContent } }));
    setTimeout(() => {
      // Demo: the card returns to the bottom. Real one: card.remove().
      card.classList.remove('is-thrown');
      card.classList.add('is-dragging');
      lean(card, 0);
      pile.append(card);
      order();
      void card.offsetWidth;
      card.classList.remove('is-dragging');
    }, 300);
    [...pile.children].slice(1).forEach((other, n) => other.style.setProperty('--n', Math.min(n, 3)));
  };

  for (const card of pile.children) {
    let from = null;
    let x = 0;
    card.addEventListener('pointerdown', event => {
      if (card !== pile.firstElementChild || card.classList.contains('is-thrown')) return;
      from = event.clientX;
      card.setPointerCapture(event.pointerId);
      card.classList.add('is-dragging');
    });
    card.addEventListener('pointermove', event => {
      if (from === null) return;
      x = event.clientX - from;
      lean(card, x);
    });
    for (const type of ['pointerup', 'pointercancel']) card.addEventListener(type, () => {
      if (from === null) return;
      from = null;
      card.classList.remove('is-dragging');
      if (Math.abs(x) > 90) answer(card, Math.sign(x));
      else lean(card, 0);
      x = 0;
    });
  }
  stack.addEventListener('click', event => {
    const dir = +event.target.closest('[data-go]')?.dataset.go;
    const card = pile.firstElementChild;
    if (dir && !card.classList.contains('is-thrown')) answer(card, dir);
  });
  order();
}
