for (const root of document.querySelectorAll('.fms-modal')) {
  const dialog = root.querySelector('dialog');
  const form = dialog.querySelector('form');
  const content = form.querySelector('header + div');
  const foot = form.querySelector('footer');
  const words = (root.closest('[lang]')?.lang || 'id').startsWith('en') ? ['Discard your changes?', 'Keep editing', 'Discard'] : ['Buang perubahan?', 'Lanjut mengisi', 'Buang'];
  const main = document.createElement('div');
  const ask = Object.assign(document.createElement('span'), { innerHTML: `<b role="alert"></b><button type="button">${words[1]}</button><button type="button" data-drop>${words[2]}</button>` });
  main.append(...foot.children);
  foot.append(main, ask);
  let before = '';

  const values = () => JSON.stringify([...new FormData(form)]);
  const edges = () => {
    form.classList.toggle('is-scrolled', content.scrollTop > 1);
    form.classList.toggle('is-more', content.scrollHeight - content.scrollTop - content.clientHeight > 1);
  };
  const settle = () => {
    form.classList.remove('is-asking');
    ask.firstChild.textContent = '';
  };
  const leave = () => {
    if (form.classList.contains('is-asking')) return;
    if (values() === before || root.dataset.guard === 'off') return dialog.close('');
    form.classList.add('is-asking');
    ask.firstChild.textContent = words[0];
    ask.children[1].focus();
  };

  root.querySelector('button').addEventListener('click', () => {
    before = values();
    settle();
    dialog.returnValue = '';
    dialog.showModal();
    edges();
  });
  ask.children[1].addEventListener('click', () => {
    settle();
    content.querySelector('input, select, textarea')?.focus();
  });
  ask.children[2].addEventListener('click', () => dialog.close(''));
  for (const button of form.querySelectorAll('[data-close]')) button.addEventListener('click', leave);
  content.addEventListener('scroll', edges, { passive: true });
  dialog.addEventListener('pointerdown', event => event.target === dialog && leave());
  dialog.addEventListener('cancel', event => {
    event.preventDefault();
    leave();
  });
  dialog.addEventListener('close', () => {
    if (!dialog.returnValue) return form.reset();
    // What was saved is the new starting point.
    for (const field of form.querySelectorAll('input, textarea')) field.defaultValue = field.value;
    root.dispatchEvent(new CustomEvent('fms:save', { bubbles: true, detail: Object.fromEntries(new FormData(form)) }));
  });
}
