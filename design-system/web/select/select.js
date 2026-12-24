for (const select of document.querySelectorAll('.fms-select')) {
  const button = select.querySelector('button');
  const value = select.querySelector('b');
  const options = [...select.querySelectorAll('[role="option"]')];
  const chosen = () => options.findIndex(option => option.getAttribute('aria-selected') === 'true');
  let active = chosen();
  let typed = '';
  let typing;
  // data-name sends the value along with a normal form.
  const field = Object.assign(document.createElement('input'), { type: 'hidden', name: select.dataset.name ?? '' });
  if (field.name) select.append(field);
  const keep = option => (field.value = option ? option.dataset.value ?? option.textContent.trim() : '');
  keep(options[active]);

  const highlight = index => {
    active = (index + options.length) % options.length;
    options.forEach((option, i) => option.classList.toggle('is-active', i === active));
    button.setAttribute('aria-activedescendant', options[active].id);
  };
  const toggle = open => {
    select.classList.toggle('is-open', open);
    button.setAttribute('aria-expanded', open);
    if (open) highlight(Math.max(0, chosen()));
    else button.removeAttribute('aria-activedescendant');
  };
  const pick = index => {
    options.forEach((option, i) => option.setAttribute('aria-selected', i === index));
    value.textContent = options[index].textContent;
    keep(options[index]);
    toggle(false);
    select.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value.textContent }));
  };

  options.forEach((option, i) => {
    option.style.setProperty('--i', i);
    option.addEventListener('pointermove', () => active !== i && highlight(i));
    option.addEventListener('click', () => pick(i));
  });
  button.addEventListener('click', () => toggle(!select.classList.contains('is-open')));
  button.addEventListener('keydown', event => {
    const open = select.classList.contains('is-open');
    if (event.key === 'Escape') return toggle(false);
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      return open ? highlight(active + (event.key === 'ArrowDown' ? 1 : -1)) : toggle(true);
    }
    if (open && (event.key === 'Home' || event.key === 'End')) {
      event.preventDefault();
      return highlight(event.key === 'Home' ? 0 : options.length - 1);
    }
    if (open && (event.key === 'Enter' || (event.key === ' ' && !typed))) {
      event.preventDefault();
      typed = '';
      return pick(active);
    }
    // Typing jumps to the first option that starts with those letters.
    if (event.key.length !== 1 || event.ctrlKey || event.metaKey) return;
    event.preventDefault();
    typed += event.key.toLowerCase();
    clearTimeout(typing);
    typing = setTimeout(() => (typed = ''), 600);
    const hit = options.findIndex(option => option.textContent.trim().toLowerCase().startsWith(typed));
    if (hit < 0) return;
    if (!open) toggle(true);
    highlight(hit);
  });
  addEventListener('pointerdown', event => event.composedPath().includes(select) || toggle(false));
}
