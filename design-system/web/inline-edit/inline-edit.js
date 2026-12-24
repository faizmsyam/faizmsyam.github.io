for (const root of document.querySelectorAll('.fms-inline')) {
  const input = root.querySelector('input');
  const title = root.querySelector('span');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { edit: `Edit ${title.textContent}`, save: 'Save', undo: 'Cancel', need: 'This cannot be empty.', fail: 'Not saved. Try again.' } : { edit: `Ubah ${title.textContent}`, save: 'Simpan', undo: 'Batal', need: 'Bagian ini tidak boleh kosong.', fail: 'Belum tersimpan. Coba lagi.' };
  const icon = path => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${path}"/></svg>`;
  const tools = Object.assign(document.createElement('div'), {
    className: 'fms-inline-do',
    innerHTML: `<button type="button" data-do="edit" aria-label="${words.edit}">${icon('M4.5 19.5l1-4L16 5l3 3L8.500 18.500zM14 7l3 3')}</button><button type="button" data-do="undo" aria-label="${words.undo}">${icon('M6.500 6.500l11 11M17.500 6.500l-11 11')}</button><button type="button" data-do="save" aria-label="${words.save}">${icon('m5 12.500 4.500 4.500L19 7.500')}</button>`.replace(/\.500/g, '.5'),
  });
  const note = Object.assign(document.createElement('p'), { role: 'alert' });
  const pencil = tools.firstElementChild;
  let saved = input.value;

  input.setAttribute('aria-label', title.textContent);
  input.readOnly = true;
  input.after(tools);
  root.append(note);

  const edit = on => {
    root.classList.toggle('is-editing', on);
    root.classList.remove('is-failed', 'is-done');
    input.readOnly = !on;
    note.textContent = '';
    if (on) {
      input.focus();
      input.setSelectionRange(input.value.length, input.value.length);
    } else if (root.contains(root.getRootNode().activeElement)) pencil.focus({ preventScroll: true });
  };
  const undo = () => {
    input.value = saved;
    edit(false);
  };
  const save = async () => {
    const value = input.value.trim();
    if (value === saved) return undo();
    if (!value && input.required) return (note.textContent = words.need), root.classList.add('is-failed');
    /* Call event.detail.until(promise) to save on a server; the row waits for it. */
    const waits = [];
    root.dispatchEvent(new CustomEvent('fms:save', { bubbles: true, detail: { name: input.name, value, until: promise => waits.push(promise) } }));
    root.classList.add('is-saving');
    input.readOnly = true;
    try {
      await Promise.all(waits);
      saved = input.value = value;
      edit(false);
      root.classList.add('is-done');
      pencil.innerHTML = icon('m5 12.5 4.5 4.5L19 7.5');
      setTimeout(() => {
        root.classList.remove('is-done');
        pencil.innerHTML = icon('M4.5 19.5l1-4L16 5l3 3L8.5 18.5zM14 7l3 3');
      }, 1400);
    } catch {
      input.readOnly = false;
      root.classList.add('is-failed');
      note.textContent = words.fail;
      input.focus();
    }
    root.classList.remove('is-saving');
  };

  input.addEventListener('click', () => input.readOnly && !root.classList.contains('is-saving') && edit(true));
  input.addEventListener('keydown', event => {
    if (input.readOnly && (event.key === 'Enter' || event.key === 'F2')) {
      event.preventDefault();
      return edit(true);
    }
    if (input.readOnly) return;
    if (event.key === 'Enter') {
      event.preventDefault();
      save();
    }
    if (event.key === 'Escape') {
      event.stopPropagation();
      undo();
    }
  });
  tools.addEventListener('click', event => {
    const what = event.target.closest('button')?.dataset.do;
    if (what === 'edit') edit(true);
    if (what === 'undo') undo();
    if (what === 'save') save();
  });
}
