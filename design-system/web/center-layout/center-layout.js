for (const root of document.querySelectorAll('.fms-center')) {
  const form = root.querySelector('form');
  const input = root.querySelector('input');
  if (!form || !input) continue;
  const play = name => {
    input.classList.remove('is-typed', 'is-empty');
    void input.offsetWidth; // start the animation again
    input.classList.add(name);
  };
  form.noValidate = true;
  input.addEventListener('input', () => {
    input.value = input.value.replace(/\D/g, '');
    if (input.value) play('is-typed');
  });
  form.addEventListener('submit', event => {
    event.preventDefault();
    if (!+input.value) {
      play('is-empty');
      input.focus();
      return;
    }
    root.dispatchEvent(new CustomEvent('fms:enter', { bubbles: true, detail: input.value }));
  });
}
