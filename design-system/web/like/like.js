const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const button of document.querySelectorAll('.fms-like')) {
  const heart = button.querySelector('.fms-like-heart');
  const count = button.querySelector('.fms-like-count');
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(button).getPropertyValue('--motion') > 0;

  const burst = () => {
    const colors = ['var(--bad)', 'var(--tone)', 'var(--ink)'];
    for (let i = 0; i < 12; i++) {
      const bit = document.createElement('i');
      const angle = (i / 12) * Math.PI * 2;
      const reach = i % 2 ? 46 : 32;
      bit.style.setProperty('--c', colors[i % 3]);
      heart.append(bit);
      const end = `translate(${Math.cos(angle) * reach}px, ${Math.sin(angle) * reach}px)`;
      bit.animate([{ transform: 'none' }, { transform: `${end} scale(1)`, offset: 0.6 }, { transform: `${end} scale(0)` }], { duration: 620, easing: 'cubic-bezier(.2, .8, .3, 1)' }).onfinish = () => bit.remove();
    }
  };

  const roll = (value, dir) => {
    const old = count.lastElementChild;
    const next = document.createElement('b');
    next.textContent = value;
    button.setAttribute('aria-label', `Suka, ${value}`);
    count.append(next);
    if (calm) return old.remove();
    const timing = { duration: lively() ? 320 : 150, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    next.animate([{ transform: `translateY(${dir * 100}%)` }, { transform: 'none' }], timing);
    old.animate([{ transform: 'none' }, { transform: `translateY(${dir * -100}%)` }], timing).onfinish = () => old.remove();
  };

  button.addEventListener('click', () => {
    const on = button.getAttribute('aria-pressed') !== 'true';
    button.setAttribute('aria-pressed', on);
    roll(+count.lastElementChild.textContent + (on ? 1 : -1), on ? 1 : -1);
    if (on && !calm && lively()) burst();
    button.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: on }));
  });
}
