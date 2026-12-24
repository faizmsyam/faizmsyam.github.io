for (const group of document.querySelectorAll('.fms-chips')) {
  const chips = [...group.querySelectorAll('button')];
  for (const chip of chips) chip.insertAdjacentHTML('afterbegin', '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5" pathLength="1" /></svg>');

  const chosen = () => chips.filter(item => item.getAttribute('aria-pressed') === 'true');
  // data-name sends the value along with a normal form.
  const keep = () => {
    for (const field of group.querySelectorAll('input[type="hidden"]')) field.remove();
    if (group.dataset.name) group.append(...chosen().map(chip => Object.assign(document.createElement('input'), { type: 'hidden', name: group.dataset.name, value: chip.value || chip.textContent.trim() })));
  };
  keep();

  group.addEventListener('click', event => {
    const chip = event.target.closest('button');
    if (!chip) return;
    chip.setAttribute('aria-pressed', chip.getAttribute('aria-pressed') !== 'true');
    keep();
    const detail = chosen().map(item => item.textContent.trim());
    group.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail }));
  });
}
