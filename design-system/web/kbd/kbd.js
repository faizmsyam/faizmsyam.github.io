for (const key of document.querySelectorAll('.fms-key')) {
  const name = (key.dataset.key ?? { Ctrl: 'Control', Cmd: 'Meta' }[key.textContent] ?? key.textContent).toLowerCase();
  const is = event => event.key.toLowerCase() === name;
  addEventListener('keydown', event => is(event) && key.classList.add('is-down'));
  addEventListener('keyup', event => (is(event) || event.key === 'Meta') && key.classList.remove('is-down'));
  addEventListener('blur', () => key.classList.remove('is-down'));
}
