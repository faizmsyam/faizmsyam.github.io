for (const crew of document.querySelectorAll('.fms-crew')) {
  const button = crew.querySelector('button');
  const more = button.textContent;
  button.addEventListener('click', () => {
    const open = crew.classList.toggle('is-open');
    button.setAttribute('aria-expanded', open);
    button.setAttribute('aria-label', open ? 'Ciutkan' : `${more}, tampilkan semua`);
    button.textContent = open ? '−' : more;
  });
}
