const WORDS = ['', 'Kecewa', 'Kurang', 'Cukup', 'Puas', 'Sangat puas'];

for (const rate of document.querySelectorAll('.fms-rate')) {
  const stars = [...rate.querySelectorAll('label')];
  const word = rate.querySelector('p');
  const picked = () => +(rate.querySelector('input:checked')?.value ?? 0);
  const draw = value => {
    stars.forEach((star, i) => {
      star.style.setProperty('--i', i);
      star.classList.toggle('is-on', i < value);
    });
    word.textContent = WORDS[value] || 'Ketuk bintangnya';
  };

  stars.forEach((star, i) => star.addEventListener('pointerenter', event => {
    if (event.pointerType !== 'mouse') return;
    rate.classList.remove('is-picked');
    draw(i + 1);
  }));
  rate.addEventListener('pointerleave', () => draw(picked()));
  rate.addEventListener('change', () => {
    rate.classList.remove('is-picked');
    void rate.offsetWidth;
    rate.classList.add('is-picked');
    draw(picked());
    rate.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: picked() }));
  });
  draw(picked());
}
