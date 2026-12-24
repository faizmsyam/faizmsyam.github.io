for (const root of document.querySelectorAll('.fms-org')) {
  const tree = root.querySelector('ul');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const count = item => item.querySelectorAll('li').length;

  for (const item of root.querySelectorAll('li')) {
    const below = item.querySelector(':scope > ul');
    if (!below) continue;
    [...below.children].forEach((child, n) => child.style.setProperty('--n', n));
    const name = item.querySelector('b').textContent;
    const button = Object.assign(document.createElement('button'), { type: 'button' });
    item.querySelector('p').append(button);
    const set = open => {
      item.classList.toggle('is-shut', !open);
      button.setAttribute('aria-expanded', open);
      button.setAttribute('aria-label', english ? `${name}, ${count(item)} people below` : `${name}, ${count(item)} orang di bawahnya`);
      button.textContent = open ? '\u2212' : count(item);
    };
    set(!item.hasAttribute('data-shut'));
    button.addEventListener('click', () => {
      const open = item.classList.contains('is-shut');
      set(open);
      item.classList.toggle('is-fresh', open);
      fit();
    });
  }

  /* A tree when it fits, an indented list when it does not. */
  const fit = () => {
    root.classList.remove('is-narrow');
    root.classList.toggle('is-narrow', tree.scrollWidth > root.clientWidth + 1);
  };
  fit();
  root.ownerDocument.fonts?.ready.then(fit); // letters change width when the font arrives
  let width = root.clientWidth;
  new ResizeObserver(() => {
    if (root.clientWidth === width) return;
    width = root.clientWidth;
    fit();
  }).observe(root);
}
