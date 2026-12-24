for (const root of document.querySelectorAll('.fms-hero')) {
  const slot = root.querySelector('output');
  if (!slot) continue;
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const money = value => `${english ? 'IDR' : 'Rp'}\u00a0${value.toLocaleString(english ? 'en' : 'id')}`;
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const order = new Map();
  const paper = document.createElement('div');
  paper.className = 'fms-hero-paper';
  slot.append(paper);

  /* The paper grows by one line and feeds out of the slot; past the bottom it keeps rolling. */
  const print = feed => {
    const before = paper.offsetHeight;
    const rows = [...order].map(([name, { price, count }]) => {
      const row = document.createElement('div');
      row.append(Object.assign(document.createElement('span'), { textContent: `${count} ${name}` }), money(price * count));
      return row;
    });
    const total = document.createElement('div');
    total.append(Object.assign(document.createElement('b'), { textContent: 'Total' }), money([...order.values()].reduce((sum, { price, count }) => sum + price * count, 0)));
    paper.replaceChildren(...rows, total);
    const over = Math.min(0, slot.clientHeight - paper.offsetHeight - 7);
    paper.style.translate = `0 ${over}px`;
    if (!feed || calm.matches) return;
    const style = getComputedStyle(root);
    const lively = +style.getPropertyValue('--motion') > 0;
    const grown = paper.offsetHeight - before;
    paper.animate([{ transform: `translateY(${-(grown || 6)}px)` }, { transform: 'none' }], { duration: lively ? 420 : 200, easing: lively ? 'steps(9)' : 'ease-out' });
  };
  root.addEventListener('click', event => {
    const button = event.target.closest('[data-price]');
    if (!button) return;
    const name = button.textContent.trim();
    const line = order.get(name) ?? { price: +button.dataset.price, count: 0 };
    order.set(name, { ...line, count: line.count + 1 });
    print(true);
  });
  const first = root.querySelector('[data-price]');
  if (first) order.set(first.textContent.trim(), { price: +first.dataset.price, count: 2 });
  print(false);
}
