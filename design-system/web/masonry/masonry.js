for (const root of document.querySelectorAll('.fms-masonry')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? ['Read all', 'Show less'] : ['Baca semua', 'Ringkas'];
  let [columns, wait] = [0, 0];

  const lay = glide => {
    const style = getComputedStyle(root);
    const gap = parseFloat(style.columnGap) || 0;
    const min = parseFloat(style.getPropertyValue('--min')) || 210;
    const count = Math.max(1, Math.floor((root.clientWidth + gap) / (min + gap)));
    const wide = (root.clientWidth - gap * (count - 1)) / count;
    const cards = [...root.children];
    if (glide || (columns > 0 && columns !== count)) {
      root.classList.add('is-gliding');
      clearTimeout(wait);
      wait = setTimeout(() => root.classList.remove('is-gliding'), 900);
    }
    columns = count;
    for (const card of cards) card.style.width = `${wide}px`;
    const tall = cards.map(card => card.offsetHeight);
    const ends = Array(count).fill(0);
    cards.forEach((card, i) => {
      // Near equal columns count as equal, so the next card goes left first.
      const at = ends.findIndex(end => end <= Math.min(...ends) + 12);
      card.style.transform = `translate(${at * (wide + gap)}px, ${ends[at]}px)`;
      ends[at] += tall[i] + gap;
    });
    root.style.height = `${Math.max(0, Math.max(...ends) - gap)}px`;
  };
  root.classList.add('is-laid');

  /* Long text is cut at four lines, with a button that opens it. */
  for (const text of root.querySelectorAll('p')) {
    text.classList.add('is-cut');
    lay();
    if (text.scrollHeight <= text.clientHeight + 2) {
      text.classList.remove('is-cut');
      continue;
    }
    const button = Object.assign(document.createElement('button'), { type: 'button', textContent: words[0] });
    button.setAttribute('aria-expanded', false);
    button.addEventListener('click', () => {
      const open = !text.classList.toggle('is-cut');
      button.textContent = words[+open];
      button.setAttribute('aria-expanded', open);
      lay(true);
    });
    text.after(button);
  }
  lay();

  let width = root.clientWidth;
  new ResizeObserver(() => {
    if (root.clientWidth === width) return;
    width = root.clientWidth;
    lay();
  }).observe(root);
  new MutationObserver(() => lay(true)).observe(root, { childList: true });
  root.addEventListener('load', () => lay(true), true); // pictures arrive later than their cards
  document.fonts?.ready.then(() => lay());
}
