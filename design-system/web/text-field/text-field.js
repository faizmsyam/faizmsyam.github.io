for (const field of document.querySelectorAll('.fms-field')) {
  const input = field.querySelector('input');
  const note = field.querySelector('p');
  const help = note?.textContent;

  const check = () => {
    const bad = !input.validity.valid && input.value !== '';
    field.classList.toggle('is-error', bad);
    input.setAttribute('aria-invalid', bad);
    if (note) note.textContent = bad ? note.dataset.error : help;
  };

  field.addEventListener('pointerdown', event => {
    const box = input.getBoundingClientRect();
    input.style.setProperty('--x', `${((event.clientX - box.left) / box.width) * 100}%`);
  });
  input.addEventListener('blur', check);
  // Clear the error as soon as the value becomes valid, not on every key.
  input.addEventListener('input', () => input.validity.valid && check());
}
