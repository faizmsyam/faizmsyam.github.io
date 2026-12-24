for (const tabs of document.querySelectorAll('.fms-tabs')) {
  const list = tabs.querySelector('[role="tablist"]');
  const items = [...list.children];
  const panel = tabs.querySelector('[role="tabpanel"]');
  const pages = [...panel.children];

  const place = tab => {
    list.style.setProperty('--left', `${tab.offsetLeft}px`);
    list.style.setProperty('--right', `${list.clientWidth - tab.offsetLeft - tab.offsetWidth}px`);
  };
  const select = next => {
    const from = items.findIndex(tab => tab.getAttribute('aria-selected') === 'true');
    const to = items.indexOf(next);
    if (from === to) return;
    const forward = to > from;
    list.style.setProperty('--trail', forward ? '.5s' : '.28s');
    list.style.setProperty('--lead', forward ? '.28s' : '.5s');
    panel.style.setProperty('--dir', forward ? 1 : -1);
    items.forEach((tab, i) => {
      tab.setAttribute('aria-selected', i === to);
      tab.tabIndex = i === to ? 0 : -1;
      pages[i].hidden = i !== to;
    });
    panel.setAttribute('aria-labelledby', next.id);
    place(next);
    tabs.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: to }));
  };

  list.addEventListener('click', event => {
    const tab = event.target.closest('[role="tab"]');
    if (tab) select(tab);
  });
  list.addEventListener('keydown', event => {
    const step = { ArrowRight: 1, ArrowLeft: -1 }[event.key];
    if (!step) return;
    const next = items[(items.indexOf(event.target) + step + items.length) % items.length];
    next.focus();
    select(next);
  });
  // The names change width too, for example when the font arrives.
  const watch = new ResizeObserver(() => place(items.find(tab => tab.getAttribute('aria-selected') === 'true')));
  for (const part of [list, ...items]) watch.observe(part);
}
