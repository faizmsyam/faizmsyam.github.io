const idr = new Intl.NumberFormat('id-ID');

for (const pos of document.querySelectorAll('.fms-pos')) {
  const menu = pos.querySelector('.fms-pos-menu');
  const note = pos.querySelector('.fms-pos-sum small');
  const sum = pos.querySelector('strong');
  const pay = pos.querySelector('.fms-pos-pay');
  const done = pos.querySelector('.fms-pos-done');
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const cart = new Map();
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(pos).getPropertyValue('--motion') > 0;

  const total = () => [...cart].reduce((all, [item, count]) => all + item.dataset.price * count, 0);
  const draw = () => {
    const count = [...cart.values()].reduce((all, n) => all + n, 0);
    note.textContent = count ? `${count} barang` : 'Belum ada barang';
    sum.textContent = `Rp ${idr.format(total())}`;
    pay.disabled = !count;
    sum.classList.remove('is-bumped');
    void sum.offsetWidth;
    if (count) sum.classList.add('is-bumped');
  };
  const fly = item => {
    if (still || !lively()) return;
    const base = pos.getBoundingClientRect();
    const a = item.getBoundingClientRect();
    const b = sum.getBoundingClientRect();
    const dot = Object.assign(document.createElement('i'), { className: 'fms-pos-dot' });
    pos.append(dot);
    const from = [a.left + a.width / 2 - base.left - 9, a.top + a.height / 2 - base.top - 9];
    const to = [b.left - base.left + 20, b.top - base.top + 6];
    dot.animate([{ transform: `translate(${from[0]}px, ${from[1]}px)` }, { transform: `translate(${(from[0] + to[0]) / 2}px, ${from[1] - 50}px)`, offset: 0.4, easing: 'ease-in' }, { transform: `translate(${to[0]}px, ${to[1]}px) scale(.3)` }], { duration: 480, easing: 'ease-out' }).onfinish = () => dot.remove();
  };

  menu.addEventListener('click', event => {
    const item = event.target.closest('button');
    if (!item) return;
    const count = (cart.get(item) || 0) + 1;
    cart.set(item, count);
    item.classList.add('has-items');
    item.querySelector('i')?.remove();
    item.append(Object.assign(document.createElement('i'), { textContent: count }));
    fly(item);
    draw();
  });
  pay.addEventListener('click', () => {
    done.querySelector('p').textContent = `${sum.textContent}, ${note.textContent}`;
    pos.classList.add('is-paid');
    done.inert = false;
    done.querySelector('button').focus({ preventScroll: true });
    pos.dispatchEvent(new CustomEvent('fms:paid', { bubbles: true, detail: { total: total(), items: [...cart].map(([item, count]) => ({ name: item.querySelector('b').textContent, count })) } }));
  });
  done.querySelector('button').addEventListener('click', () => {
    cart.clear();
    for (const item of menu.children) {
      item.classList.remove('has-items');
      item.querySelector('i')?.remove();
    }
    pos.classList.remove('is-paid');
    done.inert = true;
    draw();
  });
}
