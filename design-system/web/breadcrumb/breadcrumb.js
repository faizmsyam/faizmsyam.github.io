for (const root of document.querySelectorAll('.fms-crumbs')) {
  const trail = root.querySelector('ol');
  const items = [...trail.children];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const last = items.at(-1);
  last.innerHTML = `<span>${last.innerHTML}</span>`;
  last.title = last.textContent.trim();
  const more = Object.assign(document.createElement('li'), { hidden: true, innerHTML: `<button type="button" aria-expanded="false" aria-label="${english ? 'Hidden levels' : 'Tingkat yang disembunyikan'}">\u2026</button>` });
  const list = document.createElement('ul');
  const button = more.firstChild;
  items[0].after(more);
  root.append(list);

  const toggle = open => {
    root.classList.toggle('is-open', open);
    button.setAttribute('aria-expanded', open);
  };
  /* Hides levels from the second one on until the rest fits, and lists them under the dots. */
  const fit = () => {
    const middle = items.slice(1, -1);
    for (const item of middle) item.hidden = false;
    more.hidden = true;
    const full = () => {
      last.style.flexShrink = 0;
      const wide = trail.scrollWidth > trail.clientWidth;
      last.style.flexShrink = '';
      return wide;
    };
    const gone = [];
    while (middle.length && full()) {
      const item = middle.shift();
      item.hidden = true;
      more.hidden = false;
      gone.push(item);
    }
    if (!gone.length) toggle(false);
    list.replaceChildren(...gone.map(item => {
      const row = document.createElement('li');
      row.append(item.firstElementChild.cloneNode(true));
      return row;
    }));
    list.style.left = `${more.offsetLeft}px`;
  };

  button.addEventListener('click', () => {
    toggle(!root.classList.contains('is-open'));
    if (root.classList.contains('is-open')) list.querySelector('a')?.focus({ preventScroll: true });
  });
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    toggle(false);
    button.focus();
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  new ResizeObserver(fit).observe(root);
  root.ownerDocument.fonts?.ready.then(fit); // letters change width when the font arrives
  fit();
}
