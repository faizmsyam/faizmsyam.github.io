for (const group of document.querySelectorAll('.fms-plans')) {
  const marker = Object.assign(document.createElement('i'), { className: 'fms-plans-marker' });
  group.append(marker);

  const place = () => {
    const card = group.querySelector('input:checked')?.closest('label');
    if (!card) return;
    // Measured in both directions, so the cards may also sit in columns.
    for (const [name, value] of [['--x', card.offsetLeft], ['--y', card.offsetTop], ['--w', card.offsetWidth], ['--h', card.offsetHeight]]) group.style.setProperty(name, `${value}px`);
  };
  group.addEventListener('change', () => {
    group.classList.add('is-ready');
    place();
    group.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: group.querySelector('input:checked').value }));
  });
  new ResizeObserver(place).observe(group);
}
