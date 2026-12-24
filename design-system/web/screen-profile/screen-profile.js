for (const root of document.querySelectorAll('.fms-me')) {
  const form = root.querySelector('form');
  const cover = root.querySelector('.fms-me-cover');
  const face = root.querySelector('.fms-me-face');
  const [save, duty] = [form.querySelector('[type="submit"]'), form.querySelector('[data-duty]')];
  const texts = [...form.querySelectorAll('[data-field]')];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { edit: 'Edit profile', save: 'Save', cancel: 'Cancel', busy: 'Saving…', need: name => `${name} is required`, fail: 'Not saved yet. Try again.', on: 'On duty', off: 'On a break', change: 'press to change', from: 'Back on duty', to: 'Took a break' }
    : { edit: 'Ubah profil', save: 'Simpan', cancel: 'Batal', busy: 'Menyimpan…', need: name => `${name} wajib diisi`, fail: 'Belum tersimpan. Coba lagi.', on: 'Sedang bertugas', off: 'Istirahat', change: 'tekan untuk mengganti', from: 'Kembali bertugas', to: 'Mulai istirahat' };
  const send = (name, detail) => root.dispatchEvent(new CustomEvent(name, { bubbles: true, detail }));
  const initials = name => name.trim().split(/\s+/).map(word => word[0]).slice(0, 2).join('').toUpperCase();

  /* The photo and the cover shrink with the first bit of scrolling. */
  const fold = () => root.style.setProperty('--at', Math.min(1, Math.max(0, root.scrollTop / 74)).toFixed(3));
  root.addEventListener('scroll', fold, { passive: true });
  const title = () => (cover.dataset.name = texts[0].textContent);
  title();

  /* Edit in place. Nothing is kept until the server says yes. */
  let inputs = [];
  const cancel = Object.assign(document.createElement('button'), { type: 'button', textContent: words.cancel });
  const alert = document.createElement('p');
  alert.setAttribute('role', 'alert');
  const edit = on => {
    alert.remove();
    for (const input of inputs) input.remove();
    inputs = !on ? [] : texts.map(text => {
      const input = Object.assign(document.createElement('input'), { name: text.dataset.field, value: text.textContent, autocomplete: 'off' });
      input.setAttribute('aria-label', text.dataset.label);
      input.addEventListener('input', () => input.removeAttribute('aria-invalid'));
      text.after(input);
      return input;
    });
    for (const text of texts) text.hidden = on;
    save.textContent = on ? words.save : words.edit;
    if (duty) duty.hidden = on;
    if (on) {
      save.after(cancel);
      inputs[0].focus();
    } else cancel.remove();
  };
  cancel.addEventListener('click', () => {
    edit(false);
    save.focus();
  });
  form.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !inputs.length || save.ariaBusy) return;
    event.stopPropagation();
    cancel.click();
  });
  form.addEventListener('submit', async event => {
    event.preventDefault();
    if (save.ariaBusy) return;
    if (!inputs.length) return edit(true);
    const empty = inputs.filter(input => !input.value.trim());
    for (const input of empty) {
      input.value = '';
      input.placeholder = words.need(input.getAttribute('aria-label'));
      input.setAttribute('aria-invalid', true);
    }
    if (empty.length) return empty[0].focus();
    let wait;
    const detail = Object.fromEntries(inputs.map(input => [input.name, input.value.trim()]));
    send('fms:save', { ...detail, until: promise => (wait = promise) });
    alert.remove();
    save.ariaBusy = true;
    save.textContent = wait ? words.busy : words.save;
    try {
      await wait;
      texts.forEach((text, i) => (text.textContent = inputs[i].value.trim()));
      title();
      const letters = face.querySelector('span');
      if (letters) letters.textContent = initials(texts[0].textContent);
      edit(false);
      save.focus();
    } catch {
      alert.textContent = words.fail;
      inputs.at(-1).after(alert);
      save.textContent = words.save;
    }
    save.ariaBusy = null;
  });

  /* A new photo shows at once; the file itself goes out with the event. */
  let shown = null;
  face.querySelector('input').addEventListener('change', ({ target }) => {
    const [file] = target.files;
    if (!file) return;
    if (shown) URL.revokeObjectURL(shown);
    shown = URL.createObjectURL(file);
    let photo = face.querySelector('img');
    if (!photo) {
      photo = Object.assign(document.createElement('img'), { alt: '' });
      face.querySelector('span')?.replaceWith(photo);
    }
    photo.src = shown;
    send('fms:photo', file);
  });

  if (duty) {
    const light = document.createElement('i');
    light.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 10h12v5a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5zM16 11h1.5a2.5 2.5 0 0 1 0 5H16"/><path d="M8 6.5V4M12 6.5V4"/></svg>';
    face.append(light);
    const say = () => {
      const rest = root.classList.contains('is-break');
      duty.textContent = rest ? words.off : words.on;
      duty.setAttribute('aria-label', `${duty.textContent}, ${words.change}`);
    };
    say();
    duty.addEventListener('click', () => {
      const rest = root.classList.toggle('is-break');
      root.classList.remove('is-ping');
      void root.offsetWidth;
      root.classList.add('is-ping');
      say();
      /* What just happened also lands in the list of today. */
      const line = document.createElement('li');
      line.className = 'is-new';
      line.append(
        Object.assign(document.createElement('b'), { textContent: rest ? words.to : words.from }),
        Object.assign(document.createElement('time'), { textContent: new Date().toLocaleTimeString(english ? 'en-GB' : 'id', { hour: '2-digit', minute: '2-digit' }) }),
      );
      root.querySelector('[role="tabpanel"] ul')?.prepend(line);
      send('fms:duty', !rest);
    });
  }

  const tabs = [...root.querySelectorAll('[role="tab"]')];
  const panels = [...root.querySelectorAll('[role="tabpanel"]')];
  const id = `fms-me-${Math.random().toString(36).slice(2, 8)}`;
  const pick = (at, moved) => {
    const before = tabs.findIndex(tab => tab.ariaSelected === 'true');
    tabs.forEach((tab, i) => {
      tab.setAttribute('aria-selected', i === at);
      tab.tabIndex = i === at ? 0 : -1;
      panels[i].hidden = i !== at;
      panels[i].classList.toggle('is-new', !!moved && i === at);
    });
    if (!moved) return;
    panels[at].style.setProperty('--from', at < before ? -1 : 1);
    tabs[at].focus({ preventScroll: true });
  };
  tabs.forEach((tab, i) => {
    tab.id = `${id}-tab-${i}`;
    panels[i].id = `${id}-${i}`;
    panels[i].tabIndex = 0;
    tab.setAttribute('aria-controls', panels[i].id);
    panels[i].setAttribute('aria-labelledby', tab.id);
    tab.addEventListener('click', () => pick(i, true));
    tab.addEventListener('keydown', event => {
      const to = { ArrowRight: i + 1, ArrowLeft: i - 1, Home: 0, End: tabs.length - 1 }[event.key];
      if (to === undefined) return;
      event.preventDefault();
      pick((to + tabs.length) % tabs.length, true);
    });
  });
  pick(0);
}
