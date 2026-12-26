for (const root of document.querySelectorAll('.fms-reset')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { busy: 'One moment', failed: 'That did not work. Try again.', later: s => `Send again in ${s} seconds` }
    : { busy: 'Sebentar', failed: 'Belum berhasil. Coba lagi.', later: s => `Kirim ulang dalam ${s} detik` };
  const steps = [...root.querySelector('.fms-reset-track').children];
  const [ask, check, renew, done] = steps;
  const lock = root.querySelector('.fms-reset-lock');
  const [email, code, password] = [ask, check, renew].map(form => form.querySelector('.fms-reset-field input'));
  const again = check.querySelector('[data-resend]');
  const pips = lock.querySelectorAll('circle');
  const text = again.textContent;
  let busy = false;
  let timer;

  const complain = (field, message) => {
    const id = `${field.id}-error`;
    const others = (field.getAttribute('aria-describedby') ?? '').split(' ').filter(other => other && other !== id);
    let note = field.parentElement.querySelector('em');
    if (message) {
      note ??= field.parentElement.appendChild(Object.assign(document.createElement('em'), { id }));
      note.textContent = message;
      others.push(id);
      field.setAttribute('aria-invalid', true);
      field.focus({ preventScroll: true });
    } else {
      note?.remove();
      field.removeAttribute('aria-invalid');
    }
    if (others.length) field.setAttribute('aria-describedby', others.join(' '));
    else field.removeAttribute('aria-describedby');
  };
  const valid = field => field.checkValidity() && !(field.minLength > 0 && field.value.length < field.minLength);

  /* The lock follows the form: one light per digit, open after the code, and closing again as the new password grows. */
  const show = () => {
    const step = Number(root.dataset.step);
    pips.forEach((pip, i) => pip.classList.toggle('is-on', step > 1 || (step === 1 && i < code.value.length)));
    lock.style.setProperty('--open', step === 2 ? 1 - Math.min(1, password.value.length / password.minLength) : 0);
  };
  const go = step => {
    root.dataset.step = step;
    steps.forEach((panel, i) => (panel.inert = i !== step));
    show();
    (steps[step].querySelector('.fms-reset-field input') ?? steps[step].querySelector('h2')).focus({ preventScroll: true });
  };
  /* Keeps people from asking for ten codes in a row. */
  const rest = () => {
    let left = 30;
    const tick = () => {
      again.setAttribute('aria-disabled', left > 0);
      again.textContent = left > 0 ? words.later(left) : text;
      if (left-- <= 0) clearInterval(timer);
    };
    clearInterval(timer);
    timer = setInterval(tick, 1000);
    tick();
  };
  // Call until(promise) in your listener to wait for the server. A rejected promise shows its message under the field.
  const tell = (type, detail) => {
    let wait;
    root.dispatchEvent(new CustomEvent(type, { bubbles: true, detail: { ...detail, until: promise => (wait = promise) } }));
    return wait;
  };
  const run = async (field, type, detail, next) => {
    if (busy) return;
    if (!valid(field)) return complain(field, field.dataset.error);
    const send = field.form.querySelector('[type="submit"]');
    const label = send?.textContent;
    complain(field, '');
    busy = true;
    if (send) send.textContent = words.busy;
    root.setAttribute('aria-busy', true);
    try {
      await tell(type, detail);
      next();
    } catch (error) {
      if (field === code) code.value = '';
      show();
      complain(field, error?.message || (field === code ? field.dataset.error : words.failed));
    }
    busy = false;
    if (send) send.textContent = label;
    root.removeAttribute('aria-busy');
  };

  ask.addEventListener('submit', event => {
    event.preventDefault();
    run(email, 'fms:ask', { email: email.value.trim() }, () => {
      check.querySelector('[data-email]').textContent = renew.querySelector('.fms-reset-user').value = email.value.trim();
      code.value = '';
      rest();
      go(1);
    });
  });
  code.addEventListener('input', () => {
    code.value = code.value.replace(/\D/g, '').slice(0, 6);
    if (code.value) complain(code, '');
    show();
    // Without until(promise) every code passes, so check it on your server.
    if (code.value.length === 6) run(code, 'fms:check', { email: email.value.trim(), code: code.value }, () => go(2));
  });
  check.addEventListener('submit', event => event.preventDefault());
  again.addEventListener('click', () => {
    if (again.getAttribute('aria-disabled') === 'true') return;
    tell('fms:ask', { email: email.value.trim() });
    rest();
  });
  check.querySelector('[data-back]').addEventListener('click', () => {
    complain(code, '');
    code.value = '';
    go(0);
  });
  password.addEventListener('input', () => {
    if (password.hasAttribute('aria-invalid') && valid(password)) complain(password, '');
    show();
  });
  renew.querySelector('.fms-reset-field button').addEventListener('click', ({ currentTarget }) => {
    const open = password.type === 'password';
    password.type = open ? 'text' : 'password';
    currentTarget.setAttribute('aria-pressed', open);
  });
  renew.addEventListener('submit', event => {
    event.preventDefault();
    run(password, 'fms:save', { email: email.value.trim(), code: code.value, password: password.value }, () => {
      password.value = code.value = '';
      go(3);
    });
  });
  done.querySelector('[data-finish]').addEventListener('click', () => {
    root.dispatchEvent(new CustomEvent('fms:done', { bubbles: true }));
    go(0);
  });
  email.addEventListener('input', () => email.hasAttribute('aria-invalid') && valid(email) && complain(email, ''));
}
