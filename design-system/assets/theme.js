/*! FMS Design System | MIT License | (c) 2026 FMS Projects */
/* Theme engine: turns one brand color + radius + spring into tokens for Web, Tailwind, Flutter and JSON. */
(function (global) {
  'use strict';

  const clamp = (v, min, max) => Math.min(max, Math.max(min, v));

  /* ---------- color math (sRGB <-> OKLCH) ---------- */
  const toLinear = v => (v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4);
  const toGamma = v => (v <= 0.0031308 ? v * 12.92 : 1.055 * v ** (1 / 2.4) - 0.055);

  function parseHex(hex) {
    let h = String(hex).trim().replace(/^#/, '');
    if (/^[0-9a-f]{3}$/i.test(h)) h = [...h].map(x => x + x).join('');
    if (!/^[0-9a-f]{6}$/i.test(h)) return null;
    return [0, 2, 4].map(i => parseInt(h.slice(i, i + 2), 16) / 255);
  }

  const toHex = rgb => '#' + rgb.map(v => Math.round(clamp(v, 0, 1) * 255).toString(16).padStart(2, '0')).join('');

  function hexToLch(hex) {
    const [r, g, b] = parseHex(hex).map(toLinear);
    const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    const L = 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s;
    const A = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s;
    const B = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s;
    return { l: L, c: Math.hypot(A, B), h: ((Math.atan2(B, A) * 180) / Math.PI + 360) % 360 };
  }

  function lchToLinear(L, C, H) {
    const a = C * Math.cos((H * Math.PI) / 180);
    const b = C * Math.sin((H * Math.PI) / 180);
    const l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3;
    const m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3;
    const s = (L - 0.0894841775 * a - 1.291485548 * b) ** 3;
    return [
      4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
      -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
      -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
    ];
  }

  /* Lowers chroma until the color fits sRGB, so hue and lightness stay put. */
  function lchToHex(l, c, h) {
    const fits = v => v.every(x => x >= -0.0005 && x <= 1.0005);
    if (!fits(lchToLinear(l, c, h))) {
      let lo = 0;
      let hi = c;
      for (let i = 0; i < 18; i++) {
        const mid = (lo + hi) / 2;
        if (fits(lchToLinear(l, mid, h))) lo = mid;
        else hi = mid;
      }
      c = lo;
    }
    return toHex(lchToLinear(l, c, h).map(v => toGamma(clamp(v, 0, 1))));
  }

  const luminance = hex => {
    const [r, g, b] = parseHex(hex).map(toLinear);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  };

  function contrast(a, b) {
    const [x, y] = [luminance(a), luminance(b)].sort((p, q) => q - p);
    return (x + 0.05) / (y + 0.05);
  }

  /* ---------- presets ---------- */
  const PALETTES = [
    { id: 'cabai', name: 'Cabai', brand: '#d6330f', bright: '#ff6242', deep: '#3b0c04' },
    { id: 'jambu', name: 'Jambu', brand: '#d3245c', bright: '#ff86a5', deep: '#43081e' },
    { id: 'manggis', name: 'Manggis', brand: '#9b1f8c', bright: '#ef93dd', deep: '#380833' },
    { id: 'nila', name: 'Nila', brand: '#3f3fd4', bright: '#a5b0ff', deep: '#14124a' },
    { id: 'laut', name: 'Laut', brand: '#1b4b91', bright: '#8bb8f5', deep: '#0b2145' },
    { id: 'banda', name: 'Banda', brand: '#00718f', bright: '#4fd0f2', deep: '#032a38' },
    { id: 'pandan', name: 'Pandan', brand: '#1f7a37', bright: '#8fdf6a', deep: '#0c2f14' },
    { id: 'kunyit', name: 'Kunyit', brand: '#ffb800', bright: '#ffc527', deep: '#2f1c00' },
  ];

  /* ---------- two styles, one set of settings ---------- */
  const STYLES = {
    global: {
      palette: 'kunyit', brand: null,
      radius: 14, buttonRadius: null, fieldRadius: null, boxRadius: null, smallRadius: null,
      buttonHeight: 48, buttonPad: 22,
      fieldHeight: 56, fieldPad: 17, field: 'filled', label: 'inside',
      boxPad: 18, line: 2, shadow: 100,
      cellHeight: 50, cellPad: 16,
      control: 28, chipHeight: 44,
      text: 16, gap: 10, space: 4,
      motion: 'full', bounce: 0.4, duration: 450,
    },
    corporate: {
      palette: 'laut', brand: null,
      radius: 6, buttonRadius: null, fieldRadius: null, boxRadius: null, smallRadius: null,
      buttonHeight: 40, buttonPad: 16,
      fieldHeight: 40, fieldPad: 12, field: 'outlined', label: 'top',
      boxPad: 16, line: 1, shadow: 60,
      cellHeight: 40, cellPad: 12,
      control: 18, chipHeight: 32,
      text: 15, gap: 8, space: 4,
      motion: 'calm', bounce: 0.4, duration: 450,
    },
  };
  const DEFAULTS = STYLES.global;

  /* What each style adds that is not a setting: font weights, and which color marks a selected item or a focused field. */
  const TRAITS = {
    global: { heavy: 800, bold: 700, semi: 600, ring: 3, pick: ['brand', 'on-brand'], focus: 'ink', tint: 1 },
    corporate: { heavy: 600, bold: 600, semi: 500, ring: 2, pick: ['brand-soft', 'brand-text'], focus: 'brand-text', tint: 0.4 },
  };

  /* Every setting with its limits. `css` is the custom property, `from` fills a value that is left empty. */
  const SETTINGS = [
    { key: 'buttonHeight', css: 'button-h', group: 'button', name: 'Tinggi', min: 28, max: 64 },
    { key: 'buttonPad', css: 'button-pad', group: 'button', name: 'Padding', min: 6, max: 48 },
    { key: 'buttonRadius', css: 'button-radius', group: 'button', name: 'Rounded', min: 0, max: 32, from: s => s.radius },
    { key: 'fieldHeight', css: 'field-h', group: 'field', name: 'Tinggi', min: 30, max: 72 },
    { key: 'fieldPad', css: 'field-pad', group: 'field', name: 'Padding', min: 6, max: 32 },
    { key: 'fieldRadius', css: 'field-radius', group: 'field', name: 'Rounded', min: 0, max: 36, from: s => s.radius },
    { key: 'boxPad', css: 'box-pad', group: 'box', name: 'Padding', min: 8, max: 40 },
    { key: 'boxRadius', css: 'box-radius', group: 'box', name: 'Rounded', min: 0, max: 44, from: s => Math.round(s.radius * 1.5) },
    { key: 'cellHeight', css: 'cell-h', group: 'cell', name: 'Tinggi baris', min: 28, max: 72 },
    { key: 'cellPad', css: 'cell-pad', group: 'cell', name: 'Padding', min: 4, max: 32 },
    { key: 'control', css: 'check', group: 'small', name: 'Ukuran checkbox', min: 16, max: 36 },
    { key: 'chipHeight', css: 'chip-h', group: 'small', name: 'Tinggi chip', min: 24, max: 52 },
    { key: 'smallRadius', css: 'small-radius', group: 'small', name: 'Rounded', min: 0, max: 18, from: s => Math.round(s.radius * 0.6) },
    { key: 'text', css: 'text', group: 'base', name: 'Ukuran huruf', min: 13, max: 20 },
    { key: 'gap', css: 'gap', group: 'base', name: 'Jarak', min: 4, max: 24 },
    { key: 'space', css: 'space', group: 'base', name: 'Langkah utilitas', min: 2, max: 8 },
    { key: 'line', css: 'line-w', group: 'base', name: 'Tebal garis', min: 0, max: 4 },
    { key: 'radius', css: 'radius', group: 'base', name: 'Rounded dasar', min: 0, max: 28 },
  ];
  const CHOICES = { field: ['filled', 'outlined'], label: ['inside', 'top'], motion: ['full', 'calm'] };

  /* Compact, normal and roomy are only shortcuts: they write the settings above. */
  const DENSITY = { compact: 0.86, normal: 1, roomy: 1.14 };
  function density(style, id) {
    const sized = ['buttonHeight', 'buttonPad', 'fieldHeight', 'fieldPad', 'boxPad', 'cellHeight', 'cellPad', 'chipHeight', 'gap'];
    return Object.fromEntries(sized.map(key => [key, Math.round((STYLES[style][key] * DENSITY[id]) / 2) * 2 || 1]).map(([key, v]) => [key, id === 'normal' ? STYLES[style][key] : v]));
  }

  /* Keeps only known settings, inside their limits. Anything else falls back to the style. */
  function clean(input, style = 'global') {
    input ??= {};
    const out = {};
    for (const { key, min, max, from } of SETTINGS) {
      if (Number.isFinite(input[key])) out[key] = clamp(input[key], min, max);
      else if (from && input[key] === null) out[key] = null;
    }
    for (const [key, list] of Object.entries(CHOICES)) if (list.includes(input[key])) out[key] = input[key];
    for (const [key, min, max] of [['shadow', 0, 200], ['bounce', 0, 0.7], ['duration', 200, 900]]) if (Number.isFinite(input[key])) out[key] = clamp(input[key], min, max);
    if (PALETTES.some(p => p.id === input.palette)) out.palette = input.palette;
    if (input.brand && parseHex(input.brand)) out.brand = toHex(parseHex(input.brand));
    return { ...STYLES[style], ...out };
  }

  /* Lightness where a hue looks most vivid: yellow peaks high, blue peaks low. */
  const vividLightness = h => 0.74 + 0.1 * Math.cos(((h - 95) * Math.PI) / 180);

  function resolveBrand(state) {
    if (state.brand && parseHex(state.brand)) {
      const brand = toHex(parseHex(state.brand));
      const { c, h } = hexToLch(brand);
      return {
        id: 'custom',
        name: 'Warna sendiri',
        brand,
        bright: lchToHex(vividLightness(h), clamp(c, 0.02, 0.19), h),
        deep: lchToHex(0.24, Math.min(c, 0.085), h),
      };
    }
    return PALETTES.find(p => p.id === state.palette) || PALETTES[0];
  }

  const STEPS = [50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950];
  const STEP_L = [0.978, 0.95, 0.9, 0.84, 0.765, 0.685, 0.6, 0.51, 0.42, 0.33, 0.24];
  const STEP_C = [0.12, 0.26, 0.5, 0.76, 0.94, 1, 1, 0.9, 0.74, 0.56, 0.4];

  function ramp(brand) {
    const { c, h } = hexToLch(brand);
    return STEPS.map((step, i) => ({ step, hex: lchToHex(STEP_L[i], Math.max(c, 0.012) * STEP_C[i], h) }));
  }

  /* Walks lightness until the text color reaches the wanted contrast on the background. */
  function readable(hex, background, target, direction) {
    const { l, c, h } = hexToLch(hex);
    let out = hex;
    for (let i = 0; i <= 60 && contrast(out, background) < target; i++) out = lchToHex(clamp(l + direction * i * 0.012, 0.05, 0.99), c, h);
    return out;
  }

  /* ---------- spring ---------- */
  /* Finds the cubic-bezier(.34, y, .64, 1) whose peak matches the spring's overshoot. */
  function cubicY(peak) {
    const top = y => {
      let max = 1;
      for (let t = 0; t <= 1; t += 0.002) max = Math.max(max, 3 * t * (1 - t) ** 2 * y + 3 * t * t * (1 - t) + t ** 3);
      return max;
    };
    let lo = 1;
    let hi = 5;
    for (let i = 0; i < 24; i++) {
      const mid = (lo + hi) / 2;
      if (top(mid) < peak) lo = mid;
      else hi = mid;
    }
    return +hi.toFixed(2);
  }

  /* Same model as Flutter's SpringDescription.withDurationAndBounce. */
  function spring(bounce, duration) {
    const w = (2 * Math.PI) / (duration / 1000);
    const z = clamp(1 - bounce, 0.05, 1);
    const wd = w * Math.sqrt(1 - z * z);
    const at = t => (z >= 0.9999 ? 1 - Math.exp(-w * t) * (1 + w * t) : 1 - Math.exp(-z * w * t) * (Math.cos(wd * t) + ((z * w) / wd) * Math.sin(wd * t)));
    let settle = 0;
    for (let t = 0; t < 4; t += 0.005) if (Math.abs(1 - at(t)) > 0.004) settle = t;
    settle += 0.01;
    const count = Math.round(clamp(settle * 34, 14, 42));
    const points = Array.from({ length: count + 1 }, (_, i) => at((settle * i) / count));
    points[0] = 0;
    points[count] = 1;
    const peak = z >= 0.9999 ? 1 : 1 + Math.exp((-Math.PI * z) / Math.sqrt(1 - z * z));
    return {
      at,
      settle: Math.round(settle * 1000),
      css: `linear(${points.map(p => +p.toFixed(3)).join(', ')})`,
      overshoot: cubicY(peak),
    };
  }

  /* Value of cubic-bezier(x1, y1, x2, y2) at time x. */
  function bezier(x1, y1, x2, y2) {
    const axis = (a, b, t) => 3 * a * t * (1 - t) ** 2 + 3 * b * t * t * (1 - t) + t ** 3;
    return x => {
      let [lo, hi] = [0, 1];
      for (let i = 0; i < 30; i++) {
        const mid = (lo + hi) / 2;
        if (axis(x1, x2, mid) < x) lo = mid;
        else hi = mid;
      }
      return axis(y1, y2, hi);
    };
  }

  /* ---------- tokens ---------- */
  const CALM = [0.2, 0, 0, 1];
  function build(state = {}) {
    const style = STYLES[state.style] ? state.style : 'global';
    const s = { ...STYLES[style], ...state, style };
    const trait = TRAITS[style];
    const p = resolveBrand(s);
    const { c, h } = hexToLch(p.brand);
    const tint = (Math.min(c, 0.2) / 0.2) * trait.tint;
    const steps = ramp(p.brand);
    const step = n => steps.find(x => x.step === n).hex;
    const on = bg => (contrast('#ffffff', bg) >= 4.5 ? '#ffffff' : p.deep);
    const neutral = (l, k) => lchToHex(l, k * tint, h);

    const light = {
      brand: p.brand,
      'on-brand': on(p.brand),
      'brand-soft': step(100),
      'brand-text': readable(p.brand, step(100), 4.8, -1),
      ink: neutral(0.225, 0.042),
      muted: neutral(0.49, 0.034),
      surface: '#ffffff',
      subtle: neutral(0.974, 0.01),
      line: neutral(0.9, 0.018),
      edge: neutral(0.62, 0.03),
      success: '#16794a',
      warning: '#9a5700',
      danger: '#c8232c',
      info: '#1d5fb8',
    };
    const dark = {
      brand: p.bright,
      'on-brand': p.deep,
      'brand-soft': lchToHex(0.335, 0.075 * (Math.min(c, 0.2) / 0.2), h),
      'brand-text': readable(p.bright, neutral(0.335, 0.075), 4.8, 1),
      ink: neutral(0.965, 0.012),
      muted: neutral(0.76, 0.028),
      surface: neutral(0.215, 0.03),
      subtle: neutral(0.265, 0.036),
      line: neutral(0.37, 0.04),
      edge: neutral(0.6, 0.04),
      success: '#5fd697',
      warning: '#ffc65c',
      danger: '#ff8f87',
      info: '#8ab8ff',
    };
    /* Same components, placed on the vivid brand field. */
    const bright = {
      ...light,
      brand: p.deep,
      'on-brand': p.bright,
      'brand-soft': lchToHex(clamp(hexToLch(p.bright).l + 0.09, 0, 0.95), hexToLch(p.bright).c * 0.6, h),
      'brand-text': p.deep,
      ink: p.deep,
      muted: readable(p.deep, p.bright, 4.6, 0),
      line: lchToHex(hexToLch(p.bright).l - 0.12, hexToLch(p.bright).c * 0.8, h),
      edge: p.deep,
    };
    /* Calm keeps every change visible but short, and turns the decoration off. */
    const motion = spring(s.bounce, s.duration);
    motion.curve = [0.34, motion.overshoot, 0.64, 1];
    if (s.motion === 'calm') {
      const settle = Math.round(s.duration * 0.4);
      const ease = bezier(...CALM);
      Object.assign(motion, { settle, css: 'cubic-bezier(.2, 0, 0, 1)', curve: CALM, at: t => ease(clamp(t / (settle / 1000), 0, 1)) });
    }
    return { state: s, style, trait, palette: p, ramp: steps, light, dark, bright, motion, radius: s.radius, font: '"Plus Jakarta Sans", system-ui, sans-serif', size: sizes(s, trait, motion), links: links(s, trait) };
  }

  const px = v => `${+v.toFixed(2)}px`;
  const shade = v => (v ? `0 ${Math.round(0.18 * v)}px ${Math.round(0.4 * v)}px rgb(0 0 0 / ${Math.round(16 * Math.min(1, 0.4 + v / 160))}%)` : '0 0 #0000');

  /* Sizes and motion. A radius that follows the base stays out, so --fms-radius alone still moves everything. */
  function sizes(s, trait, motion) {
    const out = {};
    for (const { key, css } of SETTINGS) if (s[key] !== null) out[css] = px(s[key]);
    return {
      ...out,
      heavy: trait.heavy,
      bold: trait.bold,
      semi: trait.semi,
      ring: px(trait.ring),
      shadow: shade(s.shadow),
      label: s.label === 'inside' ? 'absolute' : 'static',
      inside: s.label === 'inside' ? 1 : 0,
      motion: s.motion === 'full' ? 1 : 0,
      dur: `${motion.settle}ms`,
      spring: motion.css,
    };
  }

  /* Tokens that point at another color, so they follow light and dark by themselves. */
  function links(s, trait) {
    return {
      field: s.field === 'outlined' ? 'surface' : 'subtle',
      'field-line': s.field === 'outlined' ? 'edge' : null,
      focus: trait.focus,
      pick: trait.pick[0],
      'on-pick': trait.pick[1],
    };
  }

  /* ---------- exports ---------- */
  const VERSION = '2.1.0';
  const NOTICE = `FMS Design System v${VERSION} | MIT License | (c) 2026 FMS Projects`;
  const HEAD = `/*! ${NOTICE} */`;
  const DART_HEAD = `// ${NOTICE}`;
  const dart = hex => `Color(0xFF${hex.slice(1).toUpperCase()})`;
  const declare = (set, pad) => Object.entries(set).map(([k, v]) => `${pad}--fms-${k}: ${v};`).join('\n');
  const linked = t => Object.fromEntries(Object.entries(t.links).map(([k, v]) => [k, v ? `var(--fms-${v})` : 'transparent']));

  /* A compact style still needs targets a finger can hit, and 16px stops iPhones from zooming into a field. */
  const touch = t => {
    const s = t.state;
    const up = { text: Math.max(s.text, 16), 'button-h': Math.max(s.buttonHeight, 44), 'field-h': Math.max(s.fieldHeight, 44), 'cell-h': Math.max(s.cellHeight, 46), 'chip-h': Math.max(s.chipHeight, 38), check: Math.max(s.control, 22) };
    const changed = Object.entries(up).filter(([k, v]) => t.size[k] !== px(v)).map(([k, v]) => [k, px(v)]);
    return changed.length ? `\n@media (pointer: coarse) {\n  :root {\n${declare(Object.fromEntries(changed), '    ')}\n  }\n}\n` : '';
  };

  function toCss(t) {
    return `${HEAD}
/* Font, opsional. Pasang di <head>:
   <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400..800&display=swap"> */
:root {
  color-scheme: light;
${declare(t.light, '  ')}
${declare(linked(t), '  ')}
${declare(t.size, '  ')}
  --fms-font: ${t.font};
}

:root[data-theme="dark"] {
  color-scheme: dark;
${declare(t.dark, '  ')}
}

@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    color-scheme: dark;
${declare(t.dark, '    ')}
  }
}
${touch(t)}
body {
  background: var(--fms-surface);
  color: var(--fms-ink);
  font-family: var(--fms-font);
  font-size: var(--fms-text);
  line-height: 1.5;
}
`;
  }

  function toTailwind(t) {
    return `${toCss(t)}
/* Tailwind CSS v4. Tempel seluruh kode ini setelah @import "tailwindcss"; */
@theme inline {
  --spacing: var(--fms-space);
${Object.keys(t.light).map(k => `  --color-${k}: var(--fms-${k});`).join('\n')}
  --radius-fms: var(--fms-radius);
  --spacing-button: var(--fms-button-pad);
  --spacing-field: var(--fms-field-pad);
  --spacing-box: var(--fms-box-pad);
  --spacing-gap: var(--fms-gap);
  --ease-spring: var(--fms-spring);
  --font-sans: var(--fms-font);
}

/* Contoh: class="bg-brand text-on-brand rounded-fms px-button ease-spring" */
`;
  }

  function toScheme(set, brightness, pad = '  ') {
    const rows = {
      brightness: `Brightness.${brightness}`,
      primary: dart(set.brand),
      onPrimary: dart(set['on-brand']),
      primaryContainer: dart(set['brand-soft']),
      onPrimaryContainer: dart(set['brand-text']),
      secondary: dart(set.ink),
      onSecondary: dart(set.surface),
      error: dart(set.danger),
      onError: dart(brightness === 'light' ? '#ffffff' : '#3a0505'),
      surface: dart(set.surface),
      onSurface: dart(set.ink),
      onSurfaceVariant: dart(set.muted),
      surfaceContainerHighest: dart(set.subtle),
      outline: dart(set.muted),
      outlineVariant: dart(set.line),
    };
    return `ColorScheme(\n${Object.entries(rows).map(([k, v]) => `${pad}  ${k}: ${v},`).join('\n')}\n${pad})`;
  }

  /* Numbers a Flutter widget can read, in the order they are written. null follows the base radius. */
  const dartNumber = v => (Number.isInteger(v) ? `${v}` : `${v}`);
  function dartTokens(t) {
    const s = t.state;
    const cubic = c => `Cubic(${c.map(v => (Number.isInteger(v) ? v : +v.toFixed(2))).join(', ')})`;
    return {
      style: `FmsStyle.${t.style}`,
      radius: dartNumber(s.radius),
      ...Object.fromEntries(['buttonRadius', 'fieldRadius', 'boxRadius', 'smallRadius'].filter(k => s[k] !== null).map(k => [k, dartNumber(s[k])])),
      buttonHeight: s.buttonHeight,
      buttonPad: s.buttonPad,
      fieldHeight: s.fieldHeight,
      fieldPad: s.fieldPad,
      outlined: s.field === 'outlined',
      labelInside: s.label === 'inside',
      boxPad: s.boxPad,
      line: s.line,
      shadow: s.shadow / 100,
      cellHeight: s.cellHeight,
      cellPad: s.cellPad,
      control: s.control,
      chipHeight: s.chipHeight,
      text: s.text,
      gap: s.gap,
      space: s.space,
      lively: s.motion === 'full',
      duration: `Duration(milliseconds: ${s.motion === 'full' ? s.duration : Math.round(s.duration * 0.4)})`,
      spring: cubic(t.motion.curve),
      heavy: `FontWeight.w${t.trait.heavy}`,
      bold: `FontWeight.w${t.trait.bold}`,
      semi: `FontWeight.w${t.trait.semi}`,
      edgeLight: dart(t.light.edge),
      edgeDark: dart(t.dark.edge),
      english: false,
    };
  }

  function toFlutter(t, corporate) {
    const plain = corporate ?? (t.style === 'corporate' ? t : build({ style: 'corporate' }));
    const main = t.style === 'global' ? t : build({ style: 'global' });
    const a = dartTokens(main);
    const b = dartTokens(plain);
    const kind = v => (v.startsWith('FmsStyle') ? 'FmsStyle' : v.startsWith('Duration') ? 'Duration' : v.startsWith('Cubic') ? 'Curve' : v.startsWith('FontWeight') ? 'FontWeight' : v.startsWith('Color') ? 'Color' : /^(true|false)$/.test(v) ? 'bool' : 'double');
    const corner = ['buttonRadius', 'fieldRadius', 'boxRadius', 'smallRadius'];
    const plainKeys = Object.keys(a).filter(k => !corner.includes(k));
    const note = {
      style: 'Global atau Corporate.',
      radius: 'Sudut dasar. Sudut tombol, kolom, kotak, dan chip mengikutinya kalau tidak diisi.',
      buttonHeight: 'Tinggi dan padding tombol.',
      fieldHeight: 'Tinggi dan padding kolom isian.',
      outlined: 'Kolom isian bergaris, bukan terisi warna.',
      labelInside: 'Label di dalam kolom, bukan di atasnya.',
      boxPad: 'Padding kartu dan dialog.',
      line: 'Tebal garis.',
      shadow: 'Kekuatan bayangan, 0 sampai 2.',
      cellHeight: 'Tinggi baris tabel dan daftar.',
      control: 'Ukuran checkbox dan radio.',
      text: 'Ukuran huruf dasar.',
      space: 'Satu langkah jarak utilitas: `.p(4)` berarti 4 x space, sama dengan `p-4` di Web.',
      lively: 'Gerak penuh dengan pantulan dan hiasan. false berarti singkat dan tenang.',
      heavy: 'Tebal huruf judul, tombol, dan label.',
      edgeLight: 'Garis kolom isian di mode terang dan gelap.',
      english: 'Teks bawaan, nama bulan, dan format angka dalam bahasa Inggris.',
    };
    const literal = v => (/^[A-Z]\w+\(/.test(v) ? `const ${v}` : v);
    const args = set => Object.entries(set).map(([k, v]) => `${k}: ${literal(v)}`);
    return `${DART_HEAD}
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Dua gaya: Global yang penuh warna dan bergerak lincah, Corporate yang bersih dan padat.
enum FmsStyle { global, corporate }

/// Ukuran, sudut, garis, dan gerak yang dipakai semua widget FMS.
///
/// Seluruh aplikasi: \`FmsTheme.light(tokens: const FmsTokens(buttonPad: 28))\`.
/// Satu bagian: bungkus dengan \`FmsScope(tokens: ..., child: ...)\`.
@immutable
class FmsTokens extends ThemeExtension<FmsTokens> {
  const FmsTokens({
${plainKeys.map(k => `    this.${k} = ${literal(a[k])},`).join('\n')}
${corner.map(k => `    double? ${k}${a[k] ? ` = ${a[k]}` : ''},`).join('\n')}
  }) : ${corner.map(k => `_${k} = ${k}`).join(',\n       ')};

  /// Gaya Corporate. Ubah sebagian nilainya lewat \`.copyWith()\`.
  const FmsTokens.corporate()
    : this(
        ${args(b).join(',\n        ')},
      );

  /// Token yang berlaku di [context]. Tanpa tema FMS, nilainya gaya Global.
  static FmsTokens of(BuildContext context) =>
      Theme.of(context).extension<FmsTokens>() ?? const FmsTokens();

${plainKeys.map((k, i) => `${note[k] ? `${i ? '\n' : ''}  /// ${note[k]}\n` : ''}  final ${kind(String(a[k]))} ${k};`).join('\n')}
${corner.map(k => `  final double? _${k};`).join('\n')}

  double get buttonRadius => _buttonRadius ?? radius;
  double get fieldRadius => _fieldRadius ?? radius;
  double get boxRadius => _boxRadius ?? radius * 1.5;
  double get smallRadius => _smallRadius ?? radius * 0.6;

  bool get corporate => style == FmsStyle.corporate;

  /// Teks bawaan widget dalam bahasa yang dipilih.
  String say(String indonesia, String english) =>
      this.english ? english : indonesia;

  /// Angka dengan pemisah ribuan: 1.250,5 atau 1,250.5.
  String number(num value, {int decimals = 0}) {
    final List<String> parts = value.abs().toStringAsFixed(decimals).split('.');
    final String whole = parts.first.replaceAllMapped(
      RegExp(r'\\B(?=(\\d{3})+(?!\\d))'),
      (_) => english ? ',' : '.',
    );
    final String rest = parts.length > 1
        ? parts.last.replaceFirst(RegExp(r'0+$'), '')
        : '';
    return '\${value < 0 ? '-' : ''}$whole'
        '\${rest.isEmpty ? '' : (english ? '.' : ',')}$rest';
  }

  /// Nilai yang berbeda antara dua gaya, tapi bukan setelan.
  T by<T>(T global, T corporate) => this.corporate ? corporate : global;

  /// Ukuran huruf [size] di gaya Global. Judul besar mengecil di Corporate.
  double font(double size) {
    final double more = size - 16;
    return text + (corporate && more > 0 ? more * 0.4 : more);
  }

  /// Lama gerak: [ms] saat penuh, sekitar setengahnya saat tenang.
  Duration time(int ms) =>
      Duration(milliseconds: lively ? ms : (ms * 0.45).round());

  /// Skala saat ditekan. Gerak tenang tidak mengecil.
  double press(double scale) => lively ? scale : 1;

  Color edge(ColorScheme c) =>
      c.brightness == Brightness.dark ? edgeDark : edgeLight;

  /// Latar dan teks pilihan yang aktif: penuh di Global, lembut di Corporate.
  Color pick(ColorScheme c) => by(c.primary, c.primaryContainer);
  Color onPick(ColorScheme c) => by(c.onPrimary, c.onPrimaryContainer);

  /// Latar kolom isian.
  Color field(ColorScheme c) =>
      outlined ? c.surface : c.surfaceContainerHighest;

  /// Garis kolom isian: samar saat diam, tegas saat [active] atau [error].
  BorderSide fieldSide(
    ColorScheme c, {
    bool active = false,
    bool error = false,
  }) {
    if (error) return BorderSide(color: c.error, width: 2);
    if (active) return BorderSide(color: by(c.onSurface, c.primary), width: 2);
    return outlined ? BorderSide(color: edge(c), width: line) : BorderSide.none;
  }

  /// Ukuran yang cukup untuk jari. Dipakai otomatis di Android dan iOS.
  FmsTokens touch() => copyWith(
    text: math.max(text, 16),
    buttonHeight: math.max(buttonHeight, 44),
    fieldHeight: math.max(fieldHeight, 44),
    cellHeight: math.max(cellHeight, 46),
    chipHeight: math.max(chipHeight, 38),
    control: math.max(control, 22),
  );

  /// Bayangan kotak yang melayang, misalnya menu dan dialog.
  List<BoxShadow> lift([double level = 1]) => shadow == 0
      ? const <BoxShadow>[]
      : <BoxShadow>[
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.16 * (0.4 + shadow * 0.6).clamp(0, 1)),
            blurRadius: 40 * shadow * level,
            offset: Offset(0, 18 * shadow * level),
          ),
        ];

  @override
  FmsTokens copyWith({
${plainKeys.map(k => `    ${kind(String(a[k]))}? ${k},`).join('\n')}
${corner.map(k => `    double? ${k},`).join('\n')}
  }) => FmsTokens(
${plainKeys.map(k => `    ${k}: ${k} ?? this.${k},`).join('\n')}
${corner.map(k => `    ${k}: ${k} ?? _${k},`).join('\n')}
  );

  @override
  FmsTokens lerp(FmsTokens? other, double t) {
    if (other == null) return this;
    return (t < 0.5 ? this : other).copyWith(
      radius: lerpDouble(radius, other.radius, t),
      text: lerpDouble(text, other.text, t),
    );
  }
}

/// Memakai token lain untuk satu bagian layar saja.
class FmsScope extends StatelessWidget {
  const FmsScope({super.key, required this.tokens, required this.child});

  final FmsTokens tokens;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<ThemeExtension<dynamic>> all = theme.extensions.values.toList()
      ..removeWhere((ThemeExtension<dynamic> x) => x is FmsTokens)
      ..add(tokens);
    return Theme(data: theme.copyWith(extensions: all), child: child);
  }
}

/// Tema FMS. Pakai di MaterialApp:
/// \`MaterialApp(theme: FmsTheme.light(), darkTheme: FmsTheme.dark())\`, atau
/// \`FmsTheme.corporate()\` dan \`FmsTheme.corporate(Brightness.dark)\`.
abstract final class FmsTheme {
  /// Daftarkan font-nya di pubspec.yaml. Tanpa itu Flutter memakai font bawaan.
  static const String fontFamily = 'Plus Jakarta Sans';

  static const Color success = ${dart(main.light.success)};
  static const Color warning = ${dart(main.light.warning)};
  static const Color info = ${dart(main.light.info)};

  static const ColorScheme lightScheme = ${toScheme(main.light, 'light')};

  static const ColorScheme darkScheme = ${toScheme(main.dark, 'dark')};

  static const ColorScheme corporateLight = ${toScheme(plain.light, 'light')};

  static const ColorScheme corporateDark = ${toScheme(plain.dark, 'dark')};

  /// [touch] kosong berarti mengikuti perangkat: Android dan iOS memakai target sentuh 44 px.
  static ThemeData light({
    FmsTokens tokens = const FmsTokens(),
    bool? touch,
  }) => _build(lightScheme, tokens, touch);

  static ThemeData dark({FmsTokens tokens = const FmsTokens(), bool? touch}) =>
      _build(darkScheme, tokens, touch);

  static ThemeData corporate([
    Brightness brightness = Brightness.light,
    FmsTokens tokens = const FmsTokens.corporate(),
    bool? touch,
  ]) => _build(
    brightness == Brightness.dark ? corporateDark : corporateLight,
    tokens,
    touch,
  );

  static bool get _onPhone =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  static ThemeData _build(ColorScheme scheme, FmsTokens tokens, bool? touch) {
    final FmsTokens t = touch ?? _onPhone ? tokens.touch() : tokens;
    OutlinedBorder shape(double radius, [BorderSide side = BorderSide.none]) =>
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: side,
        );
    final BorderSide line = BorderSide(
      color: scheme.outlineVariant,
      width: t.line,
    );
    OutlineInputBorder field(BorderSide side) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(t.fieldRadius),
      borderSide: side,
    );
    final TextStyle label = TextStyle(
      fontWeight: t.bold,
      fontSize: t.text - 1,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: scheme.surface,
      // Heights come from the tokens; desktop must not shrink them again.
      visualDensity: VisualDensity.standard,
      dividerColor: scheme.outlineVariant,
      extensions: <ThemeExtension<dynamic>>[t],
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size(64, t.buttonHeight),
          padding: EdgeInsets.symmetric(horizontal: t.buttonPad),
          shape: shape(t.buttonRadius),
          textStyle: label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size(64, t.buttonHeight),
          padding: EdgeInsets.symmetric(horizontal: t.buttonPad),
          foregroundColor: scheme.onSurface,
          shape: shape(t.buttonRadius),
          side: line,
          textStyle: label,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        shape: shape(t.boxRadius, line),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.field(scheme),
        contentPadding: EdgeInsets.symmetric(
          horizontal: t.fieldPad,
          vertical: ((t.fieldHeight - t.text * 1.5) / 2).clamp(4, 40),
        ),
        border: field(t.fieldSide(scheme)),
        enabledBorder: field(t.fieldSide(scheme)),
        focusedBorder: field(t.fieldSide(scheme, active: true)),
        errorBorder: field(t.fieldSide(scheme, error: true)),
        focusedErrorBorder: field(t.fieldSide(scheme, error: true)),
      ),
    );
  }
}
`;
  }

  function toJson(t) {
    const color = set => Object.fromEntries(Object.entries(set).map(([k, v]) => [k, { $type: 'color', $value: v }]));
    return (
      JSON.stringify(
        {
          $description: NOTICE,
          style: { $type: 'string', $value: t.style },
          palette: Object.fromEntries(t.ramp.map(s => [s.step, { $type: 'color', $value: s.hex }])),
          light: color(t.light),
          dark: color(t.dark),
          size: Object.fromEntries(SETTINGS.map(x => [x.css, { $type: 'dimension', $value: px(t.state[x.key] ?? x.from(t.state)) }])),
          weight: { heavy: { $type: 'fontWeight', $value: t.trait.heavy }, bold: { $type: 'fontWeight', $value: t.trait.bold }, semi: { $type: 'fontWeight', $value: t.trait.semi } },
          motion: {
            style: { $type: 'string', $value: t.state.motion },
            duration: { $type: 'duration', $value: `${t.state.duration}ms` },
            bounce: { $type: 'number', $value: t.state.bounce },
            curve: { $type: 'cubicBezier', $value: t.motion.curve },
          },
          font: { sans: { $type: 'fontFamily', $value: ['Plus Jakarta Sans', 'system-ui', 'sans-serif'] } },
        },
        null,
        2
      ) + '\n'
    );
  }

  /* ---------- bake the active theme into copied snippets ---------- */
  function bakeWeb(code, t) {
    const values = { ...t.light, ...t.size, font: t.font };
    for (const [k, v] of Object.entries(t.links)) values[k] = v ? `var(--fms-${v}, ${t.light[v]})` : 'transparent';
    const bake = text => {
      let out = '';
      let from = 0;
      for (;;) {
        const at = text.indexOf('var(--fms-', from);
        if (at < 0) return out + text.slice(from);
        let end = at + 3;
        for (let depth = 0; ; end++) {
          if (text[end] === '(') depth++;
          else if (text[end] === ')' && !--depth) break;
        }
        const [, name, fallback] = text.slice(at, end + 1).match(/^var\(--fms-([\w-]+)(?:,\s*([\s\S]*))?\)$/);
        out += text.slice(from, at) + (fallback === undefined ? `var(--fms-${name})` : `var(--fms-${name}, ${name in values ? values[name] : bake(fallback)})`);
        from = end + 1;
      }
    };
    return bake(code);
  }

  /* ---------- one stylesheet out of base + Corporate rules ---------- */
  function parseCss(text) {
    const nodes = [];
    for (let i = 0; i < text.length; ) {
      const rest = text.slice(i);
      const gap = rest.match(/^\s+/)?.[0];
      if (gap) i += gap.length;
      else if (rest.startsWith('/*')) {
        const end = rest.indexOf('*/') + 2;
        nodes.push({ raw: rest.slice(0, end) });
        i += end;
      } else {
        const open = rest.indexOf('{');
        let end = open;
        for (let depth = 0; ; end++) {
          if (rest[end] === '{') depth++;
          else if (rest[end] === '}' && !--depth) break;
        }
        const selector = rest.slice(0, open).trim();
        const body = rest.slice(open + 1, end);
        nodes.push(selector.startsWith('@') ? { raw: rest.slice(0, end + 1), inner: /^@(media|container|supports)/.test(selector) ? parseCss(body) : [] } : { selector, lines: body.includes('\n'), rows: declarations(body) });
        i += end + 1;
      }
    }
    return nodes;
  }
  function declarations(body) {
    const rows = [];
    let depth = 0;
    let from = 0;
    const text = `${body.replace(/\/\*[\s\S]*?\*\//g, '').trim().replace(/;$/, '')};`;
    for (let i = 0; i < text.length; i++) {
      if (text[i] === '(') depth++;
      else if (text[i] === ')') depth--;
      else if (text[i] === ';' && !depth) {
        const row = text.slice(from, i).trim();
        const colon = row.indexOf(':');
        if (row) rows.push([row.slice(0, colon).trim(), row.slice(colon + 1).trim()]);
        from = i + 1;
      }
    }
    return rows;
  }
  const KIN = { 'line-height': 'font', top: 'inset', right: 'inset', bottom: 'inset', left: 'inset', align: 'place', justify: 'place', row: 'gap', column: 'gap' };
  const kin = name => (name.startsWith('--') ? name : KIN[name] ?? KIN[name.split('-')[0]] ?? name.split('-')[0]);
  const targets = selector =>
    selector.split(/,(?![^(]*\))/).map(one => {
      const plain = one.trim().replace(/::[\w-]+/g, '');
      const mid = (plain.match(/\.[\w-]+|\[[^\]]*\]|:(?!not|is|has|where)[\w-]+/g) || []).length;
      const tags = plain.replace(/\.[\w-]+|\[[^\]]*\]|:[\w-]+/g, ' ').match(/(?<![\w-])[a-z][\w-]*/gi) || [];
      const pseudo = one.match(/::[\w-]+/)?.[0] ?? '';
      return { weight: mid * 100 + tags.length + (pseudo ? 1 : 0), pseudo, tag: plain.split(/[\s>+~]+(?![^(]*\))/).at(-1).match(/^[a-z][\w-]*/i)?.[0] ?? '' };
    });

  /* Folds each Corporate rule into the base rule with the same selector. A rule that could lose to a later one stays at the end. */
  function mergeCss(base, over) {
    if (!over) return base;
    const nodes = parseCss(base);
    const tail = [];
    // Two rules can only compete for one element when their weight is equal and their last tag and pseudo-element agree.
    const meet = (a, b) => targets(a).some(x => targets(b).some(y => x.weight === y.weight && x.pseudo === y.pseudo && (!x.tag || !y.tag || x.tag === y.tag)));
    const clashes = (rule, list) => list.some(node => (node.inner ? clashes(rule, node.inner) : node.rows && meet(node.selector, rule.selector) && node.rows.some(([a]) => rule.rows.some(([b]) => kin(a) === kin(b)))));
    for (const rule of parseCss(over)) {
      if (rule.raw && !rule.inner) continue;
      const at = rule.rows ? nodes.findLastIndex(node => node.selector === rule.selector) : -1;
      if (at < 0 || clashes(rule, [...nodes.slice(at + 1), ...tail])) {
        tail.push(rule);
        continue;
      }
      const rows = nodes[at].rows;
      for (const [name, value] of rule.rows) {
        const place = rows.findIndex(row => row[0] === name);
        const last = place >= 0 && !rows.slice(place + 1).some(row => kin(row[0]) === kin(name));
        if (last) rows[place][1] = value;
        else {
          for (let i = rows.length; i--; ) if (rows[i][0] === name) rows.splice(i, 1);
          const names = rows.findLastIndex(row => row[0].startsWith('--'));
          rows.splice(name.startsWith('--') ? names + 1 : rows.length, 0, [name, value]);
        }
      }
    }
    const print = node => {
      if (node.raw) return node.raw;
      const rows = node.rows.map(([name, value]) => `${name}: ${value};`);
      return node.lines ? `${node.selector} {\n  ${rows.join('\n  ')}\n}` : `${node.selector} { ${rows.join(' ')} }`;
    };
    // The reduced-motion block stays last.
    const calm = nodes.findLastIndex(node => node.raw?.startsWith('@media (prefers-reduced-motion'));
    nodes.splice(calm < 0 ? nodes.length : calm, 0, ...tail);
    return nodes.map(print).join('\n');
  }
  const sheetOf = (item, style) => (style === 'corporate' ? mergeCss(item.css, item.corporate) : item.css);

  /* Only what differs from the style itself, as custom properties. */
  function toChanges(t) {
    const base = build({ ...STYLES[t.style], style: t.style });
    const diff = (a, b) => Object.fromEntries(Object.entries(a).filter(([k, v]) => b[k] !== v));
    const light = diff({ ...t.light, ...linked(t), ...t.size }, { ...base.light, ...linked(base), ...base.size });
    const dark = diff(t.dark, base.dark);
    if (!Object.keys(light).length) return `/* Semua masih bawaan gaya ${t.style === 'global' ? 'Global' : 'Corporate'}. Geser satu setelan, nilainya muncul di sini. */\n`;
    return `/* Taruh setelah ${t.style === 'global' ? 'fms.css' : 'fms-corporate.css'}.
   Satu bagian saja: ganti :root dengan .kelas. Satu elemen: pindahkan ke style="". */
:root {
${declare(light, '  ')}
}
${Object.keys(dark).length ? `:root[data-theme="dark"] {\n${declare(dark, '  ')}\n}\n@media (prefers-color-scheme: dark) {\n  :root:not([data-theme="light"]) {\n${declare(dark, '    ')}\n  }\n}\n` : ''}`;
  }

  /* The settings of the active style, ready for fms.config.json. Only what differs from the style itself. */
  function toConfig(t) {
    const base = STYLES[t.style];
    const changed = Object.fromEntries(Object.keys(base).filter(key => t.state[key] !== base[key]).map(key => [key, t.state[key]]));
    return JSON.stringify({ [t.style]: { palette: t.state.palette, ...changed } }, null, 2) + '\n';
  }

  /* Sizes and colors live in fms_theme.dart, so a widget only needs the right Material import. */
  function bakeDart(code, t, materialUi) {
    return materialUi ? code.replace("import 'package:flutter/material.dart';", "import 'package:material_ui/material_ui.dart';") : code;
  }

  /* Joins several Dart files into one: imports first and only once. */
  function bundleDart(sources) {
    const imports = new Set();
    const bodies = sources.map(source =>
      source
        .replace(DART_HEAD, '')
        .replace(/^import .*;\n/gm, line => {
          if (!line.includes("'fms_")) imports.add(line.trim());
          return '';
        })
        .trim()
    );
    const rank = line => (line.startsWith("import 'dart:") ? 0 : 1);
    const sorted = [...imports].sort((a, b) => rank(a) - rank(b) || a.localeCompare(b));
    const [core, packages] = [0, 1].map(r => sorted.filter(line => rank(line) === r).join('\n'));
    return `${DART_HEAD}\n${core}\n\n${packages}\n\n${bodies.join('\n\n')}\n`;
  }

  /* One script for all components. Each stays a function, so it can start again on elements added later. */
  function bundleJs(parts) {
    return `${HEAD}
/* Starts every component on the page. After adding elements, call FMS.mount() or FMS.mount(element). */
(() => {
if (typeof document === 'undefined') return; // imported on a server, where nothing can start
const parts = {
${parts.map(part => `
/* ${part.name} */
'${part.id}': document => {
${part.js}
},`).join('\n')}
};

/* Component scripts only touch document. This stand-in keeps them inside root and skips elements they already have. */
const seen = {};
const scope = (id, root) => ({
  createElement: tag => document.createElement(tag),
  querySelectorAll(selector) {
    const done = (seen[id + selector] ??= new WeakSet());
    const found = [...(root.matches?.(selector) ? [root] : []), ...root.querySelectorAll(selector)].filter(el => !done.has(el));
    for (const el of found) done.add(el);
    return found;
  },
});

window.FMS = {
  mount(root = document) {
    for (const [id, start] of Object.entries(parts)) {
      try {
        start(scope(id, root));
      } catch (error) {
        console.error(\`FMS \${id}:\`, error); // one broken markup must not stop the others
      }
    }
  },
};
FMS.mount();
})();
`;
  }

  const api = { VERSION, NOTICE, PALETTES, STYLES, TRAITS, SETTINGS, CHOICES, DENSITY, DEFAULTS, HEAD, DART_HEAD, build, clean, density, linked, declare, toConfig, toChanges, mergeCss, sheetOf, touch, sizes, ramp, spring, contrast, parseHex, toHex, hexToLch, lchToHex, toCss, toTailwind, toScheme, toFlutter, toJson, bakeWeb, bakeDart, bundleJs, bundleDart, dart };
  if (typeof module === 'object' && module.exports) module.exports = api;
  else global.FmsTheme = api;
})(typeof window === 'undefined' ? globalThis : window);
