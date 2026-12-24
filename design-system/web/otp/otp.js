for (const otp of document.querySelectorAll('.fms-otp')) {
  const input = otp.querySelector('input');
  const cells = [...otp.querySelectorAll('i')];
  const note = otp.querySelector('p');
  const help = note.textContent;
  cells.forEach((cell, i) => cell.style.setProperty('--i', i));

  // Call these from your own check: otp.finish(true) or otp.finish(false, 'Kode sudah kedaluwarsa.')
  otp.finish = (ok, message) => {
    otp.dataset.state = ok ? 'ok' : 'error';
    note.textContent = message || (ok ? 'Kode cocok.' : 'Kode salah. Periksa lagi pesan terakhir.');
    if (!ok) setTimeout(() => {
      input.value = '';
      draw();
    }, 700);
  };

  const draw = () => {
    cells.forEach((cell, i) => {
      const digit = input.value[i] || '';
      if (cell.textContent !== digit) {
        cell.replaceChildren();
        if (digit) cell.append(Object.assign(document.createElement('b'), { textContent: digit }));
      }
      cell.classList.toggle('is-active', i === Math.min(input.value.length, cells.length - 1));
    });
  };

  input.addEventListener('input', () => {
    input.value = input.value.replace(/\D/g, '').slice(0, cells.length);
    if (input.value) {
      delete otp.dataset.state;
      note.textContent = help;
    }
    draw();
    if (input.value.length < cells.length) return;
    otp.dispatchEvent(new CustomEvent('fms:complete', { bubbles: true, detail: input.value }));
    if (otp.dataset.demo) otp.finish(input.value === otp.dataset.demo);
  });
  draw();
}
