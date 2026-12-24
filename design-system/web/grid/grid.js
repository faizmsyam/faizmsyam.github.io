for (const root of document.querySelectorAll('.fms-grid')) {
  const list = root.querySelector('ul');
  const size = root.querySelector('input[type="range"]');
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const columns = () => getComputedStyle(list).gridTemplateColumns.split(' ').length;
  const look = () => new Map([...list.children].map(item => [item, [item.offsetLeft, item.offsetTop]]));
  let [count, places, wait] = [0, new Map(), 0];

  /* Tiles glide only when they change column. While the width itself changes they simply follow it. */
  const settle = always => {
    const before = places;
    const [was, now] = [count, columns()];
    places = look();
    count = now;
    if (calm.matches || !was || (was === now && !always)) return;
    const style = getComputedStyle(root);
    const lively = +style.getPropertyValue('--motion') > 0;
    const time = { duration: lively ? 480 : 200, easing: lively ? style.getPropertyValue('--spring') : 'ease-out' };
    root.classList.add('is-gliding'); // a tile on its way in from the side must not widen the page
    clearTimeout(wait);
    wait = setTimeout(() => root.classList.remove('is-gliding'), time.duration + 60);
    for (const [item, [x, y]] of places) {
      const from = before.get(item);
      if (!from) item.animate([{ opacity: 0, transform: 'scale(.7)' }, { opacity: 1, transform: 'none' }], time);
      else if (from[0] !== x || from[1] !== y) {
        const now = new DOMMatrix(getComputedStyle(item).transform); // still on its way from the last change
        item.animate([{ transform: `translate(${from[0] - x + now.e}px, ${from[1] - y + now.f}px)` }, { transform: 'none' }], time);
      }
    }
  };
  size?.addEventListener('input', () => {
    root.style.setProperty('--min', `${size.value}px`);
    settle();
  });
  if (size) root.style.setProperty('--min', `${size.value}px`);
  new ResizeObserver(() => settle()).observe(list);
  new MutationObserver(() => settle(true)).observe(list, { childList: true });
}
