for (const root of document.querySelectorAll('.fms-treepick')) {
  const tree = root.querySelector('ul');
  const title = root.querySelector('span');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { empty: 'Choose', fold: name => `Collapse ${name}`, unfold: name => `Expand ${name}` } : { empty: 'Pilih', fold: name => `Ciutkan ${name}`, unfold: name => `Bentangkan ${name}` };
  const box = Object.assign(document.createElement('div'), { className: 'fms-treepick-box' });
  const opener = Object.assign(document.createElement('button'), { type: 'button', className: 'fms-treepick-open', innerHTML: '<b></b><small></small><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>' });
  const panel = Object.assign(document.createElement('div'), { className: 'fms-treepick-pop', role: 'group', ariaLabel: title.textContent, tabIndex: -1 });
  const [value, count] = opener.children;
  opener.id = `${title.id}-open`;
  opener.setAttribute('aria-expanded', false);
  opener.setAttribute('aria-labelledby', `${title.id} ${opener.id}`);
  tree.replaceWith(box);
  panel.append(tree);
  box.append(opener, panel);

  const branches = [...tree.querySelectorAll('li')].filter(li => li.querySelector('ul'));
  const own = li => li.querySelector('input');
  const name = li => li.querySelector('label').textContent.trim();
  const leaves = part => [...part.querySelectorAll('input')].filter(input => !input.closest('li').querySelector('ul'));
  const fold = (li, open) => {
    li.classList.toggle('is-unfolded', open);
    const button = li.querySelector('button');
    button.setAttribute('aria-expanded', open);
    button.setAttribute('aria-label', open ? words.fold(name(li)) : words.unfold(name(li)));
  };
  for (const li of branches) {
    const inner = li.querySelector('ul');
    const wrap = Object.assign(document.createElement('div'), { className: 'fms-treepick-branch' });
    const button = Object.assign(document.createElement('button'), { type: 'button', innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg>' });
    inner.replaceWith(wrap);
    wrap.append(inner);
    li.prepend(button);
    button.addEventListener('click', () => fold(li, !li.classList.contains('is-unfolded')));
  }

  /* A parent follows its children: all, some or none. */
  const sync = () => {
    for (const li of [...branches].reverse()) {
      const on = leaves(li).filter(input => input.checked).length;
      own(li).checked = on === leaves(li).length;
      own(li).indeterminate = on > 0 && !own(li).checked;
    }
    // A full branch is named once, not leaf by leaf.
    const texts = [];
    const walk = list => {
      for (const li of list.children) {
        const inner = li.querySelector('ul');
        if (own(li).checked) texts.push(name(li));
        else if (inner) walk(inner);
      }
    };
    walk(tree);
    const on = leaves(tree).filter(input => input.checked);
    value.textContent = texts.join(', ') || root.dataset.placeholder || words.empty;
    value.classList.toggle('is-empty', !texts.length);
    count.textContent = on.length;
    count.hidden = !on.length;
    return on.map(input => input.value);
  };
  const toggle = open => {
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    if (!open) return;
    const at = box.getBoundingClientRect();
    root.classList.toggle('is-up', innerHeight - at.bottom < panel.offsetHeight + 12 && at.top > panel.offsetHeight);
  };

  tree.addEventListener('change', event => {
    for (const input of leaves(event.target.closest('li'))) input.checked = event.target.checked;
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: sync() }));
  });
  tree.addEventListener('keydown', event => {
    const folded = input => {
      const branch = input.closest('.fms-treepick-branch');
      return branch && !branch.parentElement.classList.contains('is-unfolded');
    };
    const shown = [...tree.querySelectorAll('input')].filter(input => !folded(input));
    const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (step && event.target.matches('input')) {
      event.preventDefault();
      shown[shown.indexOf(event.target) + step]?.focus();
    }
    const li = event.target.closest('li');
    if ((event.key === 'ArrowRight' || event.key === 'ArrowLeft') && branches.includes(li)) fold(li, event.key === 'ArrowRight');
  });
  opener.addEventListener('click', () => {
    toggle(!root.classList.contains('is-open'));
    if (root.classList.contains('is-open')) tree.querySelector('input').focus({ preventScroll: true });
  });
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    event.stopPropagation();
    toggle(false);
    opener.focus({ preventScroll: true });
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  sync();
  for (const li of branches) fold(li, own(li).indeterminate);
}
