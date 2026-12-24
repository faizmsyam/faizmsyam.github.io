for (const group of document.querySelectorAll('.fms-segment')) {
  const items = [...group.querySelectorAll('[role="radio"]')];
  // data-name sends the value along with a normal form.
  const field = Object.assign(document.createElement('input'), { type: 'hidden', name: group.dataset.name ?? '' });
  if (field.name) group.append(field);
  const keep = item => (field.value = item.value || item.textContent.trim());

  const place = item => {
    group.style.setProperty('--left', `${item.offsetLeft}px`);
    group.style.setProperty('--right', `${group.clientWidth - item.offsetLeft - item.offsetWidth}px`);
  };
  const select = next => {
    const from = items.findIndex(item => item.getAttribute('aria-checked') === 'true');
    const forward = items.indexOf(next) >= from;
    group.style.setProperty('--trail', forward ? '.5s' : '.28s');
    group.style.setProperty('--lead', forward ? '.28s' : '.5s');
    for (const item of items) {
      item.setAttribute('aria-checked', item === next);
      item.tabIndex = item === next ? 0 : -1;
    }
    place(next);
    keep(next);
    group.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: items.indexOf(next) }));
  };

  group.addEventListener('click', event => {
    const item = event.target.closest('[role="radio"]');
    if (item) select(item);
  });
  group.addEventListener('keydown', event => {
    const step = { ArrowRight: 1, ArrowLeft: -1 }[event.key];
    if (!step) return;
    const next = items[(items.indexOf(event.target) + step + items.length) % items.length];
    next.focus();
    select(next);
  });
  const current = () => items.find(item => item.getAttribute('aria-checked') === 'true');
  keep(current());
  // The names change width too, for example when the font arrives.
  const watch = new ResizeObserver(() => place(current()));
  for (const part of [group, ...items]) watch.observe(part);
}
