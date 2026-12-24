const flat = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const card of document.querySelectorAll('.fms-card')) {
  const button = card.querySelector('button');
  const count = button.querySelector('b');
  let items = 0;

  card.addEventListener('pointermove', event => {
    if (flat || event.pointerType === 'touch') return;
    const box = card.getBoundingClientRect();
    const x = ((event.clientX - box.left) / box.width) * 2 - 1;
    const y = ((event.clientY - box.top) / box.height) * 2 - 1;
    card.classList.add('is-live');
    for (const [name, value] of [['--px', x], ['--py', y], ['--rx', `${y * -7}deg`], ['--ry', `${x * 9}deg`]]) card.style.setProperty(name, value);
  });
  card.addEventListener('pointerleave', () => {
    card.classList.remove('is-live');
    for (const name of ['--px', '--py', '--rx', '--ry']) card.style.removeProperty(name);
  });
  button.addEventListener('click', () => {
    count.textContent = ++items;
    button.classList.add('has-items');
    button.classList.remove('is-bumped');
    void button.offsetWidth;
    button.classList.add('is-bumped');
    button.setAttribute('aria-label', `Tambah kopi susu gula aren, sudah ${items}`);
    card.dispatchEvent(new CustomEvent('fms:add', { bubbles: true, detail: items }));
  });
}
