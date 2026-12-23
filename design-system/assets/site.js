/*! FMS Design System v1.0.0 | MIT License | (c) 2026 FMS Projects */
(function () {
  'use strict';

  const T = window.FmsTheme;
  const FMS = window.FMS;
  const ICON = window.FmsIcons;
  const CATALOG = window.FMS_CATALOG || [];
  const CATEGORIES = window.FMS_CATEGORIES || [];
  const $ = id => document.getElementById(id);
  const root = document.documentElement;
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
  const lerp = (a, b, t) => a + (b - a) * t;
  const esc = s => String(s).replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);
  const isDark = () => (root.dataset.theme ? root.dataset.theme === 'dark' : matchMedia('(prefers-color-scheme: dark)').matches);

  const store = {
    get(key, fallback) {
      try {
        return JSON.parse(localStorage.getItem(key)) ?? fallback;
      } catch {
        return fallback;
      }
    },
    set(key, value) {
      try {
        localStorage.setItem(key, JSON.stringify(value));
      } catch {
        /* storage can be blocked */
      }
    },
  };
  const prefs = { platform: 'html', materialUi: true, withMain: false, markupOnly: false, ...store.get('fms-prefs', {}) };
  const setPref = patch => store.set('fms-prefs', Object.assign(prefs, patch));

  /* ---------- feedback + clipboard ---------- */
  let snackTimer;
  function snack(text) {
    const el = $('snack');
    const host = document.querySelector('dialog#detail[open], dialog#panel[open]') || document.body;
    if (el.parentElement !== host) host.append(el);
    el.textContent = text;
    requestAnimationFrame(() => el.classList.add('on'));
    clearTimeout(snackTimer);
    snackTimer = setTimeout(() => el.classList.remove('on'), 2200);
  }

  async function copy(text, label) {
    let ok = true;
    try {
      await navigator.clipboard.writeText(text);
    } catch {
      const area = Object.assign(document.createElement('textarea'), { value: text });
      area.style.cssText = 'position:fixed;opacity:0';
      (document.querySelector('dialog[open]') || document.body).append(area);
      area.select();
      ok = document.execCommand('copy');
      area.remove();
    }
    snack(ok ? `${label} tersalin` : 'Browser menolak menyalin. Buka kodenya lalu salin manual.');
    return ok;
  }

  /* ---------- hero: F, M and S are the theme controls ---------- */
  const NS = 'http://www.w3.org/2000/svg';
  const make = (tag, attrs, parent) => {
    const el = document.createElementNS(NS, tag);
    for (const k in attrs) el.setAttribute(k, attrs[k]);
    parent?.append(el);
    return el;
  };
  const put = (el, attrs) => {
    for (const k in attrs) el.setAttribute(k, attrs[k]);
  };

  function knob(svg, label, min, max) {
    const g = make('g', { class: 'knob', tabindex: 0, role: 'slider', 'aria-label': label, 'aria-valuemin': min, 'aria-valuemax': max }, svg);
    return {
      g,
      hit: make('circle', { class: 'hit', r: 34 }, g),
      face: make('rect', { class: 'face' }, g),
      core: make('rect', { class: 'core' }, g),
      place(x, y, size, round) {
        g.setAttribute('transform', `translate(${x} ${y})`);
        put(this.face, { x: -size / 2, y: -size / 2, width: size, height: size, rx: (size / 2) * round });
        const c = size * 0.3;
        put(this.core, { x: -c / 2, y: -c / 2, width: c, height: c, rx: (c / 2) * round });
      },
    };
  }

  const point = (svg, e) => {
    const box = svg.getBoundingClientRect();
    return { x: e.clientX - box.left, y: e.clientY - box.top };
  };

  /* Drag anywhere from the knob; a plain click on the letter jumps there. */
  function draggable(svg, k, { move, end, key }) {
    k.g.addEventListener('pointerdown', e => {
      e.preventDefault();
      k.g.focus({ preventScroll: true });
      k.g.setPointerCapture(e.pointerId);
      const onMove = ev => move(point(svg, ev), true);
      const onEnd = ev => {
        k.g.removeEventListener('pointermove', onMove);
        end?.(point(svg, ev));
      };
      k.g.addEventListener('pointermove', onMove);
      k.g.addEventListener('pointerup', onEnd, { once: true });
      k.g.addEventListener('pointercancel', onEnd, { once: true });
    });
    svg.addEventListener('click', e => {
      if (k.g.contains(e.target)) return;
      move(point(svg, e), false);
      end?.(point(svg, e));
    });
    k.g.addEventListener('keydown', e => {
      const dir = { ArrowRight: 1, ArrowUp: 1, ArrowLeft: -1, ArrowDown: -1 }[e.key];
      if (!dir) return;
      e.preventDefault();
      key(dir);
    });
  }

  const letterF = (() => {
    const svg = $('letter-f');
    const bars = [0, 1, 2].map(() => make('rect', { class: 'ink' }, svg));
    const groove = make('path', { class: 'groove' }, svg);
    const k = knob(svg, 'Form: radius sudut', 0, 28);
    let rail = [0, 1];
    function draw() {
      const w = svg.clientWidth;
      const h = svg.clientHeight;
      const t = h / 5;
      const f = FMS.state.radius / 28;
      const rx = (t / 2) * f;
      put(bars[0], { x: 0, y: 0, width: t, height: h, rx });
      put(bars[1], { x: 0, y: 0, width: w, height: t, rx });
      put(bars[2], { x: 0, y: 2 * t, width: w * 0.74, height: t, rx });
      const size = Math.max(26, t * 0.64);
      rail = [t * 0.5, w - t * 0.5];
      put(groove, { d: `M${rail[0]} ${t / 2}H${rail[1]}`, 'stroke-width': Math.max(3, t * 0.09) });
      k.place(lerp(rail[0], rail[1], f), t / 2, size, f);
      put(k.g, { 'aria-valuenow': FMS.state.radius, 'aria-valuetext': `${FMS.state.radius} piksel` });
      $('out-f').textContent = `radius ${FMS.state.radius} px`;
    }
    const set = r => FMS.set({ radius: clamp(Math.round(r), 0, 28) });
    draggable(svg, k, { move: p => set(((p.x - rail[0]) / (rail[1] - rail[0])) * 28), key: d => set(FMS.state.radius + d) });
    return { draw };
  })();

  const letterM = (() => {
    const svg = $('letter-m');
    const stems = [0, 1].map(() => make('rect', { class: 'ink' }, svg));
    const string = make('path', { class: 'ink-line' }, svg);
    const k = knob(svg, 'Motion: pantulan pegas', 0, 70);
    const MAX = 0.7;
    const pos = { x: null, y: null, vx: 0, vy: 0 };
    let held = false;
    let frame = 0;
    const geo = () => {
      const w = svg.clientWidth;
      const h = svg.clientHeight;
      return { w, h, t: h / 5, top: h * 0.42, bottom: h * 0.86 };
    };
    const rest = g => ({ x: g.w / 2, y: lerp(g.top, g.bottom, FMS.state.bounce / MAX) });
    function draw() {
      const g = geo();
      const { w, h, t } = g;
      const f = FMS.state.radius / 28;
      const rx = (t / 2) * f;
      const home = rest(g);
      if (!held && !frame) Object.assign(pos, home, { vx: 0, vy: 0 });
      const stretch = Math.hypot(pos.x - w / 2, pos.y - t / 2) / h;
      const thick = Math.min(t * 0.92, (w - t * 1.3) * 0.5) * (1.12 - stretch * 0.34);
      put(stems[0], { x: 0, y: 0, width: t, height: h, rx });
      put(stems[1], { x: w - t, y: 0, width: t, height: h, rx });
      const y0 = thick / 2 + rx * 0.35;
      put(string, { d: `M${t * 0.5} ${y0}L${pos.x} ${pos.y}L${w - t * 0.5} ${y0}`, 'stroke-width': thick, 'stroke-linejoin': f > 0.2 ? 'round' : 'miter', 'stroke-linecap': 'butt' });
      k.place(pos.x, pos.y, Math.max(26, t * 0.64), f);
      const pct = Math.round(FMS.state.bounce * 100);
      put(k.g, { 'aria-valuenow': pct, 'aria-valuetext': `${pct} persen` });
      $('out-m').textContent = `pantulan ${pct}%`;
    }
    function release() {
      cancelAnimationFrame(frame);
      if (calm.matches) {
        frame = 0;
        draw();
        return;
      }
      const w0 = (2 * Math.PI) / (FMS.state.duration / 1000);
      const damping = 2 * w0 * Math.max(0.08, 1 - FMS.state.bounce);
      let last = performance.now();
      const step = now => {
        const home = rest(geo());
        const dt = Math.min(0.032, (now - last) / 1000);
        last = now;
        for (let i = 0; i < 4; i++) {
          for (const [p, v] of [['x', 'vx'], ['y', 'vy']]) {
            pos[v] += (-w0 * w0 * (pos[p] - home[p]) - damping * pos[v]) * (dt / 4);
            pos[p] += pos[v] * (dt / 4);
          }
        }
        const still = Math.abs(pos.x - home.x) + Math.abs(pos.y - home.y) < 0.3 && Math.abs(pos.vx) + Math.abs(pos.vy) < 6;
        frame = still ? 0 : requestAnimationFrame(step);
        draw();
      };
      frame = requestAnimationFrame(step);
    }
    const set = b => FMS.set({ bounce: clamp(Math.round(b * 20) / 20, 0, MAX) });
    draggable(svg, k, {
      move(p, drag) {
        const g = geo();
        if (drag) {
          held = true;
          cancelAnimationFrame(frame);
          frame = 0;
          pos.x = clamp(p.x, g.t, g.w - g.t);
          pos.y = clamp(p.y, g.t, g.h * 1.02);
          pos.vx = pos.vy = 0;
        }
        set(((p.y - g.top) / (g.bottom - g.top)) * MAX);
      },
      end() {
        held = false;
        release();
      },
      key(d) {
        set(FMS.state.bounce + d * 0.05);
        pos.y -= 24;
        release();
      },
    });
    const pluck = () => {
      const g = geo();
      Object.assign(pos, rest(g), { vy: -g.h * 5.5, vx: g.w * 1.2 });
      release();
    };
    return { draw, pluck };
  })();

  const letterS = (() => {
    const svg = $('letter-s');
    const body = make('path', { class: 'ink-line' }, svg);
    const caps = [0, 1].map(() => make('rect', { class: 'ink' }, svg));
    const channel = make('path', { class: 'channel', 'stroke-linecap': 'round' }, svg);
    const bands = T.PALETTES.map(p => make('path', { fill: 'none', stroke: p.bright }, svg));
    const tips = [0, 1].map(() => make('circle', {}, svg));
    const k = knob(svg, 'Shade: palet warna', 1, T.PALETTES.length);
    let length = 1;
    let at = null;
    let held = false;
    let frame = 0;
    const index = () => T.PALETTES.findIndex(p => p.id === FMS.state.palette);
    const centre = i => ((i + 0.5) / T.PALETTES.length) * length;
    const snake = (w, h, inset) => {
      const t = h / 5;
      const r = (h - t) / 4;
      const left = r + t / 2;
      const right = Math.max(w - r - t / 2, left + 1);
      return `M${w - inset} ${t / 2}H${left}A${r} ${r} 0 0 0 ${left} ${h / 2}H${right}A${r} ${r} 0 0 1 ${right} ${h - t / 2}H${inset}`;
    };
    function draw() {
      const w = svg.clientWidth;
      const h = svg.clientHeight;
      const t = h / 5;
      const f = FMS.state.radius / 28;
      const rx = (t / 2) * f;
      put(body, { d: snake(w, h, rx), 'stroke-width': t });
      put(caps[0], { x: w - t, y: 0, width: t, height: t, rx });
      put(caps[1], { x: 0, y: h - t, width: t, height: t, rx });
      const d = snake(w, h, t * 0.5);
      const ribbon = t * 0.4;
      put(channel, { d, 'stroke-width': t * 0.6 });
      const before = length;
      length = channel.getTotalLength() || 1;
      const seg = length / bands.length;
      bands.forEach((b, i) => put(b, { d, 'stroke-width': ribbon, 'stroke-dasharray': `${seg + (i < bands.length - 1 ? 0.6 : 0)} ${length}`, 'stroke-dashoffset': -seg * i }));
      put(tips[0], { cx: w - t * 0.5, cy: t / 2, r: ribbon / 2, fill: T.PALETTES[0].bright });
      put(tips[1], { cx: t * 0.5, cy: h - t / 2, r: ribbon / 2, fill: T.PALETTES.at(-1).bright });
      const i = Math.max(0, index());
      if (at === null || (!held && !frame)) at = centre(i);
      else if (before !== length && before > 1) at = (at / before) * length;
      const p = channel.getPointAtLength(clamp(at, 0, length));
      k.place(p.x, p.y, Math.max(26, t * 0.64), f);
      k.core.style.fill = FMS.theme.palette.brand;
      put(k.g, { 'aria-valuenow': i + 1, 'aria-valuetext': FMS.theme.palette.name });
      $('out-s').textContent = FMS.theme.palette.id === 'custom' ? FMS.theme.palette.brand : FMS.theme.palette.name;
    }
    const nearest = (p, local) => {
      let best = at;
      let score = Infinity;
      for (let i = 0; i <= 160; i++) {
        const l = (i / 160) * length;
        if (local && Math.abs(l - at) > length * 0.16) continue;
        const q = channel.getPointAtLength(l);
        const s = (q.x - p.x) ** 2 + (q.y - p.y) ** 2;
        if (s < score) [score, best] = [s, l];
      }
      return best;
    };
    function glide() {
      cancelAnimationFrame(frame);
      const from = at;
      const to = centre(Math.max(0, index()));
      const s = T.spring(FMS.state.bounce, FMS.state.duration);
      if (calm.matches) {
        at = to;
        frame = 0;
        draw();
        return;
      }
      const start = performance.now();
      const step = now => {
        const e = (now - start) / 1000;
        at = lerp(from, to, s.at(e));
        frame = e * 1000 < s.settle ? requestAnimationFrame(step) : 0;
        draw();
      };
      frame = requestAnimationFrame(step);
    }
    const pick = i => {
      const next = T.PALETTES[clamp(i, 0, T.PALETTES.length - 1)].id;
      if (next !== FMS.state.palette || FMS.state.brand) FMS.set({ palette: next, brand: null });
    };
    draggable(svg, k, {
      move(p, drag) {
        const l = nearest(p, drag);
        if (drag) {
          held = true;
          cancelAnimationFrame(frame);
          frame = 0;
          at = l;
        }
        pick(Math.floor((l / length) * T.PALETTES.length));
        if (drag) draw();
      },
      end() {
        held = false;
        glide();
      },
      key(d) {
        pick(index() - d * -1);
        glide();
      },
    });
    return { draw };
  })();

  const drawLetters = () => [letterF, letterM, letterS].forEach(l => l.draw());

  /* ---------- live previews (each one isolated in a shadow root) ---------- */
  const HOST = ':host{display:grid;place-items:var(--stage-y,center) center;width:100%;height:100%;font:16px/1.5 var(--fms-font);color:var(--fms-ink)}';

  /* Snippets only touch `document`; here it points at their own shadow root. */
  const scoped = shadow => ({
    querySelector: s => shadow.querySelector(s),
    querySelectorAll: s => shadow.querySelectorAll(s),
    getElementById: id => shadow.getElementById(id),
    createElement: tag => document.createElement(tag),
    createElementNS: (ns, tag) => document.createElementNS(ns, tag),
    addEventListener: (...args) => document.addEventListener(...args),
    body: shadow,
  });

  function mount(host, item, fill) {
    const el = document.createElement('div');
    el.style.cssText = 'width:100%;height:100%';
    const shadow = el.attachShadow({ mode: 'open' });
    shadow.innerHTML = `<style>${HOST}${item.css}${fill ? ':host > :not(style) { height: 100% }' : ''}</style>${item.html}`;
    host.replaceChildren(el);
    try {
      item.js?.(scoped(shadow));
    } catch (error) {
      console.error(`FMS preview "${item.id}"`, error);
    }
  }

  /* ---------- source code ---------- */
  const jsBody = item => {
    if (!item.js) return '';
    const text = item.js.toString();
    return text.slice(text.indexOf('{') + 1, text.lastIndexOf('}')).replace(/^\n+|\s+$/g, '');
  };
  // A whole main.dart: the widget, a page around it and the colors of the active theme.
  function runnable(item) {
    const fixed = item.usage.startsWith('const ');
    const usage = item.usage.replace(/^const /, '');
    const screen = item.cat === 'layar';
    const indent = (text, by) => text.replace(/\n/g, `\n${' '.repeat(by)}`);
    const body = screen
      ? `Scaffold(
      body: ${indent(usage, 6)},
    )`
      : `Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: ${fixed ? '' : 'const '}EdgeInsets.all(24),
            child: ${indent(usage, 12)},
          ),
        ),
      ),
    )`;
    return `
void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: colors),
    home: ${fixed ? 'const ' : ''}${body},
  ),
);
${item.state ? `\n${item.state}\n` : ''}
/// Warna tema FMS yang sedang aktif.
const ColorScheme colors = ${T.toScheme(FMS.theme.light, 'light', '')};
`;
  }

  function source(item, lang) {
    if (lang === 'dart') {
      const code = `${T.DART_HEAD}\n${item.dart}${prefs.withMain ? runnable(item) : ''}`;
      return T.bakeDart(code, FMS.theme, prefs.materialUi);
    }
    if (prefs.markupOnly) return item.html + '\n';
    const js = jsBody(item);
    const code = `<!-- ${item.name} | FMS Design System v1.0.0 | MIT License | (c) 2026 FMS Projects -->
${item.html}

<style>
${item.css}
</style>
${js ? `\n<script>\n(() => {\n${js}\n})();\n<\/script>\n` : ''}`;
    return T.bakeWeb(code, FMS.theme);
  }

  function prompt(item) {
    const flutter = prefs.platform === 'dart';
    return `Pasang komponen "${item.name}" dari FMS Design System ke project ini.

Aturan:
- Ikuti struktur folder, penamaan, dan gaya kode yang sudah ada di project.
- Pertahankan animasi, status fokus, dan atribut aksesibilitasnya.
- ${flutter ? 'Ambil warna dari Theme.of(context).colorScheme' : 'Pakai token --fms-* yang sudah ada'}, jangan menulis warna baru.
- Sambungkan ke data nyata lewat: ${(flutter ? item.params : item.attrs).map(x => x[0]).join('; ') || 'isi teksnya'}.
- Jangan menambah package atau dependency.

Kode sumber (${flutter ? 'Flutter' : 'HTML, CSS, JavaScript'}):

\`\`\`${flutter ? 'dart' : 'html'}
${source(item, prefs.platform).trimEnd()}
\`\`\`
`;
  }

  /* ---------- syntax colors ---------- */
  const JS_WORDS = 'const|let|var|function|return|if|else|for|of|in|while|new|await|async|class|this|null|true|false|try|catch|throw|break|continue|typeof|switch|case|default';
  const DART_WORDS = `${JS_WORDS}|final|late|required|void|int|double|bool|String|List|Map|Set|extends|with|implements|abstract|sealed|enum|override|super|static|is|as|import|dynamic|num|factory|get|set|mixin|on|yield`;
  const GRAMMAR = {
    html: [['c', '<!--[\\s\\S]*?-->'], ['s', '"[^"]*"'], ['k', '<\\/?[\\w-]+|\\/?>'], ['f', '[\\w-]+(?==)']],
    css: [['c', '\\/\\*[\\s\\S]*?\\*\\/'], ['s', '"[^"\\n]*"'], ['k', '@[\\w-]+'], ['f', '--[\\w-]+'], ['n', '#[\\da-fA-F]{3,8}\\b|(?<![\\w-])-?\\.?\\d[\\d.]*(?:px|ms|s|%|deg|em|rem|fr|cqw)?']],
    js: [['c', '\\/\\/[^\\n]*|\\/\\*[\\s\\S]*?\\*\\/'], ['s', '`[^`]*`|"[^"\\n]*"|\'[^\'\\n]*\''], ['k', `\\b(?:${JS_WORDS})\\b`], ['n', '\\b\\d[\\d._]*\\b'], ['f', '[\\w$]+(?=\\()']],
    dart: [['c', '\\/\\/[^\\n]*'], ['s', '\'(?:[^\'\\\\\\n]|\\\\.)*\''], ['k', `\\b(?:${DART_WORDS})\\b|@\\w+`], ['n', '\\b(?:0x[\\dA-F]+|\\d[\\d._]*)\\b'], ['f', '\\b_?[A-Z]\\w*']],
    json: [['f', '"[^"]*"(?=:)'], ['s', '"[^"]*"'], ['n', '\\b\\d[\\d.]*\\b']],
  };
  function paint(code, lang) {
    const rules = GRAMMAR[lang];
    const re = new RegExp(rules.map(r => `(${r[1]})`).join('|'), 'g');
    let out = '';
    let last = 0;
    for (const m of code.matchAll(re)) {
      const i = m.slice(1).findIndex(x => x !== undefined);
      out += esc(code.slice(last, m.index)) + `<span class="t-${rules[i][0]}">${esc(m[0])}</span>`;
      last = m.index + m[0].length;
    }
    return out + esc(code.slice(last));
  }
  function highlight(code, lang) {
    if (lang !== 'html') return paint(code, lang);
    return code
      .split(/(<style>[\s\S]*?<\/style>|<script>[\s\S]*?<\/script>)/)
      .map(part => {
        const m = part.match(/^<(style|script)>([\s\S]*)<\/\1>$/);
        return m ? paint(`<${m[1]}>`, 'html') + paint(m[2], m[1] === 'style' ? 'css' : 'js') + paint(`</${m[1]}>`, 'html') : paint(part, 'html');
      })
      .join('');
  }

  /* ---------- gallery ---------- */
  const quilt = $('quilt');
  const cells = new Map();
  let category = 'all';

  /* The gallery opens with the pieces that move the most; the rest follow in catalog order. */
  const FRONT = 'card-stack receipt bell screen-pos rating button countdown screen-approval swipe-list fab-menu loader date-picker voucher like screen-login bar-chart switch hold-confirm card password app-bar stat chips radio-card sidebar steps empty table bottom-nav accordion rupiah button-async timeline upload progress stepper swipe-confirm toast bottom-sheet alert'.split(' ');
  const rank = id => (id === 'carousel' ? 99 : FRONT.includes(id) ? FRONT.indexOf(id) : FRONT.length); // the last cell may become very wide
  const SHOWN = [...CATALOG].sort((a, b) => rank(a.id) - rank(b.id));

  const seen = new IntersectionObserver(
    entries => {
      for (const e of entries) {
        if (!e.isIntersecting) continue;
        seen.unobserve(e.target);
        const item = CATALOG.find(c => c.id === e.target.dataset.id);
        mount(e.target.querySelector('.stage'), item, item.cat === 'layar');
      }
    },
    { rootMargin: '500px 0px' }
  );

  function buildGallery() {
    quilt.innerHTML = SHOWN.map(
      c => `<article class="cell ${c.size || ''} tone-${c.tone || 'plain'}" data-id="${c.id}" data-tone="${c.tone || 'plain'}">
  <div class="stage ${c.place === 'top' ? 'top-placed' : ''}"></div>
  <footer>
    <button class="name" type="button" data-open aria-haspopup="dialog">${esc(c.name)}<span>${esc(c.hint)}</span></button>
    <button class="copy" type="button" data-copy>${ICON.svg('copy')}<b></b><span class="sr">${esc(c.name)}</span></button>
  </footer>
</article>`
    ).join('');
    for (const cell of quilt.children) cells.set(cell.dataset.id, cell);
    pack();
    for (const cell of quilt.children) seen.observe(cell);
    new ResizeObserver(pack).observe(quilt);
    const count = id => CATALOG.filter(c => c.cat === id).length;
    $('cats').innerHTML = [['all', 'Semua', CATALOG.length], ...CATEGORIES.map(([id, name]) => [id, name, count(id)])]
      .map(([id, name, n]) => `<button type="button" data-cat="${id}" aria-pressed="${id === 'all'}">${name}<small>${n}</small></button>`)
      .join('');
    document.querySelectorAll('[data-count="all"]').forEach(el => (el.textContent = CATALOG.length));
  }

  const plain = s => s.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
  const matches = (c, q) => {
    const hay = plain([c.name, c.id, c.hint, c.about, c.tags || ''].join(' '));
    return plain(q).split(/\s+/).every(word => hay.includes(word));
  };

  /* Fills the gallery slot by slot, then stretches neighbours until no gap is left. */
  function pack() {
    const rest = SHOWN.map(c => cells.get(c.id)).filter(cell => !cell.hidden);
    const cols = Math.max(1, Math.floor(quilt.clientWidth / 330));
    const grid = [];
    const at = (r, c) => (r < 0 ? undefined : (grid[r] ??= [])[c]);
    const free = (r, c, w, h) => {
      if (c < 0 || c + w > cols) return false;
      for (let y = r; y < r + h; y++) for (let x = c; x < c + w; x++) if (at(y, x)?.cell) return false;
      return true;
    };
    const claim = box => {
      for (let y = box.r; y < box.r + box.h; y++) for (let x = box.c; x < box.c + box.w; x++) (grid[y] ??= [])[x] = box;
    };
    const around = ({ r, c, w, h }) => {
      const found = new Set();
      for (let y = r; y < r + h; y++) found.add(at(y, c - 1)).add(at(y, c + w));
      for (let x = c; x < c + w; x++) found.add(at(r - 1, x));
      return [...found].filter(x => x?.cell);
    };
    const boxes = [];
    let slot = 0;
    while (rest.length) {
      const [r, c] = [Math.floor(slot / cols), slot % cols];
      if (at(r, c)) {
        slot++;
        continue;
      }
      const fits = rest
        .map(cell => ({ cell, r, c, w: cell.matches('.wide') ? Math.min(2, cols) : 1, h: cell.matches('.tall') ? 2 : 1, tone: cell.dataset.tone }))
        .filter(box => free(r, c, box.w, box.h));
      // Skip ahead a little when two strong colors would touch.
      const strong = box => box.tone === 'ink' || box.tone === 'bright';
      const box = fits.slice(0, 12).find(x => !strong(x) || !around(x).some(y => y.tone === x.tone)) || fits[0] || { r, c, w: 1, h: 1 };
      claim(box);
      if (!box.cell) continue;
      rest.splice(rest.indexOf(box.cell), 1);
      boxes.push(box);
    }
    for (let r = 0; r < grid.length; r++) {
      for (let c = 0; c < cols; c++) {
        if (at(r, c)?.cell) continue;
        const [left, above, right] = [at(r, c - 1), at(r - 1, c), at(r, c + 1)];
        if (left?.cell && free(left.r, c, 1, left.h)) claim(Object.assign(left, { w: left.w + 1 }));
        else if (above?.cell && free(r, above.c, above.w, 1)) claim(Object.assign(above, { h: above.h + 1 }));
        else if (right?.cell && free(right.r, c, 1, right.h)) claim(Object.assign(right, { c, w: right.w + 1 }));
      }
    }
    quilt.style.gridTemplateColumns = `repeat(${cols}, minmax(0, 1fr))`;
    boxes.sort((a, b) => a.r - b.r || a.c - b.c);
    for (const box of boxes) {
      box.cell.style.gridArea = `${box.r + 1} / ${box.c + 1} / span ${box.h} / span ${box.w}`;
      if (box.tone === 'ink' || box.tone === 'bright') continue;
      // White and pale trade places, so two equal cells never touch.
      const pale = around(box).reduce((sum, x) => sum + (x.light === 'pale') - (x.light === 'plain'), 0);
      box.light = pale ? (pale > 0 ? 'plain' : 'pale') : box.tone;
      box.cell.classList.toggle('tone-pale', box.light === 'pale');
      box.cell.classList.toggle('tone-plain', box.light === 'plain');
    }
    // Keyboard order follows what is on screen.
    const order = boxes.map(box => box.cell);
    if (order.some((cell, i) => cell !== quilt.children[i])) quilt.prepend(...order);
  }

  const inView = box => box.bottom > -200 && box.top < innerHeight + 200;
  const places = () => new Map([...cells.values()].filter(cell => !cell.hidden).map(cell => [cell, cell.getBoundingClientRect()]));

  /* Cells glide from the old place to the new one. */
  function glide(before) {
    if (calm.matches) return;
    const timing = { duration: Math.min(FMS.theme.motion.settle, 700), easing: FMS.theme.motion.css };
    for (const [cell, to] of places()) {
      const from = before.get(cell);
      if (!inView(to) && !(from && inView(from))) continue;
      const start = from ? { transform: `translate(${from.left - to.left}px, ${from.top - to.top}px)` } : { transform: 'scale(.86)', opacity: 0 };
      cell.animate([start, { transform: 'none', opacity: 1 }], timing);
    }
  }

  function filter() {
    const q = $('q').value.trim();
    const before = places();
    let n = 0;
    for (const c of CATALOG) {
      const show = (category === 'all' || c.cat === category) && (!q || matches(c, q));
      cells.get(c.id).hidden = !show;
      n += show;
    }
    pack();
    $('none').hidden = n > 0;
    $('none-q').textContent = q;
    $('found').textContent = `${n} komponen`;
    const top = $('komponen').getBoundingClientRect().top;
    if (top < 0) scrollTo({ top: scrollY + top, behavior: 'instant' });
    glide(before);
  }

  $('cats').addEventListener('click', e => {
    const b = e.target.closest('[data-cat]');
    if (!b) return;
    category = b.dataset.cat;
    for (const x of $('cats').children) x.setAttribute('aria-pressed', x === b);
    b.scrollIntoView({ block: 'nearest', inline: 'center', behavior: calm.matches ? 'auto' : 'smooth' });
    filter();
  });
  $('q').addEventListener('input', filter);
  $('reset').addEventListener('click', () => {
    $('q').value = '';
    $('cats').firstElementChild.click();
  });

  quilt.addEventListener('click', e => {
    const cell = e.target.closest('.cell');
    if (!cell) return;
    const item = CATALOG.find(c => c.id === cell.dataset.id);
    if (e.target.closest('[data-open]')) open(item.id);
    const b = e.target.closest('[data-copy]');
    if (b) copy(source(item, prefs.platform), `${item.name} (${prefs.platform === 'dart' ? 'Flutter' : 'HTML'})`);
  });

  /* Radio groups share one behavior: click or arrow keys, one checked item. */
  function radios(group, value, onPick) {
    const items = [...group.children];
    const attr = Object.keys(items[0].dataset)[0];
    const set = v => {
      for (const b of items) {
        const on = b.dataset[attr] === String(v);
        b.setAttribute('aria-checked', on);
        b.tabIndex = on ? 0 : -1;
      }
      if (!items.some(b => b.tabIndex === 0)) items[0].tabIndex = 0;
    };
    group.onclick = e => {
      const b = e.target.closest('button');
      if (!b) return;
      set(b.dataset[attr]);
      onPick(b.dataset[attr]);
    };
    group.onkeydown = e => {
      const dir = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[e.key];
      if (!dir) return;
      e.preventDefault();
      e.stopPropagation();
      const next = items[(items.indexOf(e.target) + dir + items.length) % items.length];
      next.focus();
      next.click();
    };
    set(value);
    return set;
  }

  const syncPlatform = () => {
    setPlatform(prefs.platform);
    const label = prefs.platform === 'dart' ? 'Salin Flutter' : 'Salin HTML';
    for (const b of quilt.querySelectorAll('.copy b')) b.textContent = label;
    renderFoundation();
  };
  const setPlatform = radios($('platform'), prefs.platform, v => {
    setPref({ platform: v });
    syncPlatform();
  });

  /* ---------- code block ---------- */
  function codeBlock(host, tabs, active, onTab) {
    const tab = tabs.find(t => t.id === active) || tabs[0];
    const text = tab.text();
    host.innerHTML = `<div class="code-top"><div class="code-tabs" role="tablist">${tabs.map(t => `<button type="button" role="tab" data-t="${t.id}" aria-selected="${t === tab}">${t.name}</button>`).join('')}</div><button class="code-copy" type="button">${ICON.svg('copy')}Salin</button></div><pre tabindex="0"><code>${highlight(text, tab.lang)}</code></pre>`;
    host.querySelector('.code-copy').onclick = () => copy(tab.text(), tab.label || tab.name);
    host.querySelector('.code-tabs').onclick = e => {
      const b = e.target.closest('[data-t]');
      if (b) onTab(b.dataset.t);
    };
  }

  /* ---------- detail ---------- */
  const detail = $('detail');
  let current = null;
  let tab = 'html';
  let tone = 'auto';

  $('d-reload').innerHTML = ICON.svg('refresh');
  $('d-prev').innerHTML = ICON.svg('arrow-left');
  $('d-next').innerHTML = ICON.svg('arrow-right');
  $('d-close').innerHTML = $('p-close').innerHTML = ICON.svg('close');

  const setTone = radios($('d-tone'), tone, v => {
    tone = v;
    $('d-stage').className = `d-stage ${v === 'auto' ? 'tone-light' : `tone-${v}`}`;
  });

  /* Every component has its own link, for example #komponen-otp. */
  const LINK = 'komponen-';
  function setHash(id) {
    try {
      if (id) return location.replace(`#${LINK}${id}`);
      if (!location.hash.startsWith(`#${LINK}`)) return;
      history.replaceState(null, '', location.pathname + location.search);
      dispatchEvent(new HashChangeEvent('hashchange'));
    } catch {
      /* some frames refuse history changes */
    }
  }

  function open(id) {
    const item = CATALOG.find(c => c.id === id);
    if (!item) return;
    current = item;
    $('d-name').textContent = item.name;
    $('d-about').textContent = item.about;
    tone = item.tone === 'ink' || item.tone === 'bright' ? item.tone : isDark() ? 'ink' : 'auto';
    setTone(tone);
    $('d-stage').className = `d-stage ${tone === 'auto' ? 'tone-light' : `tone-${tone}`}`;
    if (tab === 'html' || tab === 'dart') tab = prefs.platform;
    renderTab();
    if (!detail.open) {
      detail.showModal();
      root.style.overflow = 'hidden';
    }
    mount($('d-host'), item);
    detail.scrollTop = 0;
    setHash(id);
  }

  function renderTab() {
    for (const b of $('d-tabs').children) {
      const on = b.dataset.tab === tab;
      b.setAttribute('aria-selected', on);
      b.tabIndex = on ? 0 : -1;
    }
    const body = $('d-body');
    body.setAttribute('aria-labelledby', `tab-${tab}`);
    body.scrollTop = 0;
    if (tab === 'guide') {
      const rows = list => list.map(([k, v]) => `<div><dt><code>${esc(k)}</code></dt><dd>${esc(v)}</dd></div>`).join('');
      body.innerHTML = `<div class="guide">
<section><h3>Kapan dipakai</h3><ul>${current.when.map(x => `<li>${esc(x)}</li>`).join('')}</ul></section>
<section><h3>Web: atribut dan event</h3><dl>${rows(current.attrs)}</dl></section>
<section><h3>Flutter: parameter</h3><dl>${rows(current.params)}</dl></section>
<section><h3>Aksesibilitas</h3><p>${esc(current.a11y)}</p></section>
</div>`;
      return;
    }
    const options = {
      html: `<label><input type="checkbox" data-pref="markupOnly" ${prefs.markupOnly ? 'checked' : ''}>Markup saja</label><p>${prefs.markupOnly ? 'Untuk project yang sudah memuat fms.css dan fms.js.' : 'Lengkap dengan CSS dan JavaScript. Tempel di halaman mana pun, langsung jalan.'}</p>`,
      dart: `<div class="seg" id="import" role="radiogroup" aria-label="Import Flutter"><button type="button" role="radio" data-import="true">material_ui</button><button type="button" role="radio" data-import="false">flutter/material</button></div><label><input type="checkbox" data-pref="withMain" ${prefs.withMain ? 'checked' : ''}>Sertakan main()</label><p>${prefs.materialUi ? 'Untuk Flutter 3.47 ke atas. Project lama? Pilih flutter/material, samakan dengan import di main.dart.' : 'Untuk Flutter 3.27 sampai 3.46. Mulai 3.50 import ini deprecated, pakai material_ui.'}</p>`,
      prompt: '<p>Tempel di Claude Code, Cursor, atau asisten kode lain. Platformnya mengikuti pilihan HTML atau Flutter.</p>',
    };
    body.innerHTML = `<div class="opts">${options[tab]}</div><div class="code"></div>`;
    const lang = tab === 'prompt' ? prefs.platform : tab;
    const text = () => (tab === 'prompt' ? prompt(current) : source(current, tab));
    const name = tab === 'prompt' ? 'Prompt' : lang === 'dart' ? `fms_${current.id.replace(/-/g, '_')}.dart` : `${current.id}.html`;
    codeBlock(body.querySelector('.code'), [{ id: tab, name, lang, text, label: tab === 'prompt' ? 'Prompt' : `${current.name} (${lang === 'dart' ? 'Flutter' : 'HTML'})` }], tab, () => {});
    const imports = body.querySelector('#import');
    if (imports)
      radios(imports, prefs.materialUi, v => {
        setPref({ materialUi: v === 'true' });
        renderTab();
        $('import').querySelector('[aria-checked="true"]').focus();
      });
  }

  $('d-body').addEventListener('change', e => {
    const key = e.target.dataset.pref;
    if (!key) return;
    setPref({ [key]: e.target.checked });
    renderTab();
    $('d-body').querySelector(`[data-pref="${key}"]`).focus();
  });
  $('d-tabs').addEventListener('click', e => {
    const b = e.target.closest('[data-tab]');
    if (!b) return;
    tab = b.dataset.tab;
    if (tab === 'html' || tab === 'dart') {
      setPref({ platform: tab });
      syncPlatform();
    }
    renderTab();
  });
  $('d-tabs').addEventListener('keydown', e => {
    const dir = { ArrowRight: 1, ArrowLeft: -1 }[e.key];
    if (!dir) return;
    e.stopPropagation();
    const items = [...$('d-tabs').children];
    const next = items[(items.indexOf(e.target) + dir + items.length) % items.length];
    next.focus();
    next.click();
  });

  const visible = () => {
    const list = SHOWN.filter(c => !cells.get(c.id).hidden);
    return list.includes(current) ? list : SHOWN;
  };
  const go = dir => {
    const list = visible();
    open(list[(list.indexOf(current) + dir + list.length) % list.length].id);
  };
  $('d-prev').onclick = () => go(-1);
  $('d-next').onclick = () => go(1);
  $('d-close').onclick = () => detail.close();
  $('d-reload').onclick = () => mount($('d-host'), current);
  detail.addEventListener('close', () => {
    root.style.overflow = '';
    $('d-host').replaceChildren();
    document.body.append($('snack'));
    setHash('');
  });
  detail.addEventListener('click', e => e.target === detail && detail.close());

  const fromHash = () => {
    const id = location.hash.startsWith(`#${LINK}`) ? location.hash.slice(LINK.length + 1) : '';
    if (detail.open && id === current.id) return;
    if (CATALOG.some(c => c.id === id)) open(id);
    else if (detail.open) detail.close();
  };
  addEventListener('hashchange', fromHash);

  addEventListener('keydown', e => {
    const typing = e.composedPath().some(n => n.matches?.('input, textarea, select, [contenteditable]'));
    if (e.key === '/' && !typing && !document.querySelector('dialog[open]')) {
      e.preventDefault();
      $('q').focus();
      $('komponen').scrollIntoView();
    }
  });

  /* ---------- theme panel ---------- */
  const panel = $('panel');
  $('swatches').setAttribute('role', 'radiogroup');
  $('swatches').setAttribute('aria-label', 'Palet');
  $('swatches').innerHTML = T.PALETTES.map(p => `<button type="button" role="radio" data-id="${p.id}" style="background:${p.bright}" aria-label="${p.name}" title="${p.name}"></button>`).join('');
  const setSwatch = radios($('swatches'), FMS.state.palette, v => FMS.set({ palette: v, brand: null }));

  for (const b of document.querySelectorAll('[data-panel]'))
    b.addEventListener('click', () => {
      if (panel.open) panel.close();
      else panel.show();
    });
  $('p-close').onclick = () => panel.close();
  panel.addEventListener('keydown', e => e.key === 'Escape' && panel.close());
  panel.addEventListener('close', () => panel.contains($('snack')) && document.body.append($('snack')));

  for (const key of ['radius', 'bounce', 'duration']) $(`r-${key}`).addEventListener('input', e => FMS.set({ [key]: +e.target.value }));
  $('brand-pick').addEventListener('input', e => FMS.set({ brand: e.target.value }));
  $('brand-hex').addEventListener('input', e => {
    const ok = T.parseHex(e.target.value);
    e.target.setAttribute('aria-invalid', !ok);
    if (ok) FMS.set({ brand: T.toHex(ok) });
    else $('brand-note').textContent = 'Tulis 6 digit hex, misalnya #3f3fd4.';
  });
  $('theme-reset').onclick = () => FMS.set({ ...T.DEFAULTS });

  const EXPORTS = {
    css: { name: 'CSS', label: 'Tema CSS', lang: 'css', text: () => T.toCss(FMS.theme) },
    tailwind: { name: 'Tailwind v4', label: 'Tema Tailwind', lang: 'css', text: () => T.toTailwind(FMS.theme) },
    flutter: { name: 'Flutter', label: 'Tema Flutter', lang: 'dart', text: () => T.bakeDart(T.toFlutter(FMS.theme), FMS.theme, prefs.materialUi) },
    json: { name: 'JSON', label: 'Token JSON', lang: 'json', text: () => T.toJson(FMS.theme) },
  };
  panel.addEventListener('click', e => {
    const id = e.target.closest('[data-export]')?.dataset.export;
    if (id) copy(EXPORTS[id].text(), EXPORTS[id].label);
  });

  let themeTab = 'css';
  const renderThemeCode = () =>
    codeBlock($('theme-code'), Object.entries(EXPORTS).map(([id, x]) => ({ id, ...x })), themeTab, id => {
      themeTab = id;
      renderThemeCode();
    });

  /* ---------- foundation ---------- */
  const ROLES = [
    ['brand', 'Aksi utama', 'primary'],
    ['on-brand', 'Teks di atas brand', 'onPrimary'],
    ['brand-soft', 'Latar lembut brand', 'primaryContainer'],
    ['brand-text', 'Teks berwarna brand', 'onPrimaryContainer'],
    ['ink', 'Teks utama', 'onSurface'],
    ['muted', 'Teks pendukung', 'onSurfaceVariant'],
    ['surface', 'Permukaan', 'surface'],
    ['subtle', 'Permukaan redup', 'surfaceContainerHighest'],
    ['line', 'Garis pemisah', 'outlineVariant'],
    ['success', 'Berhasil', null],
    ['warning', 'Perlu perhatian', null],
    ['danger', 'Bahaya', 'error'],
  ];
  const TYPE = [
    ['Display', 56, 1, 800, -0.035, 'Rapi sejak layar pertama'],
    ['Judul 1', 40, 1.08, 750, -0.02, 'Pembayaran berhasil'],
    ['Judul 2', 28, 1.15, 700, -0.02, 'Struk dikirim ke email pelanggan'],
    ['Judul 3', 21, 1.25, 700, -0.01, 'Dokumen menunggu tanda tangan'],
    ['Isi', 16, 1.55, 400, 0, 'Tulis kalimat pendek, sebut apa yang terjadi, lalu apa langkah berikutnya.'],
    ['Label', 14, 1.3, 650, 0, 'Simpan perubahan'],
    ['Keterangan', 13, 1.4, 500, 0, 'Diperbarui 23 Desember 2026, 14.52'],
  ];
  const LIFTS = [
    ['Datar', 'none', ''],
    ['Rendah', '0 1px 3px', [0, 1, 3, 0.16]],
    ['Sedang', '0 8px 20px', [0, 8, 20, 0.14]],
    ['Tinggi', '0 20px 48px', [0, 20, 48, 0.2]],
  ];
  const isFlutter = () => prefs.platform === 'dart';
  const actions = new Map();
  let actionId = 0;
  const act = (text, label) => {
    const id = `a${actionId++}`;
    actions.set(id, [text, label]);
    return `data-act="${id}"`;
  };

  function renderFoundation() {
    actions.clear();
    actionId = 0;
    const t = FMS.theme;
    const set = isDark() ? t.dark : t.light;
    const fl = isFlutter();
    const shade = (a, b) => (T.contrast(b, a) >= 4.5 ? b : T.contrast('#ffffff', a) >= 4.5 ? '#ffffff' : '#000000');
    $('ramp').innerHTML = t.ramp
      .map(s => `<button type="button" style="background:${s.hex};color:${shade(s.hex, t.palette.deep)}" ${act(fl ? T.dart(s.hex) : s.hex, `Brand ${s.step}`)}>${s.step}<small>${s.hex}</small></button>`)
      .join('');
    $('roles').innerHTML = ROLES.map(([key, name, role]) => {
      const code = fl ? (role ? `colorScheme.${role}` : `FmsTheme.${key}`) : `var(--fms-${key})`;
      return `<button type="button" ${act(code, name)}><i style="background:${set[key]}"></i><span><b>${name}</b><code>${code}</code></span></button>`;
    }).join('');
    $('type').innerHTML = TYPE.map(([name, size, lh, w, ls, text]) => {
      const css = `font: ${w} ${size}px/${lh} var(--fms-font);${ls ? ` letter-spacing: ${ls}em;` : ''}`;
      const flutterWeight = Math.round(w / 100) * 100;
      const dart = `TextStyle(fontSize: ${size}, height: ${lh}, fontWeight: FontWeight.w${flutterWeight}${ls ? `, letterSpacing: ${+(ls * size).toFixed(2)}` : ''})`;
      return `<button type="button" ${act(fl ? dart : css, name)}><span>${name}, ${size} px</span><b style="font:${w} clamp(${Math.min(size, 30)}px, ${size / 11}vw, ${size}px)/${lh} var(--fms-font);letter-spacing:${ls}em">${text}</b></button>`;
    }).join('');
    $('space').innerHTML = [4, 8, 12, 16, 24, 32, 48, 64].map(v => `<button type="button" ${act(fl ? `SizedBox(height: ${v})` : `${v}px`, `Spasi ${v}`)}>${v} px<i style="width:${(v / 64) * 100}%"></i></button>`).join('');
    const r = t.radius;
    $('radii').innerHTML = [['Kecil', Math.round(r / 2)], ['Dasar', r], ['Besar', Math.round(r * 1.6)], ['Penuh', 999]]
      .map(([name, v]) => `<button type="button" ${act(fl ? `BorderRadius.circular(${v})` : `${v}px`, `Radius ${name.toLowerCase()}`)}><i style="border-top-left-radius:${v}px"></i><span>${name}<br><code>${v} px</code></span></button>`)
      .join('');
    const deep = t.palette.deep;
    const alpha = a => `color-mix(in srgb, ${deep} ${Math.round(a * 100)}%, transparent)`;
    $('lifts').innerHTML = LIFTS.map(([name, label, v]) => {
      const css = v ? `box-shadow: ${v[0]} ${v[1]}px ${v[2]}px ${alpha(v[3])};` : 'box-shadow: none;';
      const dart = v ? `BoxShadow(color: ${T.dart(deep)}.withValues(alpha: ${v[3]}), offset: const Offset(${v[0]}, ${v[1]}), blurRadius: ${v[2]})` : 'boxShadow: null';
      const look = v ? (isDark() ? `background:var(--fms-subtle);box-shadow:${v[0]} ${v[1]}px ${v[2]}px rgb(0 0 0 / ${v[3] * 3})` : css) : 'outline:1px solid var(--fms-line)';
      return `<button type="button" ${act(fl ? dart : css, `Elevasi ${name.toLowerCase()}`)}><i style="${look}"></i><span>${name}<br><code>${label}</code></span></button>`;
    }).join('');
    $('icons').innerHTML = ICON.LIST.map(x => `<button type="button" ${act(fl ? `Icon(Icons.${x.flutter})` : ICON.source(x.id), `Ikon ${x.id}`)}>${ICON.svg(x.id)}${x.id}</button>`).join('');
  }
  document.addEventListener('click', e => {
    const id = e.target.closest?.('[data-act]')?.dataset.act;
    if (id && actions.has(id)) copy(...actions.get(id));
  });

  /* ---------- motion lab ---------- */
  const curve = $('curve');
  const curveParts = {
    one: make('path', { stroke: '#fff', 'stroke-opacity': 0.35, 'stroke-dasharray': '3 7', 'stroke-width': 2, fill: 'none' }, curve),
    base: make('path', { stroke: '#fff', 'stroke-opacity': 0.35, 'stroke-width': 2, fill: 'none' }, curve),
    line: make('path', { fill: 'none', 'stroke-width': 7, 'stroke-linecap': 'round', 'stroke-linejoin': 'round' }, curve),
    a: make('text', { fill: '#fff', 'font-size': 14 }, curve),
    b: make('text', { fill: '#fff', 'font-size': 14, 'text-anchor': 'end' }, curve),
  };
  function drawCurve() {
    const w = curve.clientWidth;
    const h = curve.clientHeight;
    if (!w) return;
    const m = FMS.theme.motion;
    const y = v => h - 34 - (v / 1.35) * (h - 44);
    const span = Math.max(0.9, m.settle / 1000);
    const pts = Array.from({ length: 121 }, (_, i) => `${((i / 120) * w).toFixed(1)} ${y(m.at((i / 120) * span)).toFixed(1)}`);
    put(curveParts.one, { d: `M0 ${y(1)}H${w}` });
    put(curveParts.base, { d: `M0 ${y(0)}H${w}` });
    put(curveParts.line, { d: `M${pts.join('L')}`, stroke: FMS.theme.palette.bright });
    put(curveParts.a, { x: 0, y: h - 8 });
    put(curveParts.b, { x: w, y: h - 8 });
    curveParts.a.textContent = '0 ms';
    curveParts.b.textContent = `${Math.round(span * 1000)} ms`;
    $('motion-note').textContent = `Durasi ${FMS.state.duration} ms, pantulan ${Math.round(FMS.state.bounce * 100)}%, tenang setelah ${m.settle} ms. Di Web memakai linear(), di Flutter SpringDescription.withDurationAndBounce atau Cubic.`;
  }
  function race() {
    const ball = $('ball');
    ball.classList.remove('go');
    void ball.offsetWidth;
    ball.classList.add('go');
  }
  $('replay').onclick = race;
  const setFeel = radios($('feel'), FMS.state.bounce, v => {
    FMS.set({ bounce: +v });
    race();
  });

  /* ---------- downloads ---------- */
  const kitCss = () => `${T.toCss(FMS.theme)}\n${CATALOG.map(c => `/* ${c.name} */\n${c.css}`).join('\n\n')}\n`;
  const kitJs = () => `${T.HEAD}\n${CATALOG.filter(c => c.js).map(c => `\n/* ${c.name} */\n(() => {\n${jsBody(c)}\n})();`).join('\n')}\n`;
  const kitDart = () => T.bakeDart(T.bundleDart([T.toFlutter(FMS.theme), ...CATALOG.map(c => c.dart)]), FMS.theme, prefs.materialUi);
  window.FMS_KIT = { css: kitCss, js: kitJs, dart: kitDart, source, jsBody, runnable };

  const SAVES = [
    ['fms.css', kitCss],
    ['fms.js', kitJs],
    ['fms_ui.dart', kitDart],
  ];
  $('saves').innerHTML = SAVES.map(([name], i) => `<button class="btn" type="button" data-save="${i}">${ICON.svg('download')}${name}</button>`).join('');
  // Asked for once at load, because the answer can take a while. null means a plain browser download.
  const bridge = window.claude?.use ? Promise.resolve(window.claude.use('downloads')).catch(() => null) : null;
  $('saves').addEventListener('click', async e => {
    const b = e.target.closest('[data-save]');
    if (!b) return;
    const [filename, text] = SAVES[b.dataset.save];
    const data = text();
    if (bridge) {
      const downloads = await bridge;
      if (!downloads) return void copy(data, filename);
      try {
        await downloads.save({ filename, data });
        snack(`${filename} diunduh`);
      } catch {
        snack(`${filename} belum diunduh. Klik lagi untuk mencoba.`);
      }
      return;
    }
    const url = URL.createObjectURL(new Blob([data], { type: 'text/plain' }));
    Object.assign(document.createElement('a'), { href: url, download: filename }).click();
    setTimeout(() => URL.revokeObjectURL(url), 4000);
  });
  $('copy-license').onclick = () => copy($('license-text').textContent, 'Teks lisensi');

  /* ---------- light / dark ---------- */
  const paintMode = () => ($('mode').innerHTML = ICON.svg(isDark() ? 'sun' : 'moon'));
  $('mode').onclick = () => FMS.set({ mode: isDark() ? 'light' : 'dark' });
  new MutationObserver(() => {
    paintMode();
    renderFoundation();
  }).observe(root, { attributes: true, attributeFilter: ['data-theme'] });
  matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => {
    paintMode();
    renderFoundation();
  });

  /* ---------- keep everything in step with the theme ---------- */
  function syncPanel() {
    const { state, theme } = FMS;
    setSwatch(state.brand ? 'custom' : state.palette);
    $('brand-pick').value = theme.palette.brand;
    if (document.activeElement !== $('brand-hex')) {
      $('brand-hex').value = theme.palette.brand;
      $('brand-hex').setAttribute('aria-invalid', false);
    }
    const ratio = T.contrast(theme.light['on-brand'], theme.light.brand);
    $('brand-note').textContent = `Teks di atasnya ${theme.light['on-brand'] === '#ffffff' ? 'putih' : 'gelap'}, kontras ${ratio.toFixed(1).replace('.', ',')} : 1`;
    $('r-radius').value = state.radius;
    $('r-bounce').value = state.bounce;
    $('r-duration').value = state.duration;
    $('o-radius').textContent = `${state.radius} px`;
    $('o-bounce').textContent = `${Math.round(state.bounce * 100)}%`;
    $('o-duration').textContent = `${state.duration} ms`;
    setFeel(state.bounce);
  }
  let late;
  addEventListener('fms:theme', () => {
    drawLetters();
    syncPanel();
    drawCurve();
    clearTimeout(late);
    late = setTimeout(() => {
      renderFoundation();
      renderThemeCode();
      if (detail.open && tab !== 'guide') renderTab();
    }, 120);
  });

  /* ---------- start ---------- */
  buildGallery();
  syncPlatform();
  syncPanel();
  paintMode();
  renderThemeCode();
  const watch = new ResizeObserver(() => {
    drawLetters();
    drawCurve();
  });
  watch.observe($('letter-f'));
  watch.observe(curve);
  drawLetters();
  fromHash();
  if (!calm.matches) setTimeout(letterM.pluck, 700);
})();
