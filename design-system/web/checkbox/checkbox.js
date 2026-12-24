for (const group of document.querySelectorAll('.fms-tick')) {
  const all = group.querySelector('[data-all]');
  const items = [...group.querySelectorAll('input[type="checkbox"]')].filter(input => input !== all && !input.disabled);

  const sync = () => {
    const on = items.filter(input => input.checked).length;
    if (all) {
      all.checked = on === items.length;
      all.indeterminate = on > 0 && on < items.length;
    }
    return items.filter(input => input.checked).map(input => input.value);
  };
  group.addEventListener('change', event => {
    if (event.target === all) for (const input of items) input.checked = all.checked;
    group.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: sync() }));
  });
  sync();
}
