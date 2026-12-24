const LIMIT = 5 * 1024 * 1024;
const size = bytes => (bytes < 1048576 ? `${Math.ceil(bytes / 1024)} KB` : `${(bytes / 1048576).toFixed(1).replace('.', ',')} MB`);

for (const box of document.querySelectorAll('.fms-upload')) {
  const input = box.querySelector('input');
  const list = box.querySelector('ul');

  const add = file => {
    const row = document.createElement('li');
    const name = Object.assign(document.createElement('b'), { textContent: file.name });
    const note = Object.assign(document.createElement('small'), { textContent: `${size(file.size)}, mengunggah` });
    const remove = Object.assign(document.createElement('button'), { type: 'button', innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18" /></svg>' });
    remove.setAttribute('aria-label', `Hapus ${file.name}`);
    remove.addEventListener('click', () => row.remove());
    row.append(name, note, remove);
    list.append(row);

    if (file.size > LIMIT) {
      row.classList.add('is-bad');
      note.textContent = `${size(file.size)}, lebih dari 5 MB. Kecilkan dulu.`;
      return;
    }
    const progress = value => {
      row.style.setProperty('--p', value);
      if (value < 1) return;
      row.classList.add('is-done');
      note.textContent = `${size(file.size)}, selesai`;
    };
    // Real upload: listen to fms:file and call event.detail.progress(0..1).
    const taken = !box.dispatchEvent(new CustomEvent('fms:file', { bubbles: true, cancelable: true, detail: { file, progress } }));
    if (taken) return;
    let p = 0;
    const demo = setInterval(() => {
      p = Math.min(1, p + 0.08 + Math.random() * 0.14);
      progress(p);
      if (p === 1) clearInterval(demo);
    }, 160);
  };

  input.addEventListener('change', () => {
    [...input.files].forEach(add);
    input.value = '';
  });
  for (const type of ['dragenter', 'dragover', 'dragleave', 'drop']) {
    box.addEventListener(type, event => {
      event.preventDefault();
      box.classList.toggle('is-over', type === 'dragenter' || type === 'dragover');
      if (type === 'drop') [...event.dataTransfer.files].forEach(add);
    });
  }
}
