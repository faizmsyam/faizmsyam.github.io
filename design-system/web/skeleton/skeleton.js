for (const card of document.querySelectorAll('.fms-skel')) {
  const text = card.querySelector('p');
  text.innerHTML = `<span>${text.innerHTML}</span>`; // one bar per line of text
  // Every bar shows its own slice of one gradient, so a single shine crosses the whole card.
  for (const bar of card.querySelectorAll('.fms-skel-face, b, small, p span')) {
    bar.style.setProperty('--x', `${-bar.offsetLeft}px`);
  }

  const load = () => {
    card.setAttribute('aria-busy', 'true');
    // Demo delay. Real one: set aria-busy to false once the data is in place.
    setTimeout(() => card.setAttribute('aria-busy', 'false'), 2400);
  };
  card.querySelector('button').addEventListener('click', load);
  load();
}
