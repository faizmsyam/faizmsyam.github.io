for (const root of document.querySelectorAll('.fms-prefs')) {
  const form = root.querySelector('form');
  const links = [...root.querySelectorAll('nav a')];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { saved: 'Saved', type: name => `Type ${name} to confirm`, cancel: 'Cancel' } : { saved: 'Tersimpan', type: name => `Ketik ${name} untuk melanjutkan`, cancel: 'Batal' };
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const field = name => form.elements[name];

  /* A setting that depends on another one switches off together with it. */
  const tie = () => {
    for (const row of form.querySelectorAll('[data-needs]')) {
      const off = !field(row.dataset.needs).checked;
      row.classList.toggle('is-off', off);
      row.querySelector('input, select').disabled = off;
    }
  };
  /* Every change saves itself, and says so at its own row. */
  form.addEventListener('change', async ({ target }) => {
    if (!target.name) return;
    tie();
    const row = target.closest('label');
    const value = target.type === 'checkbox' ? target.checked : target.type === 'range' ? +target.value : target.value;
    let wait;
    root.dispatchEvent(new CustomEvent('fms:setting', { bubbles: true, detail: { name: target.name, value, until: promise => (wait = promise) } }));
    try {
      await wait;
    } catch {
      if (target.type === 'checkbox') target.checked = !target.checked; // refused: back to how it was
      return tie();
    }
    row.querySelector('output')?.remove();
    const note = Object.assign(document.createElement('output'), { textContent: words.saved });
    row.append(note);
    setTimeout(() => note.remove(), 1800);
  });
  form.addEventListener('submit', event => event.preventDefault());

  /* The menu marks the section being read. */
  const parts = links.map(link => root.querySelector(link.getAttribute('href')));
  let told = -1; // the section somebody asked for, until they scroll themselves
  const mark = () => {
    const top = root.getBoundingClientRect().top + 110;
    const end = root.scrollTop + root.clientHeight >= root.scrollHeight - 4;
    let at = parts.findLastIndex(part => part.getBoundingClientRect().top <= top);
    if (end && root.scrollTop > 0) at = parts.length - 1;
    if (told >= 0) at = told;
    links.forEach((link, i) => (i === Math.max(0, at) ? link.setAttribute('aria-current', true) : link.removeAttribute('aria-current')));
  };
  for (const kind of ['wheel', 'touchmove', 'keydown']) root.addEventListener(kind, () => (told = -1), { passive: true });
  root.addEventListener('scroll', mark, { passive: true });
  links.forEach((link, i) =>
    link.addEventListener('click', event => {
      event.preventDefault();
      told = i;
      mark();
      parts[i].scrollIntoView({ behavior: calm.matches ? 'auto' : 'smooth', block: 'start' });
      parts[i].querySelector('input, select, button')?.focus({ preventScroll: true });
    }),
  );

  /* Deleting asks for the name, typed out. */
  for (const button of root.querySelectorAll('[data-word]')) {
    const box = button.parentElement;
    const label = button.textContent;
    let input = null;
    const close = () => {
      input?.remove();
      input = null;
      box.querySelector('[data-cancel]')?.remove();
      button.disabled = false;
      button.classList.remove('is-ready');
      button.textContent = label;
      button.focus();
    };
    button.addEventListener('click', () => {
      if (input) {
        root.dispatchEvent(new CustomEvent('fms:delete', { bubbles: true }));
        return close();
      }
      input = Object.assign(document.createElement('input'), { placeholder: words.type(button.dataset.word), autocomplete: 'off' });
      input.setAttribute('aria-label', input.placeholder);
      const cancel = Object.assign(document.createElement('button'), { type: 'button', textContent: words.cancel });
      cancel.dataset.cancel = '';
      cancel.addEventListener('click', close);
      button.before(input, cancel);
      button.disabled = true;
      input.addEventListener('input', () => {
        const right = input.value.trim() === button.dataset.word;
        button.disabled = !right;
        button.classList.toggle('is-ready', right);
      });
      input.addEventListener('keydown', event => event.key === 'Escape' && close());
      input.focus();
    });
  }
  tie();
  mark();
}
