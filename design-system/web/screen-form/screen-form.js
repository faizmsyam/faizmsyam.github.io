for (const root of document.querySelectorAll('.fms-page-form')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { dirty: 'Not saved yet', saving: 'Saving', saved: 'Saved', failed: 'Could not save. Try again.', check: n => `${n} to check` }
    : { dirty: 'Belum disimpan', saving: 'Menyimpan', saved: 'Tersimpan', failed: 'Gagal menyimpan. Coba lagi.', check: n => `${n} perlu dicek` };
  const status = root.querySelector('output');
  const send = root.querySelector('[type="submit"]');
  const plate = root.querySelector('figure i');
  const fields = [...root.elements].filter(field => field.name);
  const shown = new Map([...root.querySelectorAll('[data-show]')].map(spot => [spot, spot.textContent]));
  const digits = text => text.replace(/\D/g, '').slice(0, 9);
  const group = text => (text ? Number(text).toLocaleString(english ? 'en' : 'id') : '');
  let start = '';
  let spin = 0;

  const values = () => Object.fromEntries(fields.map(field => [field.name, field.type === 'checkbox' ? field.checked : field.name === 'harga' ? Number(digits(field.value)) : field.value.trim()]));
  const dirty = () => JSON.stringify(values()) !== start;
  const say = (text, saved = false) => {
    status.textContent = text;
    status.classList.toggle('is-saved', saved);
  };
  const preview = () => {
    const now = values();
    for (const [spot, empty] of shown) {
      const value = now[spot.dataset.show];
      if (typeof value === 'boolean') spot.hidden = !value;
      else {
        spot.textContent = value ? (typeof value === 'number' ? `Rp\u00a0${group(String(value))}` : value) : empty;
        spot.classList.toggle('is-empty', !value);
      }
    }
    // Every category has its own plate.
    const kind = root.elements.kategori?.selectedIndex ?? 0;
    const looks = [['var(--brand)', '#8a5a2b'], ['#f4c65a', '#c98324'], ['#e8806a', '#7a3b2e'], ['#8ccbd9', '#a8652f'], ['#b6cf8a', '#d59a3a']];
    if (kind) plate?.style.setProperty('--plate', looks[kind % looks.length][0]);
    else plate?.style.removeProperty('--plate');
    plate?.style.setProperty('--food', looks[kind % looks.length][1]);
  };
  const complain = (field, on) => {
    const spot = field.closest('[data-front]') ?? field;
    const wrong = on && field.required && !field.value.trim();
    let note = spot.nextElementSibling;
    if (note?.tagName !== 'EM') note = null;
    if (!wrong) {
      field.removeAttribute('aria-invalid');
      field.removeAttribute('aria-describedby');
      note?.remove();
    } else if (!note) {
      note = Object.assign(document.createElement('em'), { id: `${field.id}-error`, textContent: field.dataset.missing || field.validationMessage });
      spot.after(note);
      field.setAttribute('aria-invalid', true);
      field.setAttribute('aria-describedby', note.id);
    }
    return wrong;
  };

  for (const area of root.querySelectorAll('textarea[maxlength]')) {
    const count = document.createElement('span');
    count.dataset.count = '';
    area.after(count);
    const show = () => (count.textContent = `${area.value.length}/${area.maxLength}`);
    area.addEventListener('input', show);
    root.addEventListener('reset', () => setTimeout(show));
    show();
  }
  root.addEventListener('input', ({ target }) => {
    if (target.name === 'harga') {
      const before = digits(target.value.slice(0, target.selectionStart)).length;
      target.value = group(digits(target.value));
      let at = 0;
      for (let seen = 0; seen < before && at < target.value.length; at++) if (/\d/.test(target.value[at])) seen++;
      target.setSelectionRange(at, at);
    }
    if (target.name === 'nama') plate?.style.setProperty('--spin', `${(spin += 24)}deg`);
    if (target.hasAttribute('aria-invalid')) complain(target, true);
    preview();
    say(dirty() ? words.dirty : '');
  });
  root.addEventListener('focusout', ({ target }) => target.name && target.value && complain(target, true));
  root.addEventListener('reset', () =>
    setTimeout(() => {
      for (const field of fields) complain(field, false);
      preview();
      start = JSON.stringify(values());
      say('');
    }),
  );
  root.addEventListener('submit', async event => {
    event.preventDefault();
    const wrong = fields.filter(field => complain(field, true));
    if (wrong.length) {
      say(words.check(wrong.length));
      return wrong[0].focus();
    }
    // Call until(promise) to wait for your server. A rejected promise keeps the form as it is.
    let wait;
    root.dispatchEvent(new CustomEvent('fms:save', { bubbles: true, detail: { values: values(), until: promise => (wait = promise) } }));
    say(words.saving);
    send.setAttribute('aria-disabled', true);
    try {
      await wait;
      start = JSON.stringify(values());
      say(words.saved, true);
    } catch {
      say(words.failed);
    }
    send.removeAttribute('aria-disabled');
  });
  // With data-guard, leaving the page with unsaved changes asks first.
  addEventListener('beforeunload', event => root.isConnected && 'guard' in root.dataset && dirty() && event.preventDefault());
  preview();
  start = JSON.stringify(values());
}
