for (const bar of document.querySelectorAll('.fms-tips')) {
  const tip = Object.assign(document.createElement('div'), { className: 'fms-tip', innerHTML: '<span></span>' });
  tip.setAttribute('aria-hidden', 'true'); // the buttons already carry the same label
  bar.append(tip);
  const text = tip.firstElementChild;
  let timer;

  const show = button => {
    clearTimeout(timer);
    text.textContent = button.dataset.tip;
    tip.style.setProperty('--w', `${text.offsetWidth + 28}px`);
    tip.style.setProperty('--x', `${button.offsetLeft + button.offsetWidth / 2}px`);
    void tip.offsetWidth; // appear in place, slide only when already open
    tip.classList.add('is-on');
  };
  const hide = () => (timer = setTimeout(() => tip.classList.remove('is-on'), 90));

  for (const button of bar.querySelectorAll('button')) {
    button.addEventListener('pointerenter', () => show(button));
    button.addEventListener('focus', () => show(button));
    button.addEventListener('pointerleave', hide);
    button.addEventListener('blur', hide);
  }
  bar.addEventListener('keydown', event => event.key === 'Escape' && hide());
}
