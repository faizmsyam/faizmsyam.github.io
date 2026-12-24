for (const login of document.querySelectorAll('.fms-login')) {
  const [ask, check, done] = login.querySelectorAll('form');
  const phone = ask.querySelector('input');
  const code = check.querySelector('input');
  const note = check.querySelector('small');
  const hint = note.textContent;

  const go = step => {
    login.dataset.step = step;
    [ask, check, done].forEach((form, i) => (form.inert = i !== step));
    // Focus moves with the panel, without scrolling the page to it.
    const target = [phone, code, done.querySelector('button')][step];
    if (step || login.contains(login.getRootNode().activeElement)) target.focus({ preventScroll: true });
  };
  const wrong = message => {
    const field = code.parentElement;
    field.classList.remove('is-wrong');
    void field.offsetWidth;
    field.classList.add('is-wrong');
    note.textContent = message;
    code.value = '';
  };

  phone.addEventListener('input', () => {
    const digits = phone.value.replace(/\D/g, '').replace(/^(62|0)/, '').slice(0, 11);
    phone.value = digits.replace(/^(\d{3})(\d{0,4})(\d*)$/, (_, a, b, c) => [a, b, c].filter(Boolean).join(' '));
  });
  ask.addEventListener('submit', event => {
    event.preventDefault();
    check.querySelector('[data-phone]').textContent = `+62 ${phone.value}`;
    note.textContent = hint;
    go(1);
  });
  code.addEventListener('input', () => {
    code.value = code.value.replace(/\D/g, '');
    if (code.value.length < 6) return;
    // Demo check. Real one: ask your server, then call go(2) or wrong('...').
    if (code.value === '482913') go(2);
    else wrong('Kode salah. Periksa SMS terakhir.');
  });
  check.addEventListener('submit', event => event.preventDefault());
  check.querySelector('[data-back]').addEventListener('click', () => {
    code.value = '';
    code.parentElement.classList.remove('is-wrong');
    go(0);
  });
  done.querySelector('[data-restart]').addEventListener('click', () => {
    login.dispatchEvent(new CustomEvent('fms:done', { bubbles: true }));
    phone.value = code.value = '';
    go(0);
  });
}
