for (const form of document.querySelectorAll('.fms-form')) {
  const box = form.querySelector('.fms-form-errors');
  const english = (form.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { title: n => `${n} thing${n > 1 ? 's' : ''} to fix before sending`, optional: '(optional)', left: 'Check this field.' } : { title: n => `${n} hal perlu diperbaiki sebelum dikirim`, optional: '(opsional)', left: 'Periksa kolom ini.' };
  const fields = [...form.querySelectorAll('input[id], textarea[id], select[id]')];
  const label = field => form.querySelector(`label[for="${field.id}"]`);
  let tried = false; // problems only show after the first attempt to send

  for (const field of fields) {
    if (field.required || !label(field)) continue;
    label(field).classList.add('is-optional');
    label(field).dataset.optional = words.optional;
  }
  const check = field => {
    const bad = !field.validity.valid;
    const id = `${field.id}-error`;
    let note = form.querySelector(`#${id}`);
    field.setAttribute('aria-invalid', bad);
    if (!bad) {
      note?.remove();
      field.removeAttribute('aria-describedby');
      return true;
    }
    if (!note) {
      note = Object.assign(document.createElement('small'), { id });
      field.after(note);
      field.setAttribute('aria-describedby', id);
    }
    note.textContent = field.dataset.error || field.validationMessage || words.left;
    return false;
  };
  const list = () => {
    const wrong = fields.filter(field => !field.validity.valid);
    box.hidden = !wrong.length;
    if (!wrong.length) return;
    const title = Object.assign(document.createElement('b'), { textContent: words.title(wrong.length) });
    const items = Object.assign(document.createElement('ul'));
    for (const field of wrong) {
      const link = Object.assign(document.createElement('a'), { href: `#${field.id}`, textContent: field.dataset.error || label(field)?.textContent });
      link.addEventListener('click', event => {
        event.preventDefault();
        field.focus();
      });
      const row = document.createElement('li');
      row.append(link);
      items.append(row);
    }
    box.replaceChildren(title, items);
  };

  form.addEventListener('submit', event => {
    tried = true;
    const good = fields.map(check).every(Boolean);
    list();
    if (!good) {
      event.preventDefault();
      return box.focus();
    }
    /* Call event.detail.wait() to stay on the page and send the data yourself. */
    let wait = !form.getAttribute('action');
    form.dispatchEvent(new CustomEvent('fms:send', { bubbles: true, detail: { data: new FormData(form), wait: () => (wait = true) } }));
    if (wait) event.preventDefault();
  });
  form.addEventListener('input', event => {
    if (!tried || !fields.includes(event.target)) return;
    check(event.target);
    list();
  });
}
