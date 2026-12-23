/*! FMS Design System v1.0.0 | MIT License | (c) 2026 FMS Projects */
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
    { id: 'banda', name: 'Banda', brand: '#00718f', bright: '#4fd0f2', deep: '#032a38' },
    { id: 'pandan', name: 'Pandan', brand: '#1f7a37', bright: '#8fdf6a', deep: '#0c2f14' },
    { id: 'kunyit', name: 'Kunyit', brand: '#ffb800', bright: '#ffc527', deep: '#2f1c00' },
  ];

  const DEFAULTS = { palette: 'kunyit', brand: null, radius: 14, bounce: 0.4, duration: 450 };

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

  /* ---------- tokens ---------- */
  function build(state) {
    const s = { ...DEFAULTS, ...state };
    const p = resolveBrand(s);
    const { c, h } = hexToLch(p.brand);
    const tint = Math.min(c, 0.2) / 0.2;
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
      success: '#16794a',
      warning: '#9a5700',
      danger: '#c8232c',
    };
    const dark = {
      brand: p.bright,
      'on-brand': p.deep,
      'brand-soft': neutral(0.335, 0.075),
      'brand-text': readable(p.bright, neutral(0.335, 0.075), 4.8, 1),
      ink: neutral(0.965, 0.012),
      muted: neutral(0.76, 0.028),
      surface: neutral(0.215, 0.03),
      subtle: neutral(0.265, 0.036),
      line: neutral(0.37, 0.04),
      success: '#5fd697',
      warning: '#ffc65c',
      danger: '#ff8f87',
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
    };
    const motion = spring(s.bounce, s.duration);
    return { state: s, palette: p, ramp: steps, light, dark, bright, motion, radius: s.radius, font: '"Plus Jakarta Sans", system-ui, sans-serif' };
  }

  /* ---------- exports ---------- */
  const HEAD = '/*! FMS Design System v1.0.0 | MIT License | (c) 2026 FMS Projects */';
  const DART_HEAD = '// FMS Design System v1.0.0 | MIT License | (c) 2026 FMS Projects';
  const dart = hex => `Color(0xFF${hex.slice(1).toUpperCase()})`;
  const declare = (set, pad) => Object.entries(set).map(([k, v]) => `${pad}--fms-${k}: ${v};`).join('\n');

  function toCss(t) {
    return `${HEAD}
/* Font, opsional. Pasang di <head>:
   <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400..800&display=swap"> */
:root {
  color-scheme: light;
${declare(t.light, '  ')}
  --fms-radius: ${t.radius}px;
  --fms-dur: ${t.motion.settle}ms;
  --fms-spring: ${t.motion.css};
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

body {
  background: var(--fms-surface);
  color: var(--fms-ink);
  font-family: var(--fms-font);
}
`;
  }

  function toTailwind(t) {
    return `${toCss(t)}
/* Tailwind CSS v4. Tempel seluruh kode ini setelah @import "tailwindcss"; */
@theme inline {
${Object.keys(t.light).map(k => `  --color-${k}: var(--fms-${k});`).join('\n')}
  --radius-fms: var(--fms-radius);
  --ease-spring: var(--fms-spring);
  --font-sans: var(--fms-font);
}

/* Contoh: class="bg-brand text-on-brand rounded-fms duration-500 ease-spring" */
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

  function toFlutter(t) {
    return `${DART_HEAD}
import 'package:flutter/material.dart';

/// Tema FMS. Pakai di MaterialApp:
/// \`MaterialApp(theme: FmsTheme.light(), darkTheme: FmsTheme.dark())\`
abstract final class FmsTheme {
  static const double radius = ${t.radius};
  static const Duration duration = Duration(milliseconds: ${t.state.duration});
  static const Curve spring = Cubic(0.34, ${t.motion.overshoot}, 0.64, 1);

  /// Daftarkan font-nya di pubspec.yaml. Tanpa itu Flutter memakai font bawaan.
  static const String fontFamily = 'Plus Jakarta Sans';

  static const Color success = ${dart(t.light.success)};
  static const Color warning = ${dart(t.light.warning)};

  static const ColorScheme lightScheme = ${toScheme(t.light, 'light')};

  static const ColorScheme darkScheme = ${toScheme(t.dark, 'dark')};

  static ThemeData light() => _build(lightScheme);
  static ThemeData dark() => _build(darkScheme);

  static ThemeData _build(ColorScheme scheme) {
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        shape: shape.copyWith(side: BorderSide(color: scheme.outlineVariant)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide.none,
        ),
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
          $description: 'FMS Design System v1.0.0 | MIT License | (c) 2026 FMS Projects',
          palette: Object.fromEntries(t.ramp.map(s => [s.step, { $type: 'color', $value: s.hex }])),
          light: color(t.light),
          dark: color(t.dark),
          radius: { base: { $type: 'dimension', $value: `${t.radius}px` } },
          motion: {
            duration: { $type: 'duration', $value: `${t.state.duration}ms` },
            bounce: { $type: 'number', $value: t.state.bounce },
            curve: { $type: 'cubicBezier', $value: [0.34, t.motion.overshoot, 0.64, 1] },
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
    const values = { ...t.light, radius: `${t.radius}px`, dur: `${t.motion.settle}ms`, spring: t.motion.css, font: t.font };
    return code.replace(/var\(--fms-([a-z-]+),\s*((?:[^()]|\([^()]*\))+)\)/g, (all, name) => (name in values ? `var(--fms-${name}, ${values[name]})` : all));
  }

  function bakeDart(code, t, materialUi) {
    let out = code
      .replace(/this\.radius = [\d.]+/g, `this.radius = ${t.radius}`)
      .replace(/Cubic\(0\.34, [\d.]+, 0\.64, 1\)/g, `Cubic(0.34, ${t.motion.overshoot}, 0.64, 1)`);
    if (materialUi) out = out.replace("import 'package:flutter/material.dart';", "import 'package:material_ui/material_ui.dart';");
    return out;
  }

  /* Joins several Dart files into one: imports first and only once. */
  function bundleDart(sources) {
    const imports = new Set();
    const bodies = sources.map(source =>
      source
        .replace(DART_HEAD, '')
        .replace(/^import .*;\n/gm, line => {
          imports.add(line.trim());
          return '';
        })
        .trim()
    );
    const rank = line => (line.startsWith("import 'dart:") ? 0 : 1);
    const sorted = [...imports].sort((a, b) => rank(a) - rank(b) || a.localeCompare(b));
    const [core, packages] = [0, 1].map(r => sorted.filter(line => rank(line) === r).join('\n'));
    return `${DART_HEAD}\n${core}\n\n${packages}\n\n${bodies.join('\n\n')}\n`;
  }

  const api = { PALETTES, DEFAULTS, HEAD, DART_HEAD, build, ramp, spring, contrast, parseHex, toHex, hexToLch, lchToHex, toCss, toTailwind, toScheme, toFlutter, toJson, bakeWeb, bakeDart, bundleDart, dart };
  if (typeof module === 'object' && module.exports) module.exports = api;
  else global.FmsTheme = api;
})(typeof window === 'undefined' ? globalThis : window);
