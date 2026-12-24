const LEVELS = ['Minimal 8 karakter.', 'Lemah. Minimal 8 karakter, campur huruf dan angka.', 'Sedang. Tambah huruf besar atau simbol.', 'Kuat.', 'Sangat kuat.'];

for (const box of document.querySelectorAll('.fms-pass')) {
  const input = box.querySelector('input');
  const eye = box.querySelector('button');
  const note = box.querySelector('p');

  // A hint for people, not a security check: always validate on the server.
  const score = value => {
    if (!value) return 0;
    if (value.length < 8) return 1;
    const kinds = [/[a-z]/, /[A-Z]/, /\d/, /[^\w\s]/].filter(rule => rule.test(value)).length;
    return Math.min(4, Math.max(1, kinds + (value.length >= 14 ? 1 : 0)));
  };

  input.addEventListener('input', () => {
    const level = score(input.value);
    box.dataset.level = level;
    note.textContent = LEVELS[level];
  });
  eye.addEventListener('click', () => {
    const show = input.type === 'password';
    input.type = show ? 'text' : 'password';
    eye.setAttribute('aria-pressed', show);
    eye.setAttribute('aria-label', show ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi');
    input.focus();
  });
}
