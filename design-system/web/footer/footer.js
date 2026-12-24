for (const root of document.querySelectorAll('.fms-footer')) {
  const name = root.querySelector('b');
  for (const letter of name.getAttribute('aria-label')) name.append(Object.assign(document.createElement('i'), { textContent: letter, ariaHidden: 'true' }));
  name.setAttribute('role', 'img');
}
