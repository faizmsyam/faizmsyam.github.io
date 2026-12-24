for (const root of document.querySelectorAll('.fms-time')) {
  const value = root.querySelector('input[type="time"]');
  const label = root.querySelector('label');
  const note = root.querySelector('p');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { open: 'Open time list', hour: 'Hour', minute: 'Minute', bad: 'Time not recognized. Example: 14:30.', out: (a, b) => `Choose a time from ${a} to ${b}.` } : { open: 'Buka daftar jam', hour: 'Jam', minute: 'Menit', bad: 'Jam tidak dikenali. Contoh: 14.30.', out: (a, b) => `Pilih jam dari ${a} sampai ${b}.` };
  const help = note?.textContent;
  const read = text => (text ? +text.slice(0, 2) * 60 + +text.slice(3, 5) : null); // minutes since midnight
  const two = n => String(n).padStart(2, '0');
  const show = at => `${two(Math.floor(at / 60))}${english ? ':' : '.'}${two(at % 60)}`;
  const min = read(value.min) ?? 0;
  const max = read(value.max) ?? 1439;
  const step = Math.max(1, Math.round((+value.step || 300) / 60));
  let picked = read(value.value);

  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  /* The native input stays as the value that is sent; this text field is what people use. */
  const text = make('input', { type: 'text', id: value.id, inputMode: 'numeric', autocomplete: 'off', placeholder: english ? '14:30' : '14.30', required: value.required, disabled: value.disabled });
  const opener = make('button', { type: 'button', ariaLabel: words.open, innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="8.5"/><path class="fms-time-hand" d="M12 12V7.6"/><path class="fms-time-hand" d="M12 12V6"/></svg>' });
  opener.setAttribute('aria-expanded', false);
  const hands = opener.querySelectorAll('.fms-time-hand');
  const list = (name, items) => make('div', { role: 'listbox', ariaLabel: name, tabIndex: 0 }, ...items.map(n => Object.assign(make('div', { role: 'option', textContent: two(n) }), { value: n })));
  const hours = list(words.hour, Array.from({ length: 24 }, (_, h) => h).filter(h => h * 60 + 59 >= min && h * 60 <= max));
  const minutes = list(words.minute, Array.from({ length: Math.ceil(60 / step) }, (_, i) => i * step));
  const panel = make('div', { className: 'fms-time-pop' }, hours, minutes);
  const box = make('div', { className: 'fms-time-box' }, text, opener, panel);
  value.type = 'hidden';
  value.removeAttribute('id');
  value.after(box);
  label?.setAttribute('for', text.id);

  const say = message => {
    box.classList.toggle('is-error', !!message);
    text.setCustomValidity(message);
    text.setAttribute('aria-invalid', !!message);
    if (!note) return;
    note.classList.toggle('is-error', !!message);
    note.textContent = message || help;
  };
  const paint = () => {
    const at = picked ?? min;
    const [h, m] = [Math.floor(at / 60), at % 60];
    hands[0].style.rotate = `${h * 30 + m / 2}deg`;
    hands[1].style.rotate = `${m * 6}deg`;
    for (const item of hours.children) item.setAttribute('aria-selected', picked !== null && item.value === h);
    for (const item of minutes.children) {
      item.setAttribute('aria-selected', picked !== null && item.value === m);
      item.setAttribute('aria-disabled', h * 60 + item.value < min || h * 60 + item.value > max);
    }
  };
  const set = (at, quiet) => {
    picked = at;
    value.value = at === null ? '' : `${two(Math.floor(at / 60))}:${two(at % 60)}`;
    text.value = at === null ? '' : show(at);
    say('');
    paint();
    if (quiet) return;
    value.dispatchEvent(new Event('change', { bubbles: true }));
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value.value }));
  };
  const centre = smooth => {
    for (const box of [hours, minutes]) {
      const item = box.querySelector('[aria-selected="true"]');
      if (item) box.scrollTo({ top: item.offsetTop - (box.clientHeight - item.offsetHeight) / 2, behavior: smooth ? 'smooth' : 'instant' });
    }
  };
  const toggle = open => {
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    if (!open) return;
    const at = box.getBoundingClientRect();
    root.classList.toggle('is-up', innerHeight - at.bottom < panel.offsetHeight + 12 && at.top > panel.offsetHeight);
    centre();
  };
  /* Reads 14.30, 14:30, 1430, 9, 2 pm. */
  const accept = () => {
    const t = text.value.trim().toLowerCase();
    if (!t) return picked !== null && set(null);
    const [, a, b = 0, half] = t.match(/^(\d{1,2})(?:[.:]?(\d{2}))?\s*(am|pm)?$/) ?? [];
    const at = a === undefined ? NaN : ((+a % (half ? 12 : 24)) + (half === 'pm' ? 12 : 0)) * 60 + +b;
    if (!(at < 1440) || b > 59 || a > 24) return say(words.bad);
    if (at < min || at > max) return say(words.out(show(min), show(max)));
    if (at !== picked) set(at);
    else text.value = show(at);
  };
  const choose = (h, m) => {
    let at = h * 60 + m;
    if (at > max) at = max - ((max - h * 60) % step);
    if (at < min) at = min;
    set(at);
    centre(true);
  };

  text.addEventListener('change', accept);
  text.addEventListener('keydown', event => {
    // The first Enter reads a new time; only the next one sends the form.
    if (event.key === 'Enter' && text.value !== (picked === null ? '' : show(picked))) {
      event.preventDefault();
      accept();
    }
    const dir = { ArrowUp: 1, ArrowDown: -1 }[event.key];
    if (!dir) return;
    event.preventDefault();
    accept();
    const from = picked ?? min - dir * step;
    set(Math.min(max, Math.max(min, from + dir * step)));
  });
  opener.addEventListener('click', () => {
    const open = !root.classList.contains('is-open');
    toggle(open);
    if (open) hours.focus({ preventScroll: true });
  });
  hours.addEventListener('click', event => event.target.role === 'option' && choose(event.target.value, (picked ?? 0) % 60));
  minutes.addEventListener('click', event => {
    if (event.target.role !== 'option') return;
    choose(Math.floor((picked ?? min) / 60), event.target.value);
    toggle(false);
    text.focus({ preventScroll: true });
  });
  for (const part of [hours, minutes])
    part.addEventListener('keydown', event => {
      const dir = { ArrowDown: 1, ArrowUp: -1 }[event.key];
      if (event.key === 'Enter') {
        toggle(false);
        return text.focus({ preventScroll: true });
      }
      if (!dir) return;
      event.preventDefault();
      const size = part === hours ? 60 : step;
      const at = (picked ?? min) + dir * size;
      if (at >= min && at <= max) set(at);
      centre(true);
    });
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    event.stopPropagation();
    toggle(false);
    text.focus({ preventScroll: true });
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  set(picked, true);
}
