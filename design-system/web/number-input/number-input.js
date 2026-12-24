for (const root of document.querySelectorAll('.fms-number')) {
  const value = root.querySelector('input');
  const label = root.querySelector('label');
  const lang = root.closest('[lang]')?.lang || 'id';
  const english = lang.startsWith('en');
  const min = value.min === '' ? -Infinity : +value.min;
  const max = value.max === '' ? Infinity : +value.max;
  const step = +value.step || 1;
  const decimals = (value.step.split('.')[1] ?? '').length;
  const format = new Intl.NumberFormat(lang, { maximumFractionDigits: decimals });
  const [group, point] = english ? [',', '.'] : ['.', ','];
  const show = n => (Number.isNaN(n) ? '' : format.format(n));
  const read = text => (text.trim() ? +text.replaceAll(group, '').replaceAll(' ', '').replace(point, '.') : NaN);
  let now = value.value === '' ? NaN : +value.value;
  let timer;

  /* The native input keeps the plain number that is sent; the visible one shows 1.250,5. */
  const text = Object.assign(document.createElement('input'), { type: 'text', id: value.id, inputMode: decimals ? 'decimal' : 'numeric', autocomplete: 'off', required: value.required, disabled: value.disabled, value: show(now), role: 'spinbutton' });
  const box = Object.assign(document.createElement('div'), { className: 'fms-number-box' });
  const steps = Object.assign(document.createElement('div'), { className: 'fms-number-steps', innerHTML: `<button type="button" tabindex="-1" aria-label="${english ? 'Increase' : 'Tambah'}"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 15 6-6 6 6"/></svg></button><button type="button" tabindex="-1" aria-label="${english ? 'Decrease' : 'Kurangi'}"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg></button>` });
  value.type = 'hidden';
  value.removeAttribute('id');
  value.after(box);
  box.append(text);
  if (root.dataset.unit) box.append(Object.assign(document.createElement('span'), { textContent: root.dataset.unit, ariaHidden: true }));
  box.append(steps);

  const paint = () => {
    text.setAttribute('aria-valuenow', Number.isNaN(now) ? '' : now);
    text.setAttribute('aria-valuetext', `${show(now)} ${root.dataset.unit ?? ''}`.trim());
    steps.firstElementChild.setAttribute('aria-disabled', now >= max);
    steps.lastElementChild.setAttribute('aria-disabled', now <= min);
  };
  const set = (n, typing) => {
    const next = Number.isNaN(n) ? n : Math.min(max, Math.max(min, +n.toFixed(10)));
    if (!Object.is(n, next) && !Number.isNaN(n) && !typing) {
      box.classList.remove('is-stuck');
      void box.offsetWidth;
      box.classList.add('is-stuck');
    }
    if (!typing) text.value = show(next);
    if (Object.is(next, now)) return;
    now = next;
    value.value = Number.isNaN(now) ? '' : now;
    paint();
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: now }));
  };
  const nudge = times => set((Number.isNaN(now) ? Math.max(0, min) : now) + step * times);

  text.addEventListener('input', () => {
    // Keep the caret next to the same digit while the separators move around it.
    const tail = text.value.slice(text.selectionEnd).replaceAll(group, '').length;
    const [whole, rest] = text.value.replace(/[^\d,.-]/g, '').replaceAll(group, '').split(point);
    const neat = whole.replace(/\B(?=(\d{3})+(?!\d))/g, group) + (rest === undefined || !decimals ? '' : point + rest.slice(0, decimals));
    text.value = neat;
    let caret = neat.length;
    for (let seen = 0; caret > 0 && seen < tail; caret--) if (neat[caret - 1] !== group) seen++;
    text.setSelectionRange(caret, caret);
    set(read(neat), true);
  });
  text.addEventListener('change', () => set(read(text.value)));
  text.addEventListener('keydown', event => {
    const dir = { ArrowUp: 1, ArrowDown: -1, PageUp: 10, PageDown: -10 }[event.key];
    if (!dir) return;
    event.preventDefault();
    nudge(dir * (event.shiftKey ? 10 : 1));
  });
  for (const [button, dir] of [[steps.firstElementChild, 1], [steps.lastElementChild, -1]]) {
    // Hold to repeat, a little faster every time.
    const repeat = wait => {
      timer = setTimeout(() => {
        nudge(dir);
        repeat(Math.max(50, wait * 0.85));
      }, wait);
    };
    button.addEventListener('pointerdown', event => {
      event.preventDefault();
      nudge(dir);
      repeat(400);
    });
    for (const type of ['pointerup', 'pointerleave', 'pointercancel']) button.addEventListener(type, () => clearTimeout(timer));
    button.addEventListener('click', event => event.detail || nudge(dir)); // screen readers click without a pointer
  }
  /* Dragging the label sideways changes the number, 6 pixels per step. */
  label?.addEventListener('pointerdown', event => {
    const from = event.clientX;
    const start = Number.isNaN(now) ? 0 : now;
    label.setPointerCapture(event.pointerId);
    const move = drag => set(Math.min(max, Math.max(min, start + Math.round((drag.clientX - from) / 6) * step)));
    label.addEventListener('pointermove', move);
    label.addEventListener('lostpointercapture', () => label.removeEventListener('pointermove', move), { once: true });
  });
  paint();
}
