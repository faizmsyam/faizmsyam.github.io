for (const root of document.querySelectorAll('.fms-color')) {
  const value = root.querySelector('input[type="color"]');
  const label = root.querySelector('label');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { area: 'Saturation and brightness', hue: 'Hue', hex: 'Hex code', drop: 'Pick from the screen', say: (s, v) => `saturation ${s} percent, brightness ${v} percent` } : { area: 'Kepekatan dan kecerahan', hue: 'Rona', hex: 'Kode hex', drop: 'Ambil dari layar', say: (s, v) => `kepekatan ${s} persen, kecerahan ${v} persen` };
  const swatches = (root.dataset.swatches ?? '').split(/[\s,]+/).filter(Boolean);
  let [h, s, v] = [0, 0, 0]; // hue 0-360, saturation and value 0-1

  const toHex = () => {
    const f = n => {
      const k = (n + h / 60) % 6;
      return v - v * s * Math.max(0, Math.min(k, 4 - k, 1));
    };
    return `#${[f(5), f(3), f(1)].map(n => Math.round(n * 255).toString(16).padStart(2, '0')).join('')}`;
  };
  const fromHex = hex => {
    const [r, g, b] = [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16) / 255);
    const top = Math.max(r, g, b);
    const span = top - Math.min(r, g, b);
    if (span) h = (60 * (top === r ? (g - b) / span : top === g ? 2 + (b - r) / span : 4 + (r - g) / span) + 360) % 360;
    s = top && span / top;
    v = top;
  };
  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const code = make('code');
  const opener = make('button', { type: 'button', id: value.id }, make('span', { className: 'fms-color-chip' }), code);
  opener.setAttribute('aria-haspopup', 'dialog');
  opener.setAttribute('aria-expanded', false);
  const area = make('div', { className: 'fms-color-area', role: 'slider', tabIndex: 0, ariaLabel: words.area }, make('i'));
  const hue = make('input', { type: 'range', className: 'fms-color-hue', min: 0, max: 360, ariaLabel: words.hue });
  const hex = make('input', { type: 'text', maxLength: 7, spellcheck: false, autocomplete: 'off', ariaLabel: words.hex });
  const row = make('div', { className: 'fms-color-row' }, hex);
  const presets = make('div', { className: 'fms-color-swatches' }, ...swatches.map(color => {
    const button = make('button', { type: 'button', ariaLabel: color, value: color.toLowerCase() });
    button.style.setProperty('--c', color);
    return button;
  }));
  const panel = make('div', { className: 'fms-color-pop', role: 'dialog', ariaLabel: label?.textContent, tabIndex: -1 }, area, hue, row);
  if (swatches.length) panel.append(presets);
  const box = make('div', { className: 'fms-color-box' }, opener, panel);
  value.type = 'hidden';
  value.removeAttribute('id');
  value.after(box);
  if (label) {
    label.id ||= `${opener.id}-label`;
    code.id = `${opener.id}-value`;
    opener.setAttribute('aria-labelledby', `${label.id} ${code.id}`);
  }

  const paint = quiet => {
    const now = toHex();
    for (const [name, part] of [['now', now], ['hue', h], ['sx', s], ['sy', v]]) box.style.setProperty(`--${name}`, part);
    code.textContent = now;
    hue.value = h;
    hue.setAttribute('aria-valuetext', `${Math.round(h)}°`);
    area.setAttribute('aria-valuenow', Math.round(s * 100));
    area.setAttribute('aria-valuetext', words.say(Math.round(s * 100), Math.round(v * 100)));
    if (hex !== hex.getRootNode().activeElement) hex.value = now;
    hex.setAttribute('aria-invalid', false);
    for (const button of presets.children) button.setAttribute('aria-pressed', button.value === now);
    value.value = now;
    if (!quiet) root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: now }));
  };
  const toggle = open => {
    root.classList.toggle('is-open', open);
    opener.setAttribute('aria-expanded', open);
    if (!open) return;
    const at = box.getBoundingClientRect();
    root.classList.toggle('is-up', innerHeight - at.bottom < panel.offsetHeight + 12 && at.top > panel.offsetHeight);
  };
  const drag = event => {
    const at = area.getBoundingClientRect();
    s = Math.min(1, Math.max(0, (event.clientX - at.left) / at.width));
    v = 1 - Math.min(1, Math.max(0, (event.clientY - at.top) / at.height));
    paint();
  };

  opener.addEventListener('click', () => {
    toggle(!root.classList.contains('is-open'));
    if (root.classList.contains('is-open')) area.focus({ preventScroll: true });
  });
  area.addEventListener('pointerdown', event => {
    area.setPointerCapture(event.pointerId);
    drag(event);
    area.addEventListener('pointermove', drag);
    area.addEventListener('lostpointercapture', () => area.removeEventListener('pointermove', drag), { once: true });
  });
  area.addEventListener('keydown', event => {
    const move = { ArrowRight: [1, 0], ArrowLeft: [-1, 0], ArrowUp: [0, 1], ArrowDown: [0, -1] }[event.key];
    if (!move) return;
    event.preventDefault();
    const size = event.shiftKey ? 0.1 : 0.01;
    s = Math.min(1, Math.max(0, s + move[0] * size));
    v = Math.min(1, Math.max(0, v + move[1] * size));
    paint();
  });
  hue.addEventListener('input', () => {
    h = +hue.value;
    paint();
  });
  const take = text => {
    const full = text.trim().replace(/^#?([\da-f])([\da-f])([\da-f])$/i, '#$1$1$2$2$3$3').replace(/^(?!#)/, '#').toLowerCase();
    if (!/^#[\da-f]{6}$/.test(full)) return hex.setAttribute('aria-invalid', true);
    fromHex(full);
    paint();
  };
  hex.addEventListener('input', () => take(hex.value));
  hex.addEventListener('blur', () => paint(true));
  presets.addEventListener('click', event => event.target.value && take(event.target.value));
  if (window.EyeDropper) {
    const drop = make('button', { type: 'button', ariaLabel: words.drop, innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m13 7 4 4M4.5 19.5l1-4L14 7l3 3-8.5 8.5zM15 6l1.6-1.6a2 2 0 0 1 3 3L18 9"/></svg>' });
    drop.addEventListener('click', () => new EyeDropper().open().then(result => take(result.sRGBHex), () => {}));
    row.append(drop);
  }
  root.addEventListener('keydown', event => {
    if (event.key !== 'Escape' || !root.classList.contains('is-open')) return;
    event.stopPropagation();
    toggle(false);
    opener.focus({ preventScroll: true });
  });
  addEventListener('pointerdown', event => event.composedPath().includes(root) || toggle(false));
  fromHex(value.value);
  paint(true);
}
