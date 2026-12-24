for (const area of document.querySelectorAll('.fms-area')) {
  const text = area.querySelector('textarea');
  const left = area.querySelector('.fms-area-count span');

  const update = () => {
    const used = text.value.length / text.maxLength;
    left.textContent = text.maxLength - text.value.length;
    area.style.setProperty('--p', used);
    area.style.setProperty('--on', used ? 1 : 0);
    area.classList.toggle('is-near', used >= 0.8 && used < 1);
    area.classList.toggle('is-full', used >= 1);
    const before = text.offsetHeight;
    text.style.height = 'auto';
    const after = text.scrollHeight;
    text.style.height = `${before}px`;
    void text.offsetHeight; // lets the height animate from its old value
    text.style.height = `${after}px`;
  };
  text.addEventListener('input', update);
}
