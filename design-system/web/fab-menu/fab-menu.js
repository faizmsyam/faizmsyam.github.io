for (const menu of document.querySelectorAll('.fms-fab')) {
  const main = menu.querySelector('.fms-fab-main');
  const toggle = open => {
    menu.classList.toggle('is-open', open);
    main.setAttribute('aria-expanded', open);
  };
  main.addEventListener('click', () => toggle(!menu.classList.contains('is-open')));
  menu.addEventListener('click', event => event.target.closest('.fms-fab-item') && toggle(false));
  menu.addEventListener('keydown', event => {
    if (event.key !== 'Escape') return;
    toggle(false);
    main.focus();
  });
}
