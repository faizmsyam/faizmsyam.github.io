for (const side of document.querySelectorAll('.fms-side')) {
  const toggle = side.querySelector('.fms-side-toggle');
  const nav = side.querySelector('nav');
  const place = () => nav.style.setProperty('--y', `${nav.querySelector('[aria-current]').offsetTop}px`);

  toggle.addEventListener('click', () => {
    const small = side.classList.toggle('is-small');
    toggle.setAttribute('aria-expanded', !small);
    toggle.setAttribute('aria-label', small ? 'Lebarkan menu' : 'Ciutkan menu');
    // The label is invisible when small, so offer it as a native tooltip.
    for (const link of nav.children) link.title = small ? link.querySelector('span').textContent : '';
  });
  nav.addEventListener('click', event => {
    const link = event.target.closest('a');
    if (!link) return;
    if (link.getAttribute('href') === '#') event.preventDefault();
    nav.querySelector('[aria-current]').removeAttribute('aria-current');
    link.setAttribute('aria-current', 'page');
    place();
  });
  place();
}
