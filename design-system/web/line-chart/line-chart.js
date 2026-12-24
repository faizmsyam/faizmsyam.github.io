for (const root of document.querySelectorAll('.fms-line')) {
  const NS = 'http://www.w3.org/2000/svg';
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const locale = english ? 'en' : 'id';
  const unit = root.dataset.unit ?? '';
  const table = root.querySelector('table');
  const names = [...table.tHead.rows[0].cells].slice(1).map(cell => cell.textContent);
  const rows = [...table.tBodies[0].rows].map(row => ({ name: row.cells[0].textContent, values: [...row.cells].slice(1).map(cell => +cell.textContent) }));
  const full = value => `${unit} ${new Intl.NumberFormat(locale).format(value)}`.trim();
  const short = value => new Intl.NumberFormat(locale, { notation: 'compact', maximumFractionDigits: 1 }).format(value);
  for (const row of table.tBodies[0].rows) for (const cell of [...row.cells].slice(1)) cell.textContent = full(+cell.textContent);

  const draw = (tag, attrs, text) => {
    const el = root.ownerDocument.createElementNS(NS, tag);
    for (const [key, value] of Object.entries(attrs)) el.setAttribute(key, value);
    if (text !== undefined) el.textContent = text;
    return el;
  };
  const make = (tag, className) => Object.assign(document.createElement(tag), { className });
  const key = make('div', 'fms-line-key');
  const plot = make('div', 'fms-line-plot');
  const tip = make('div', 'fms-line-tip');
  const svg = draw('svg', { 'aria-hidden': 'true' });
  Object.assign(plot, { tabIndex: 0, role: 'slider', ariaLabel: root.querySelector('figcaption').textContent });
  plot.setAttribute('aria-valuemin', 0);
  plot.setAttribute('aria-valuemax', rows.length - 1);
  plot.append(svg, tip);
  table.before(key, plot);

  /* Round steps for the axis: 1, 2 or 5 times a power of ten, starting at zero. */
  const top = Math.max(...rows.flatMap(row => row.values));
  const rough = top / 4;
  const power = 10 ** Math.floor(Math.log10(rough));
  const step = [1, 2, 2.5, 5, 10].map(n => n * power).find(n => n >= rough);
  const marks = Array.from({ length: Math.ceil(top / step) + 1 }, (_, i) => i * step);
  const high = marks.at(-1);
  let at = rows.length - 1;
  let points = [];
  let dots = [];
  let rule;

  /* A curve that never swings past its own points (monotone cubic). */
  const curve = list => {
    const slope = list.slice(1).map((p, i) => (p.y - list[i].y) / (p.x - list[i].x));
    const lean = list.map((_, i) => (i === 0 ? slope[0] : i === list.length - 1 ? slope.at(-1) : slope[i - 1] * slope[i] <= 0 ? 0 : (2 * slope[i - 1] * slope[i]) / (slope[i - 1] + slope[i])));
    return list.map((p, i) => {
      if (!i) return `M${p.x} ${p.y}`;
      const q = list[i - 1];
      const third = (p.x - q.x) / 3;
      return `C${q.x + third} ${q.y + lean[i - 1] * third} ${p.x - third} ${p.y - lean[i] * third} ${p.x} ${p.y}`;
    }).join('');
  };
  const read = i => {
    at = i;
    const row = rows[i];
    key.replaceChildren(...names.map((name, s) => {
      const part = make('span');
      part.append(make('i'), name, Object.assign(document.createElement('b'), { textContent: full(row.values[s]) }));
      return part;
    }));
    plot.setAttribute('aria-valuenow', i);
    plot.setAttribute('aria-valuetext', `${row.name}, ${names.map((name, s) => `${name} ${full(row.values[s])}`).join(', ')}`);
    dots.forEach((dot, s) => (dot.style.transform = `translate(${points[s][i].x}px, ${points[s][i].y}px)`));
    rule.setAttribute('x1', points[0][i].x);
    rule.setAttribute('x2', points[0][i].x);
    tip.replaceChildren(Object.assign(document.createElement('b'), { textContent: `${row.name}, ${full(row.values[0])}` }));
    if (row.values.length > 1) {
      const change = (row.values[0] / row.values[1] - 1) * 100;
      tip.append(Object.assign(document.createElement('span'), { textContent: `${change < 0 ? '\u2212' : '+'}${new Intl.NumberFormat(locale, { maximumFractionDigits: 1 }).format(Math.abs(change))}% ${english ? 'from' : 'dari'} ${names[1]}` }));
    }
    const p = points[0][i];
    // Beside the point, on the side with more room, so it never covers the key above.
    const x = p.x > plot.clientWidth / 2 ? p.x - tip.offsetWidth - 16 : p.x + 16;
    tip.style.transform = `translate(${x}px, ${Math.max(0, p.y - tip.offsetHeight - 6)}px)`;
  };
  const layout = () => {
    const w = plot.clientWidth;
    const h = plot.clientHeight;
    if (!w) return;
    const box = { left: 44, right: 12, top: 10, bottom: 26 };
    const x = i => box.left + (i / (rows.length - 1)) * (w - box.left - box.right);
    const y = value => h - box.bottom - (value / high) * (h - box.top - box.bottom);
    points = names.map((_, s) => rows.map((row, i) => ({ x: x(i), y: y(row.values[s]) })));
    svg.setAttribute('viewBox', `0 0 ${w} ${h}`);
    const every = Math.ceil(rows.length / Math.floor((w - box.left) / 42));
    const line = curve(points[0]);
    rule = draw('line', { class: 'fms-line-rule', y1: box.top, y2: h - box.bottom });
    dots = points.map((_, s) => draw('circle', { class: `fms-line-dot ${s ? 'is-past' : ''}`, r: s ? 4 : 6 })).reverse();
    svg.replaceChildren(
      ...marks.flatMap(value => [draw('line', { class: 'fms-line-grid', x1: box.left, x2: w - box.right, y1: y(value), y2: y(value) }), draw('text', { x: box.left - 9, y: y(value) + 4, 'text-anchor': 'end' }, short(value))]),
      ...rows.flatMap((row, i) => ((rows.length - 1 - i) % every ? [] : [draw('text', { x: x(i), y: h - 6, 'text-anchor': 'middle' }, row.name)])),
      draw('path', { class: 'fms-line-area', d: `${line}V${h - box.bottom}H${box.left}Z` }),
      ...points.slice(1).map(list => draw('path', { class: 'fms-line-past', d: curve(list) })),
      draw('path', { class: 'fms-line-main', d: line, pathLength: 1 }),
      rule,
      ...dots,
    );
    dots.reverse();
    read(at);
  };

  const near = event => {
    const x = event.clientX - plot.getBoundingClientRect().left;
    return points[0].reduce((best, p, i) => (Math.abs(p.x - x) < Math.abs(points[0][best].x - x) ? i : best), 0);
  };
  const reading = on => root.classList.toggle('is-reading', on);
  plot.addEventListener('pointermove', event => {
    reading(true);
    const i = near(event);
    if (i !== at) read(i);
  });
  plot.addEventListener('pointerdown', event => {
    reading(true);
    read(near(event));
  });
  plot.addEventListener('pointerleave', () => {
    if (plot === root.getRootNode().activeElement && plot.matches(':focus-visible')) return;
    reading(false);
    read(rows.length - 1);
  });
  plot.addEventListener('focus', () => plot.matches(':focus-visible') && reading(true));
  plot.addEventListener('blur', () => reading(false));
  plot.addEventListener('keydown', event => {
    const to = { ArrowRight: at + 1, ArrowUp: at + 1, ArrowLeft: at - 1, ArrowDown: at - 1, Home: 0, End: rows.length - 1 }[event.key];
    if (to === undefined) return;
    event.preventDefault();
    reading(true);
    read(Math.max(0, Math.min(rows.length - 1, to)));
  });
  new ResizeObserver(layout).observe(plot);
  layout();
  root.classList.add('is-drawing');
  setTimeout(() => root.classList.remove('is-drawing'), 1600);
}
