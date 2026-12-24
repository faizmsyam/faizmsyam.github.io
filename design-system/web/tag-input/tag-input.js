for (const root of document.querySelectorAll('.fms-tags')) {
  const input = root.querySelector('input');
  const note = root.querySelector('p');
  const help = note?.textContent;
  const { max = Infinity, type } = root.dataset;
  const name = input.name;
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { remove: text => `Remove ${text}`, full: n => `Up to ${n}. Remove one to add another.`, email: text => `"${text}" is not a complete email address.` } : { remove: text => `Hapus ${text}`, full: n => `Paling banyak ${n}. Hapus satu untuk menambah lagi.`, email: text => `"${text}" bukan alamat email yang lengkap.` };
  const box = Object.assign(document.createElement('div'), { className: 'fms-tags-box' });
  const tags = new Map(); // lower-case text -> tag

  const say = text => {
    if (!note) return;
    note.classList.toggle('is-error', !!text);
    note.textContent = text || help;
  };
  const tell = () => root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: [...tags.values()].map(tag => tag.querySelector('input').value) }));
  const remove = key => {
    tags.get(key).remove();
    tags.delete(key);
    say('');
    input.focus();
    tell();
  };
  const add = (text, fresh) => {
    const key = text.toLowerCase();
    const twin = tags.get(key);
    if (twin) {
      // Already there: point at it instead of adding it twice.
      twin.classList.remove('is-twin');
      void twin.offsetWidth;
      twin.classList.add('is-twin');
      return true;
    }
    if (tags.size >= +max) return say(words.full(max));
    if (type === 'email' && !/^\S+@\S+\.\S{2,}$/.test(text)) return say(words.email(text));
    const tag = Object.assign(document.createElement('span'), { textContent: text, className: fresh ? 'is-new' : '' });
    const button = Object.assign(document.createElement('button'), { type: 'button', ariaLabel: words.remove(text), innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6.5 6.5l11 11M17.5 6.5l-11 11"/></svg>' });
    tag.append(button, Object.assign(document.createElement('input'), { type: 'hidden', name, value: text }));
    button.addEventListener('click', () => remove(key));
    tags.set(key, tag);
    input.before(tag);
    say('');
    if (fresh) tell();
    return true;
  };
  const take = (text, fresh = true) => {
    const left = text.split(/[,\n;]/).map(part => part.trim()).filter(Boolean).filter(part => !add(part, fresh));
    input.value = left.join(', '); // what could not be added stays in the field
  };

  input.after(box);
  box.append(input);
  input.removeAttribute('name'); // the hidden inputs carry the values
  take(input.defaultValue, false);
  input.addEventListener('keydown', event => {
    if ((event.key === 'Enter' || event.key === ',') && input.value.trim()) {
      event.preventDefault();
      take(input.value);
    }
    if (event.key === 'Backspace' && !input.value && tags.size) remove([...tags.keys()].at(-1));
  });
  input.addEventListener('input', () => say(''));
  input.addEventListener('paste', event => {
    const text = event.clipboardData.getData('text');
    if (!/[,\n;]/.test(text)) return;
    event.preventDefault();
    take(input.value + text);
  });
  input.addEventListener('blur', () => input.value.trim() && take(input.value));
  box.addEventListener('click', event => event.target === box && input.focus());
}
