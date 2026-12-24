for (const root of document.querySelectorAll('.fms-mask')) {
  const value = root.querySelector('input');
  const note = root.querySelector('p');
  const help = note?.textContent;
  const mask = value.dataset.mask; // 0 is a digit, A is a letter, the rest is written for you
  const slots = [...mask].filter(sign => sign === '0' || sign === 'A');
  const least = +value.dataset.min || slots.length;

  /* The native input keeps the bare characters that are sent; the visible one shows the pattern. */
  const text = Object.assign(document.createElement('input'), { type: 'text', id: value.id, autocomplete: value.autocomplete || 'off', inputMode: slots.includes('A') ? 'text' : 'numeric', required: value.required });
  const rest = Object.assign(document.createElement('span'), { ariaHidden: true });
  const wrap = Object.assign(document.createElement('div'), { className: 'fms-mask-text' });
  const count = document.createElement('output');
  const box = Object.assign(document.createElement('div'), { className: 'fms-mask-box' });
  value.type = 'hidden';
  value.removeAttribute('id');
  value.after(box);
  wrap.append(rest, text);
  box.append(wrap, count);
  box.insertAdjacentHTML('beforeend', '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5" pathLength="1"/></svg>');
  if (note) {
    note.id ||= `${text.id}-note`;
    text.setAttribute('aria-describedby', note.id);
  }

  const bare = typed => {
    const out = [];
    for (const sign of typed.toUpperCase()) {
      const slot = slots[out.length];
      if (slot && (slot === '0' ? /\d/ : /[A-Z]/).test(sign)) out.push(sign);
    }
    return out.join('');
  };
  const dress = raw => {
    let out = '';
    let i = 0;
    for (const sign of mask) {
      if (i >= raw.length) break;
      out += sign === '0' || sign === 'A' ? raw[i++] : sign;
    }
    return out;
  };
  const say = error => {
    box.classList.toggle('is-error', error);
    text.setAttribute('aria-invalid', error);
    if (!note) return;
    note.classList.toggle('is-error', error);
    note.textContent = error ? note.dataset.error : help;
  };
  const set = (typed, caretTail = 0) => {
    const raw = bare(typed);
    const shown = dress(raw);
    text.value = shown;
    value.value = raw;
    const typedPart = document.createElement('i');
    typedPart.textContent = shown;
    rest.replaceChildren(typedPart, mask.slice(shown.length));
    count.textContent = raw.length ? `${raw.length}/${least}` : '';
    const full = raw.length >= least;
    box.classList.toggle('is-full', full);
    text.setCustomValidity(raw && !full ? note?.dataset.error || mask : '');
    if (full || !raw) say(false);
    // Keep the caret next to the same character while the spaces move around it.
    let caret = shown.length;
    for (let seen = 0; caret > 0 && seen < caretTail; caret--) if (/[\dA-Z]/.test(shown[caret - 1])) seen++;
    return caret;
  };

  text.addEventListener('input', () => {
    const caret = set(text.value, bare(text.value.slice(text.selectionEnd)).length);
    text.setSelectionRange(caret, caret);
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: { value: value.value, complete: value.value.length >= least } }));
  });
  text.addEventListener('blur', () => say(value.value.length > 0 && value.value.length < least));
  set(value.value);
}
