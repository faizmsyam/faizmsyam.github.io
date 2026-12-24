for (const root of document.querySelectorAll('.fms-tree')) {
  const FOLDER = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3.5 17V7A2.5 2.5 0 0 1 6 4.5h3.5l2 2.5H18A2.5 2.5 0 0 1 20.5 9.5"/><path class="fms-tree-lid" d="M3.5 17A2.5 2.5 0 0 0 6 19.5h12a2.5 2.5 0 0 0 2.5-2.5V9.5h-17z"/></svg>';
  const FILE = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M7 3.5h7l4.5 4.5V18A2.5 2.5 0 0 1 16 20.5H7A2.5 2.5 0 0 1 4.5 18V6A2.5 2.5 0 0 1 7 3.5zM13.5 4v4.5H18"/></svg>';
  root.setAttribute('role', 'tree');

  const dress = (list, deep) => {
    if (list !== root) list.setAttribute('role', 'group');
    for (const item of [...list.children]) {
      const inner = item.querySelector('ul');
      const link = [...item.children].find(el => el.tagName === 'A');
      const row = link ?? document.createElement('div');
      const label = document.createElement('span');
      label.textContent = (link ?? item.firstChild).textContent.trim();
      if (!link) item.firstChild.remove();
      row.className = 'fms-tree-row';
      row.replaceChildren(label);
      row.insertAdjacentHTML('afterbegin', inner ? FOLDER : FILE);
      if (link) link.tabIndex = -1;
      item.prepend(row);
      item.style.setProperty('--deep', deep);
      item.setAttribute('role', 'treeitem');
      item.setAttribute('aria-label', label.textContent);
      item.tabIndex = -1;
      if (link?.hasAttribute('aria-current')) item.setAttribute('aria-selected', true);
      if (!inner) continue;
      item.setAttribute('aria-expanded', 'open' in item.dataset);
      const branch = Object.assign(document.createElement('div'), { className: 'fms-tree-branch', role: 'none' });
      inner.replaceWith(branch);
      branch.append(inner);
      dress(inner, deep + 1);
    }
  };
  dress(root, 0);
  const all = [...root.querySelectorAll('[role="treeitem"]')];
  const parent = item => item.parentElement.closest('[role="treeitem"]');
  const open = item => item.getAttribute('aria-expanded') === 'true';
  const shown = () => all.filter(item => {
    for (let up = parent(item); up; up = parent(up)) if (!open(up)) return false;
    return true;
  });
  const focus = item => {
    for (const other of all) other.tabIndex = other === item ? 0 : -1;
    item.focus();
  };
  const fold = (item, on) => {
    item.setAttribute('aria-expanded', on);
    root.dispatchEvent(new CustomEvent('fms:fold', { bubbles: true, detail: { name: item.ariaLabel, open: on } }));
  };
  const pick = item => {
    if (item.hasAttribute('aria-expanded')) return fold(item, !open(item));
    for (const other of all) {
      other.toggleAttribute('aria-selected', false);
      other.firstElementChild.removeAttribute('aria-current');
    }
    item.setAttribute('aria-selected', true);
    item.firstElementChild.setAttribute('aria-current', 'true');
  };

  (root.querySelector('[aria-selected]') ?? all[0]).tabIndex = 0;
  root.addEventListener('click', event => {
    const item = event.target.closest('.fms-tree-row')?.parentElement;
    if (!item) return;
    focus(item);
    pick(item);
  });
  root.addEventListener('keydown', event => {
    const item = event.target.closest('[role="treeitem"]');
    const list = shown();
    const at = list.indexOf(item);
    const go = {
      ArrowDown: () => list[at + 1],
      ArrowUp: () => list[at - 1],
      Home: () => list[0],
      End: () => list.at(-1),
      ArrowRight: () => (item.hasAttribute('aria-expanded') && !open(item) ? fold(item, true) : open(item) && list[at + 1]),
      ArrowLeft: () => (open(item) ? fold(item, false) : parent(item)),
      Enter: () => (item.firstElementChild.tagName === 'A' ? item.firstElementChild.click() : pick(item)),
      ' ': () => pick(item),
      '*': () => [...item.parentElement.children].forEach(other => other.hasAttribute('aria-expanded') && fold(other, true)),
    }[event.key] ?? (/^[\p{L}\d]$/u.test(event.key) && !event.ctrlKey && !event.metaKey ? () => [...list.slice(at + 1), ...list.slice(0, at)].find(other => other.ariaLabel.toLowerCase().startsWith(event.key.toLowerCase())) : null);
    if (!go) return;
    event.preventDefault();
    const next = go();
    if (next?.focus) focus(next);
  });
}
