for (const root of document.querySelectorAll('.fms-bento')) {
  // The outer element measures the width, an inner one holds the columns.
  const grid = document.createElement('div');
  grid.append(...root.children);
  root.append(grid);
  const tiles = [...grid.children];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? ['Enlarge', 'Shrink'] : ['Perbesar', 'Kecilkan'];
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const icon = big => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${big ? 'M19.5 4.5 14 10m0-4.5V10h4.5M4.5 19.5 10 14m0 4.5V14H5.5' : 'M14 10l5.5-5.5M15 4.5h4.5V9M10 14l-5.5 5.5M9 19.5H4.5V15'}"/></svg>`;

  const paint = () => {
    for (const tile of tiles) {
      const big = tile.classList.contains('is-big');
      const button = tile.querySelector('button');
      button.innerHTML = icon(big);
      button.setAttribute('aria-expanded', big);
      button.setAttribute('aria-label', `${words[+big]} ${tile.querySelector('h3')?.textContent ?? ''}`.trim());
    }
  };
  /* Every tile starts from where it was: the box stretches, its text only moves. */
  const change = act => {
    const before = new Map(tiles.map(tile => [tile, tile.getBoundingClientRect()]));
    act();
    paint();
    if (calm.matches) return;
    const style = getComputedStyle(root);
    const lively = +style.getPropertyValue('--motion') > 0;
    const time = { duration: lively ? 520 : 220, easing: lively ? 'cubic-bezier(.34, 1.3, .5, 1)' : 'cubic-bezier(.3, 0, .2, 1)' };
    for (const [tile, from] of before) {
      const to = tile.getBoundingClientRect();
      const [dx, dy, sx, sy] = [from.left - to.left, from.top - to.top, from.width / to.width, from.height / to.height];
      if (dx || dy) tile.animate([{ transform: `translate(${dx}px, ${dy}px)` }, { transform: 'none' }], time);
      if (Math.abs(sx - 1) + Math.abs(sy - 1) < 0.02) continue;
      tile.animate([{ transform: `scale(${sx}, ${sy})`, transformOrigin: '0 0' }, { transform: 'none', transformOrigin: '0 0' }], { ...time, pseudoElement: '::before' });
      for (const part of tile.children) part.animate([{ opacity: 0 }, { opacity: 0, offset: 0.25 }, { opacity: 1 }], { duration: time.duration * 0.7 });
    }
  };

  for (const tile of tiles) {
    tile.classList.toggle('is-big', tile.dataset.size === '2x2');
    if (tile.dataset.size === '2x2') delete tile.dataset.size;
    const value = tile.querySelector('b');
    value?.style.setProperty('--long', Math.max(2, value.textContent.trim().length)); // long numbers get smaller type
    tile.insertAdjacentHTML('beforeend', '<button type="button"></button>');
    tile.addEventListener('click', event => {
      if (event.target.closest('a, input, select, textarea')) return;
      const big = !tile.classList.contains('is-big');
      change(() => tiles.forEach(other => other.classList.toggle('is-big', other === tile && big)));
      root.dispatchEvent(new CustomEvent('fms:focus', { bubbles: true, detail: big ? tiles.indexOf(tile) : -1 }));
    });
  }
  paint();
}
