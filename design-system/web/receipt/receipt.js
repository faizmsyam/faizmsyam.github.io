for (const receipt of document.querySelectorAll('.fms-receipt')) {
  const button = receipt.querySelector('button');
  const slot = receipt.querySelector('.fms-paper-slot');
  const paper = receipt.querySelector('.fms-paper');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(receipt).getPropertyValue('--motion') > 0;

  const print = async () => {
    button.disabled = true;
    receipt.dispatchEvent(new CustomEvent('fms:print', { bubbles: true }));
    if (!still) {
      const lines = 13;
      const pace = lively() ? 1 : 0.45;
      // Tear the old one off first.
      slot.classList.add('is-free');
      await paper.animate([{ transform: 'none' }, { transform: `translateY(16px) rotate(${pace === 1 ? 3 : 0}deg)`, offset: 0.25 }, { transform: `translateY(260px) rotate(${pace === 1 ? 13 : 0}deg)`, opacity: 0 }], { duration: 620 * pace, easing: 'cubic-bezier(.5, 0, .9, .5)' }).finished;
      slot.classList.remove('is-free');
      receipt.classList.add('is-printing');
      // Line by line, the way thermal printers feed paper.
      const frames = Array.from({ length: lines + 1 }, (_, i) => ({ transform: `translateY(${-100 + (i / lines) * 100}%)`, easing: 'cubic-bezier(.2, 0, 0, 1)' }));
      await paper.animate(frames, { duration: 1900 * pace }).finished;
      receipt.classList.remove('is-printing');
    }
    button.disabled = false;
  };
  button.addEventListener('click', print);
}
