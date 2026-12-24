for (const root of document.querySelectorAll('.fms-signature')) {
  const value = root.querySelector('input[type="hidden"]');
  const title = root.querySelector('span');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { hint: 'Sign here', undo: 'Undo', clear: 'Clear', type: 'Type a name', draw: 'Draw' } : { hint: 'Tanda tangan di sini', undo: 'Urungkan', clear: 'Hapus', type: 'Ketik nama', draw: 'Gambar' };
  const NS = 'http://www.w3.org/2000/svg';
  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const pad = make('div', { className: 'fms-signature-pad', innerHTML: '<svg aria-hidden="true"></svg>' });
  const svg = pad.firstElementChild;
  const name = make('input', { type: 'text', hidden: true, autocomplete: 'name', maxLength: 40 });
  name.setAttribute('aria-labelledby', title.id);
  pad.append(make('p', { textContent: words.hint }), name);
  const [undo, clear, swap] = [words.undo, words.clear, words.type].map(textContent => make('button', { type: 'button', textContent }));
  root.append(pad, make('div', { className: 'fms-signature-row' }, undo, clear, swap));
  let strokes = []; // each stroke is a list of points

  /* A smooth line: every point is a control point, every midpoint is on the curve. */
  const path = points => {
    if (points.length < 3) return `M${points[0]}L${points.at(-1).map(n => n + 0.01)}`;
    let d = `M${points[0]}`;
    for (let i = 1; i < points.length - 1; i++) d += `Q${points[i]} ${(points[i][0] + points[i + 1][0]) / 2},${(points[i][1] + points[i + 1][1]) / 2}`;
    return `${d}L${points.at(-1)}`;
  };
  /* PNG on a transparent background, cut to the signature itself. */
  const picture = () => {
    const canvas = document.createElement('canvas');
    const pen = canvas.getContext('2d');
    if (!name.hidden) {
      if (!name.value.trim()) return '';
      const font = getComputedStyle(name).font;
      pen.font = font;
      [canvas.width, canvas.height] = [(pen.measureText(name.value).width + 40) * 2, 140];
      pen.scale(2, 2);
      Object.assign(pen, { font, fillStyle: '#111', textBaseline: 'middle' });
      pen.fillText(name.value, 20, 35);
      return canvas.toDataURL('image/png');
    }
    if (!strokes.length) return '';
    const all = strokes.flat();
    const [x, y] = [0, 1].map(axis => Math.min(...all.map(point => point[axis])) - 8);
    const [right, bottom] = [0, 1].map(axis => Math.max(...all.map(point => point[axis])) + 8);
    [canvas.width, canvas.height] = [(right - x) * 2, (bottom - y) * 2];
    pen.scale(2, 2);
    pen.translate(-x, -y);
    Object.assign(pen, { strokeStyle: '#111', lineWidth: 2.8, lineCap: 'round', lineJoin: 'round' });
    for (const points of strokes) pen.stroke(new Path2D(path(points)));
    return canvas.toDataURL('image/png');
  };
  const save = () => {
    value.value = picture();
    root.classList.toggle('is-signed', !!value.value);
    undo.disabled = !name.hidden || !strokes.length;
    clear.disabled = !value.value;
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value.value }));
  };

  svg.addEventListener('pointerdown', event => {
    event.preventDefault();
    svg.setPointerCapture(event.pointerId);
    const spot = e => {
      const at = svg.getBoundingClientRect();
      return [e.clientX - at.left, e.clientY - at.top].map(n => Math.round(n * 10) / 10);
    };
    const points = [spot(event)];
    const line = root.ownerDocument.createElementNS(NS, 'path');
    svg.append(line);
    line.setAttribute('d', path(points));
    root.classList.add('is-signed');
    const move = e => {
      for (const step of e.getCoalescedEvents?.() ?? [e]) points.push(spot(step));
      line.setAttribute('d', path(points));
    };
    svg.addEventListener('pointermove', move);
    svg.addEventListener('lostpointercapture', () => {
      svg.removeEventListener('pointermove', move);
      strokes.push(points);
      save();
    }, { once: true });
  });
  undo.addEventListener('click', () => {
    strokes.pop();
    svg.lastElementChild?.remove();
    save();
  });
  clear.addEventListener('click', () => {
    name.value = '';
    strokes = [];
    root.classList.add('is-clearing');
    const wipe = () => {
      root.classList.remove('is-clearing');
      svg.replaceChildren();
    };
    if (matchMedia('(prefers-reduced-motion: reduce)').matches || !name.hidden) wipe();
    else setTimeout(wipe, 300);
    save();
  });
  swap.addEventListener('click', () => {
    name.hidden = !name.hidden;
    svg.style.display = name.hidden ? '' : 'none';
    swap.textContent = name.hidden ? words.type : words.draw;
    save();
    if (!name.hidden) name.focus();
  });
  name.addEventListener('input', save);
  save();
}
