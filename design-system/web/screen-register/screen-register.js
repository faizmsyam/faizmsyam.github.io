for (const root of document.querySelectorAll('.fms-register')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { busy: 'Creating your account', failed: 'Could not sign up. Try again.', later: s => `Send again in ${s} seconds` }
    : { busy: 'Mendaftarkan', failed: 'Belum berhasil mendaftar. Coba lagi.', later: s => `Kirim ulang dalam ${s} detik` };
  const form = root.querySelector('form');
  const done = root.querySelector('.fms-register-done');
  const card = root.querySelector('.fms-register-card');
  const bars = card.querySelectorAll('p i');
  const rule = root.querySelector('.fms-register-rule');
  const fail = root.querySelector('.fms-register-fail');
  const send = form.querySelector('[type="submit"]');
  const again = done.querySelector('[data-resend]');
  const fields = [...form.querySelectorAll('input')];
  const { name, email, password } = form.elements;
  const text = { send: send.textContent, again: again.textContent };
  let timer;

  const valid = field => field.checkValidity() && !(field.minLength > 0 && field.value.length < field.minLength);
  const complain = (field, message) => {
    const id = `${field.id}-error`;
    const others = (field.getAttribute('aria-describedby') ?? '').split(' ').filter(other => other && other !== id);
    let note = field.parentElement.querySelector('em');
    if (message) {
      note ??= field.parentElement.appendChild(Object.assign(document.createElement('em'), { id }));
      note.textContent = message;
      others.push(id);
      field.setAttribute('aria-invalid', true);
    } else {
      note?.remove();
      field.removeAttribute('aria-invalid');
    }
    if (others.length) field.setAttribute('aria-describedby', others.join(' '));
    else field.removeAttribute('aria-describedby');
  };
  const check = field => complain(field, valid(field) ? '' : field.dataset.error);

  /* The card fills in with the form, and hops when another part is right. */
  const show = () => {
    const parts = name.value.trim().split(/\s+/).filter(Boolean);
    card.querySelector('[data-initials]').textContent = [parts[0], parts.length > 1 ? parts.at(-1) : ''].map(word => [...(word ?? '')][0] ?? '').join('').toUpperCase();
    for (const spot of root.querySelectorAll('[data-show]')) spot.textContent = form.elements[spot.dataset.show].value.trim();
    rule.style.setProperty('--typed', Math.min(password.value.length, password.minLength));
    rule.classList.toggle('is-met', valid(password));
    let more = false;
    fields.forEach((field, i) => {
      const on = valid(field);
      more ||= on && !bars[i].classList.contains('is-on');
      bars[i].classList.toggle('is-on', on);
    });
    if (!more) return;
    card.classList.remove('is-hop');
    void card.offsetWidth; // restart the animation
    card.classList.add('is-hop');
  };
  const go = step => {
    root.dataset.step = step;
    form.inert = step === 1;
    done.inert = step === 0;
    (step ? done.querySelector('h2') : email).focus({ preventScroll: true });
  };
  /* Keeps people from asking for ten emails in a row. */
  const rest = () => {
    let left = 30;
    const tick = () => {
      again.setAttribute('aria-disabled', left > 0);
      again.textContent = left > 0 ? words.later(left) : text.again;
      if (left-- <= 0) clearInterval(timer);
    };
    clearInterval(timer);
    timer = setInterval(tick, 1000);
    tick();
  };
  const tell = (type, detail) => {
    let wait;
    root.dispatchEvent(new CustomEvent(type, { bubbles: true, detail: { ...detail, until: promise => (wait = promise) } }));
    return wait;
  };

  form.addEventListener('input', ({ target }) => {
    if (target.hasAttribute('aria-invalid')) check(target);
    show();
  });
  form.addEventListener('focusout', ({ target, relatedTarget }) => {
    // Only adds errors here. A message from the server stays until the field changes.
    if (target.value && fields.includes(target) && !valid(target) && !target.parentElement.contains(relatedTarget)) check(target);
  });
  form.querySelector('.fms-register-field button').addEventListener('click', ({ currentTarget }) => {
    const open = password.type === 'password';
    password.type = open ? 'text' : 'password';
    currentTarget.setAttribute('aria-pressed', open);
  });
  form.addEventListener('submit', async event => {
    event.preventDefault();
    if (send.getAttribute('aria-disabled') === 'true') return;
    fail.textContent = '';
    fields.forEach(check);
    const wrong = fields.find(field => field.hasAttribute('aria-invalid'));
    if (wrong) return wrong.focus();
    send.setAttribute('aria-disabled', true);
    send.textContent = words.busy;
    try {
      // Call until(promise) to wait for your server. Reject with { field: 'email', message: '...' } to show the message there.
      await tell('fms:register', { name: name.value.trim(), email: email.value.trim(), password: password.value });
      rest();
      go(1);
    } catch (error) {
      const field = form.elements[error?.field];
      if (field) {
        complain(field, error.message);
        field.focus();
      } else fail.textContent = words.failed;
    }
    send.removeAttribute('aria-disabled');
    send.textContent = text.send;
  });
  again.addEventListener('click', () => {
    if (again.getAttribute('aria-disabled') === 'true') return;
    tell('fms:resend', { email: email.value.trim() });
    rest();
  });
  done.querySelector('[data-back]').addEventListener('click', () => go(0));
  show();
}
