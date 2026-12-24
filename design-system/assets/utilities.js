/*! FMS Design System | MIT License | (c) 2026 FMS Projects */
/* Utility classes: spacing, 12 columns, flex, grid, text, color, motion, ready-made layouts.
   Class names follow Tailwind and Bootstrap, values come from the FMS tokens.
   FMS_UTIL.css() writes the whole sheet, FMS_UTIL.only(html) writes just the classes in that HTML.
   Runs in the browser (window.FMS_UTIL) and in Node (require). */
(function (host, make) {
  if (typeof module === 'object' && module.exports) module.exports = make();
  else host.FMS_UTIL = make();
})(this, function () {
  'use strict';

  const BREAKPOINTS = [['sm', 640], ['md', 768], ['lg', 1024], ['xl', 1280], ['2xl', 1536]];
  const INFIX = { sm: 'sm', md: 'md', lg: 'lg', xl: 'xl', xxl: '2xl' }; // Bootstrap writes 2xl as xxl
  const STEPS = [0, 0.5, 1, 1.5, 2, 2.5, 3, 4, 5, 6, 7, 8, 10, 12, 16, 20, 24];
  const WIDE = [0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 16]; // steps that the full sheet also has per breakpoint
  const BOX = [0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 16, 20, 24, 32, 40, 48, 64, 80, 96];
  const range = (from, to) => Array.from({ length: to - from + 1 }, (_, i) => from + i);

  /* ---------- values ---------- */
  const SPACE = 'var(--fms-space, 4px)';
  const TEXT = 'var(--fms-text, 16px)';
  const RADIUS = 'var(--fms-radius, 14px)';
  const FONT = 'var(--fms-font, "Plus Jakarta Sans", system-ui, sans-serif)';
  const space = n => (!n ? '0' : n === 1 ? SPACE : `calc(${SPACE} * ${n})`);
  const text = n => (n ? `calc(${TEXT} ${n < 0 ? '-' : '+'} ${Math.abs(n)}px)` : TEXT);
  const LENGTH = /^[\d.]+(px|rem|em)$/;
  const percent = n => `${+(n * 100).toFixed(6)}%`;
  const COLORS = {
    brand: 'var(--fms-brand, #ffb800)', 'brand-soft': 'var(--fms-brand-soft, #feecce)', 'brand-text': 'var(--fms-brand-text, #875f00)', 'on-brand': 'var(--fms-on-brand, #2f1c00)',
    ink: 'var(--fms-ink, #241a07)', muted: 'var(--fms-muted, #695f4e)', surface: 'var(--fms-surface, #ffffff)', subtle: 'var(--fms-subtle, #f9f6f0)',
    line: 'var(--fms-line, #e3ddd3)', edge: 'var(--fms-edge, #8e8575)',
    success: 'var(--fms-success, #16794a)', warning: 'var(--fms-warning, #9a5700)', danger: 'var(--fms-danger, #c8232c)', info: 'var(--fms-info, #1d5fb8)',
    white: '#ffffff', black: '#000000', transparent: 'transparent', current: 'currentColor',
  };
  const C = COLORS;
  const LINE_W = 'var(--fms-line-w, 2px)';
  const LINE = `${LINE_W} solid ${C.line}`;
  const tint = (color, share) => `color-mix(in oklab, ${color} ${share}%, ${C.surface})`;

  const NAMED = { '3xs': 256, '2xs': 288, xs: 320, sm: 384, md: 448, lg: 512, xl: 576, '2xl': 672, '3xl': 768, '4xl': 896, '5xl': 1024, '6xl': 1152, '7xl': 1280 };
  const VIEW = { min: 'min-content', max: 'max-content', fit: 'fit-content', auto: 'auto', none: 'none', dvw: '100dvw', svw: '100svw', lvw: '100lvw', dvh: '100dvh', svh: '100svh', lvh: '100lvh' };

  /* What a name may end with when it is not in the list below, such as mb-7, w-5/12 or bg-[#123456]. */
  const KINDS = {
    space: v => (/^\d+(\.\d+)?$/.test(v) ? space(+v) : v === 'px' ? '1px' : null),
    part: v => (v === 'full' ? '100%' : /^\d+\/\d+$/.test(v) && +v.split('/')[1] ? percent(v.split('/')[0] / v.split('/')[1]) : null),
    auto: v => (v === 'auto' ? 'auto' : null),
    named: v => (Object.hasOwn(NAMED, v) ? `${NAMED[v]}px` : Object.hasOwn(VIEW, v) ? VIEW[v] : null),
    int: v => (/^\d+$/.test(v) ? v : null),
    share: v => (/^\d+$/.test(v) ? `${v / 100}` : null),
    deg: v => (/^\d+(\.\d+)?$/.test(v) ? `${v}deg` : null),
    ms: v => (/^\d+$/.test(v) ? `${v}ms` : null),
    px: v => (/^\d+(\.\d+)?$/.test(v) ? `${v}px` : null),
    // Underscores become spaces, and calc(100%-8px) gets the spaces that CSS asks for.
    any: v => (/^\[[^;{}]+\]$/.test(v) ? v.slice(1, -1).replace(/(^|[^\\])_/g, '$1 ').replace(/\\_/g, '_').replace(/(?<=\b(?:calc|clamp|min|max)\(.*[\d%a-z)])([+-])(?=(?:[\d.(]|var\(|calc\())/g, (sign, _, at, all) => (/[a-z]$/.test(all.slice(0, at)) && !/\d[a-z]+$/.test(all.slice(0, at)) ? sign : ` ${sign} `)) : null),
    color(v) {
      const [, name, share] = v.match(/^(.+?)(?:\/(\d+))?$/) ?? [];
      const own = KINDS.any(name ?? '');
      const color = COLORS[name] ?? (own && /^(#|(rgb|hsl|hwb|lab|lch|oklab|oklch|color|color-mix|light-dark|var)\()/.test(own) ? own : null);
      return color && share ? `color-mix(in srgb, ${color} ${share}%, transparent)` : color;
    },
  };

  /* prefix: [kinds, css, { minus: also -mt-2, child: selector after the class }] */
  const OPEN = {};
  const open = (prefixes, kinds, css, more = {}) => {
    for (const prefix of prefixes.split(' ')) OPEN[prefix] = { kinds: kinds.split(' '), css: v => css(v, prefix), ...more };
  };
  const EDGES = { '': [''], x: ['-left', '-right'], y: ['-top', '-bottom'], t: ['-top'], b: ['-bottom'], s: ['-left'], l: ['-left'], e: ['-right'], r: ['-right'] };
  const sided = (property, side, v) => EDGES[side].map(edge => `${property}${edge}: ${v}`).join('; ');
  for (const side of Object.keys(EDGES)) {
    open(`m${side}`, 'space auto any', v => sided('margin', side, v), { minus: true });
    open(`p${side}`, 'space any', v => sided('padding', side, v));
    open(`scroll-m${side}`, 'space any', v => sided('scroll-margin', side, v));
    open(`scroll-p${side}`, 'space any', v => sided('scroll-padding', side, v));
  }
  open('gap', 'space any', v => `gap: ${v}`);
  open('gap-x column-gap', 'space any', v => `column-gap: ${v}`);
  open('gap-y row-gap', 'space any', v => `row-gap: ${v}`);
  open('space-y', 'space any', v => `margin-top: ${v}`, { child: ' > * + *', minus: true });
  open('space-x', 'space any', v => `margin-left: ${v}`, { child: ' > * + *', minus: true });
  open('g', 'space', v => `--fms-gx: ${v === '0' ? '0px' : v}; --fms-gy: ${v === '0' ? '0px' : v}`, { soft: true });
  open('gx', 'space', v => `--fms-gx: ${v === '0' ? '0px' : v}`, { soft: true });
  open('gy', 'space', v => `--fms-gy: ${v === '0' ? '0px' : v}`, { soft: true });
  open('size', 'space part named any', v => `width: ${v}; height: ${v}`);
  open('w', 'space part named any', v => `width: ${v}`);
  open('h', 'space part named any', v => `height: ${v}`);
  for (const [prefix, property] of [['min-w', 'min-width'], ['max-w', 'max-width'], ['min-h', 'min-height'], ['max-h', 'max-height'], ['basis', 'flex-basis']]) open(prefix, 'space part named any', v => `${property}: ${v}`);
  for (const [prefix, css] of [['inset', v => `inset: ${v}`], ['inset-x', v => `left: ${v}; right: ${v}`], ['inset-y', v => `top: ${v}; bottom: ${v}`], ['top', v => `top: ${v}`], ['bottom', v => `bottom: ${v}`], ['left', v => `left: ${v}`], ['right', v => `right: ${v}`], ['start', v => `left: ${v}`], ['end', v => `right: ${v}`]]) open(prefix, 'space part auto any', css, { minus: true });
  open('flex', 'int any', v => `flex: ${/^\d+$/.test(v) ? `${v} ${v} 0%` : v}`);
  open('grow flex-grow', 'int', v => `flex-grow: ${v}`);
  open('shrink flex-shrink', 'int', v => `flex-shrink: ${v}`);
  open('order', 'int', v => `order: ${v}`, { minus: true });
  open('grid-cols', 'int any', v => `grid-template-columns: ${/^\d+$/.test(v) ? `repeat(${v}, minmax(0, 1fr))` : v}`);
  open('grid-rows', 'int any', v => `grid-template-rows: ${/^\d+$/.test(v) ? `repeat(${v}, minmax(0, 1fr))` : v}`);
  open('grid-fill', 'px any', v => `display: grid; grid-template-columns: repeat(auto-fill, minmax(min(100%, ${v}), 1fr))`);
  for (const [short, long] of [['col', 'column'], ['row', 'row']]) {
    open(`${short}-span`, 'int', v => `grid-${long}: span ${v} / span ${v}`);
    open(`${short}-start`, 'int', v => `grid-${long}-start: ${v}`);
    open(`${short}-end`, 'int', v => `grid-${long}-end: ${v}`);
  }
  open('columns', 'int named any', v => `columns: ${v}`);
  open('aspect', 'any', v => `aspect-ratio: ${v}`);
  open('text', 'color any', v => (/^([\d.]+[a-z%]+|(calc|clamp|min|max)\(.*)$/.test(v) ? `font-size: ${v}` : `color: ${v.replace(C.brand, C['brand-text'])}`));
  open('leading', 'space any', v => `line-height: ${v}`);
  open('tracking', 'any', v => `letter-spacing: ${v}`);
  open('indent', 'space any', v => `text-indent: ${v}`, { minus: true });
  open('line-clamp', 'int', v => `display: -webkit-box; overflow: hidden; -webkit-box-orient: vertical; -webkit-line-clamp: ${v}`);
  open('underline-offset', 'px any', v => `text-underline-offset: ${v}`);
  open('decoration', 'px color any', v => (/px$/.test(v) ? `text-decoration-thickness: ${v}` : `text-decoration-color: ${v}`));
  const STOPS = 'var(--fms-from, transparent), var(--fms-via,) var(--fms-to, transparent)';
  open('bg', 'color any', v => (/^(url|linear-gradient|radial-gradient|conic-gradient|image-set)\(/.test(v) ? `background-image: ${v}` : `background-color: ${v}`));
  open('bg-linear', 'deg any', v => `background-image: linear-gradient(${v}, ${STOPS})`);
  open('from', 'color', v => `--fms-from: ${v}`);
  open('via', 'color', v => `--fms-via: ${v}, `);
  open('to', 'color', v => `--fms-to: ${v}`);
  open('fill', 'color', v => `fill: ${v}`);
  open('stroke', 'int color', v => (/^\d+$/.test(v) ? `stroke-width: ${v}` : `stroke: ${v}`));
  open('accent', 'color', v => `accent-color: ${v}`);
  open('caret', 'color', v => `caret-color: ${v}`);
  open('border', 'px color any', v => (LENGTH.test(v) ? `border-width: ${v}` : `border-color: ${v}`));
  for (const [side, edges] of Object.entries({ t: ['top'], b: ['bottom'], l: ['left'], s: ['left'], r: ['right'], e: ['right'], x: ['left', 'right'], y: ['top', 'bottom'] })) open(`border-${side}`, 'px color any', v => edges.map(edge => (LENGTH.test(v) ? `border-${edge}: ${v} solid ${C.line}` : `border-${edge}-color: ${v}`)).join('; '));
  open('divide-x', 'px any', v => `border-left: ${v} solid ${C.line}`, { child: ' > * + *' });
  open('divide-y', 'px any', v => `border-top: ${v} solid ${C.line}`, { child: ' > * + *' });
  open('divide', 'color', v => `border-color: ${v}`, { child: ' > * + *' });
  open('border-spacing', 'space any', v => `border-spacing: ${v}`);
  const TL = 'top-left', TR = 'top-right', BL = 'bottom-left', BR = 'bottom-right';
  const CORNERS = { '': [TL, TR, BR, BL], t: [TL, TR], b: [BL, BR], l: [TL, BL], s: [TL, BL], r: [TR, BR], e: [TR, BR], tl: [TL], tr: [TR], bl: [BL], br: [BR] };
  const corner = (side, v) => (side ? CORNERS[side].map(c => `border-${c}-radius: ${v}`).join('; ') : `border-radius: ${v}`);
  for (const side of Object.keys(CORNERS)) open(side ? `rounded-${side}` : 'rounded', 'any', v => corner(side, v));
  open('outline', 'px color any', v => (LENGTH.test(v) ? `outline: ${v} solid ${C['brand-text']}` : `outline-color: ${v}`));
  open('outline-offset', 'px any', v => `outline-offset: ${v}`);
  const ring = width => `box-shadow: 0 0 0 var(--fms-ring-gap, 0px) ${C.surface}, 0 0 0 calc(var(--fms-ring-gap, 0px) + ${width}) var(--fms-ring-color, ${C['brand-text']})`;
  open('ring', 'px color any', v => (LENGTH.test(v) ? ring(v) : `--fms-ring-color: ${v}`));
  open('ring-offset', 'px any', v => `--fms-ring-gap: ${v}`);
  open('inset-ring', 'px any', v => `box-shadow: inset 0 0 0 ${v} var(--fms-ring-color, ${C['brand-text']})`);
  open('opacity', 'share any', v => `opacity: ${v}`);
  open('shadow', 'any', v => `box-shadow: ${v}`);
  open('z', 'int any', v => `z-index: ${v}`, { minus: true });
  const EFFECTS = ['blur', 'brightness', 'contrast', 'saturate', 'grayscale', 'invert', 'sepia', 'hue-rotate', 'drop-shadow'];
  const BEHIND = EFFECTS.slice(0, 8);
  const filter = (name, value) => `--fms-${name}: ${name}(${value}); filter: ${EFFECTS.map(n => `var(--fms-${n},)`).join(' ')}`;
  const behind = (name, value) => {
    const all = BEHIND.map(n => `var(--fms-back-${n},)`).join(' ');
    return `--fms-back-${name}: ${name}(${value}); -webkit-backdrop-filter: ${all}; backdrop-filter: ${all}`;
  };
  for (const name of BEHIND) {
    const kinds = { blur: 'px any', 'hue-rotate': 'deg any' }[name] ?? 'share any';
    open(name, kinds, v => filter(name, v), { minus: name === 'hue-rotate' });
    open(`backdrop-${name}`, kinds, v => behind(name, v));
  }
  open('drop-shadow', 'any', v => filter('drop-shadow', v));
  open('text-shadow', 'any', v => `text-shadow: ${v}`);
  open('duration', 'ms any', v => `transition-duration: ${v}`);
  open('delay', 'ms any', v => `transition-delay: ${v}`);
  open('ease', 'any', v => `transition-timing-function: ${v}`);
  open('translate-x', 'space part any', v => `--fms-tx: ${v}; translate: var(--fms-tx, 0) var(--fms-ty, 0)`, { minus: true });
  open('translate-y', 'space part any', v => `--fms-ty: ${v}; translate: var(--fms-tx, 0) var(--fms-ty, 0)`, { minus: true });
  open('translate', 'space part any', v => `translate: ${v} ${v}`, { minus: true });
  open('rotate', 'deg any', v => `rotate: ${v}`, { minus: true });
  open('scale', 'share any', v => `scale: ${v}`);
  open('scale-x', 'share any', v => `--fms-sx: ${v}; scale: var(--fms-sx, 1) var(--fms-sy, 1)`, { minus: true });
  open('scale-y', 'share any', v => `--fms-sy: ${v}; scale: var(--fms-sx, 1) var(--fms-sy, 1)`, { minus: true });
  // These four share one transform, so they can be combined.
  const TURNS = [['rotate-x', 'rx', 'rotateX'], ['rotate-y', 'ry', 'rotateY'], ['skew-x', 'kx', 'skewX'], ['skew-y', 'ky', 'skewY']];
  for (const [name, key] of TURNS) open(name, 'deg any', v => `--fms-${key}: ${v}; transform: ${TURNS.map(([, k, fn]) => `${fn}(var(--fms-${k}, 0deg))`).join(' ')}`, { minus: true });
  open('perspective', 'px any', v => `perspective: ${v}`);
  open('tab', 'int', v => `tab-size: ${v}`);
  open('content', 'any', v => `content: ${v}`);

  /* The CSS of one open name: "mb" + "4". Null when the value does not fit. */
  function fit(prefix, value, minus) {
    const rule = OPEN[prefix];
    if (!rule || (minus && !rule.minus)) return null;
    for (const kind of rule.kinds) {
      const v = KINDS[kind](value);
      if (v === null) continue;
      if (minus && (kind === 'auto' || v === '0')) return null;
      return rule.css(!minus ? v : v === SPACE ? `calc(${SPACE} * -1)` : /^calc\(.+ \* [\d.]+\)$/.test(v) ? v.replace(/ \* ([\d.]+)\)$/, ' * -$1)') : /^[\d.]+[a-z%]*$/.test(v) ? `-${v}` : `calc(${v} * -1)`);
    }
    return null;
  }

  /* ---------- the list ----------
     A name is written once. "|" is where Bootstrap puts the breakpoint: "mb|-4" gives mb-4, md:mb-4 and mb-md-4.
     "t:" marks a name only Tailwind has, "b:" one only Bootstrap has, no mark means both.
     wide: the full sheet also has it per breakpoint. rare: left out of the full sheet, still there on demand.
     soft: without !important, for the whole rule. A leading "~" does the same for one declaration. child: selector after the class.
     parts: more rules under the same name, as [selector after the class, css, from this width].
     sides: the names in the family that share one scale, for the docs. */
  const FAMILIES = [];
  const family = (group, id, name, note, rules, more = {}) => {
    const { wide = false, soft = false, rare = false, ...rest } = more;
    FAMILIES.push({ group, id, name, note, ...rest, rules: rules.map(([names, css, extra]) => ({ names: names.split(' '), css, wide, soft, rare, ...extra })) });
  };
  const RARE = { rare: true };
  const bare = raw => raw.replace(/^[tb]:/, '').replace('|', '');
  // Rules whose CSS follows from their own name: each('t:rotate-{}', [45, 90]).
  const each = (pattern, values, extra) =>
    values.map(v => {
      const names = pattern.replace(/\{\}/g, v);
      const first = bare(names.split(' ')[0]);
      const prefix = first.replace(/^-/, '').slice(0, -String(v).length - 1);
      const css = fit(prefix, String(v), first[0] === '-');
      if (!css) throw new Error(`Utilitas ${names} tidak punya nilai`);
      return [names, css, { ...(OPEN[prefix].child && { child: OPEN[prefix].child }), ...(OPEN[prefix].soft && { soft: true }), ...(typeof extra === 'function' ? extra(v) : extra) }];
    });
  const words = (pattern, property, values, extra) => values.map(v => [pattern.replace(/\{\}/g, v.replace(/ /g, '-')), `${property}: ${v}`, extra]);

  /* ----- layout ----- */
  const GAP = `calc(${SPACE} * 4)`;
  family('layout', 'layout', 'Layout siap pakai', 'Satu kelas di pembungkus, anaknya tersusun sendiri. Ukurannya diatur lewat --side, --min, dan --gap.', [
    ['layout-app', 'display: grid; grid-template: "top" auto "side" auto "main" 1fr "foot" auto / minmax(0, 1fr); min-height: 100dvh', {
      about: 'Kerangka aplikasi: header, aside, main, footer. Aside pindah ke samping mulai 1024 px.',
      parts: [[' > header', 'grid-area: top'], [' > aside', 'grid-area: side'], [' > main', 'grid-area: main; min-width: 0'], [' > footer', 'grid-area: foot'], ['', 'grid-template: "top top" auto "side main" 1fr "side foot" auto / var(--side, 260px) minmax(0, 1fr)', 1024]],
    }],
    ['layout-sidebar', `display: flex; flex-wrap: wrap; gap: var(--gap, ${GAP})`, {
      about: 'Anak pertama jadi kolom samping. Naik ke atas sendiri kalau tempatnya sempit.',
      parts: [[' > :first-child', 'flex: 1 1 var(--side, 240px)'], [' > :last-child', 'flex: 999 1 0; min-width: min(100%, var(--min, 55%))']],
    }],
    ['layout-split', `display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, var(--min, 320px)), 1fr)); gap: var(--gap, calc(${SPACE} * 6))`, { about: 'Kolom sama lebar yang menumpuk kalau lebarnya kurang dari --min.' }],
    ['layout-center', `display: grid; place-content: center; justify-items: center; min-height: var(--min, 100dvh); padding: ${GAP}; text-align: center`, { about: 'Isi tepat di tengah layar, untuk halaman masuk atau halaman kosong.' }],
    ['layout-cover', 'display: grid; grid-template-rows: auto 1fr auto; min-height: var(--min, 100dvh)', { about: 'Header di atas, footer selalu di dasar layar, isi mengambil sisanya.' }],
    ['layout-bento', `display: grid; grid-auto-flow: dense; grid-auto-rows: minmax(var(--min, 160px), auto); grid-template-columns: repeat(2, minmax(0, 1fr)); gap: var(--gap, ${GAP})`, {
      about: 'Kotak besar kecil yang saling mengisi. Besarkan satu kotak dengan col-span-2 atau row-span-2.', parts: [['', 'grid-template-columns: repeat(4, minmax(0, 1fr))', 768]],
    }],
    ['layout-masonry', `columns: var(--min, 260px); column-gap: var(--gap, ${GAP})`, { about: 'Kartu dengan tinggi berbeda tersusun rapat per kolom.', parts: [[' > *', `margin-bottom: var(--gap, ${GAP}); break-inside: avoid`]] }],
    ['layout-reel', `display: flex; gap: var(--gap, ${GAP}); overflow-x: auto; overscroll-behavior-x: contain; scroll-snap-type: x mandatory; scrollbar-width: thin`, { about: 'Baris yang digeser mendatar dan berhenti pas di setiap kartu.', parts: [[' > *', 'flex: 0 0 var(--min, 260px); scroll-snap-align: start']] }],
    ['layout-cluster', `display: flex; flex-wrap: wrap; align-items: center; gap: var(--gap, calc(${SPACE} * 2))`, { about: 'Tag, tombol, atau chip yang turun baris dengan jarak rata.' }],
    ['layout-section', `padding-block: clamp(calc(${SPACE} * 10), 8vw, calc(${SPACE} * 24))`, { about: 'Jarak atas bawah satu bagian halaman, mengecil sendiri di ponsel.' }],
    ['layout-bleed', 'width: 100vw; margin-inline: calc(50% - 50vw)', { about: 'Mengeluarkan satu bagian selebar layar dari dalam container.' }],
  ], { soft: true });
  const HOLD = `width: 100%; margin-inline: auto; padding-inline: ${GAP}`;
  const stops = from => BREAKPOINTS.slice(from).map(([, px]) => ['', `max-width: ${px}px`, px]);
  family('layout', 'container', 'Container', 'Pembungkus halaman yang berhenti melebar di setiap ukuran layar. container-md baru berhenti mulai md.', [
    ['container', HOLD, { parts: stops(0) }],
    ...Object.keys(INFIX).map((name, i) => [`b:container-${name}`, HOLD, { parts: stops(i) }]),
    ['b:container-fluid', `width: 100%; padding-inline: ${GAP}`],
    ['t:@container', 'container-type: inline-size', { about: 'Anak di dalamnya bisa memakai @md: yang mengikuti lebar kotak ini, bukan lebar layar.' }],
  ], { soft: true });
  family('layout', 'row', 'Row dan col', 'Dua belas kolom. Tulis col-12 untuk ponsel, lalu col-md-4 untuk layar yang lebih lebar.', [
    ['b:row', `--fms-gx: calc(${SPACE} * 6); --fms-gy: 0px; display: flex; flex-wrap: wrap; margin: calc(var(--fms-gy) * -1) calc(var(--fms-gx) / -2) 0`, { wide: false, parts: [[' > *', 'flex-shrink: 0; width: 100%; max-width: 100%; margin-top: var(--fms-gy); padding-inline: calc(var(--fms-gx) / 2)']] }],
    ['b:col|', 'flex: 1 0 0; width: auto; min-width: 0'],
    ['b:col|-auto', 'flex: 0 0 auto; width: auto'],
    ...range(1, 12).map(n => [`b:col|-${n}`, `flex: 0 0 auto; width: ${percent(n / 12)}`]),
    ...range(0, 11).map(n => [`b:offset|-${n}`, `margin-left: ${n ? percent(n / 12) : 0}`]),
  ], { soft: true, wide: true });
  family('layout', 'gutter', 'Jarak antar kolom', 'Dipasang di row. g untuk dua arah, gx mendatar, gy ke bawah.', ['g', 'gx', 'gy'].flatMap(side => each(`b:${side}|-{}`, [0, 1, 2, 3, 4, 5, 6, 8])), { soft: true, wide: true, sides: ['g', 'gx', 'gy'] });
  family('layout', 'row-cols', 'Jumlah kolom per baris', 'Dipasang di row, supaya setiap col tidak perlu ditulis satu-satu.', [['b:row-cols|-auto', 'flex: 0 0 auto; width: auto', { child: ' > *' }], ...range(1, 6).map(n => [`b:row-cols|-${n}`, `flex: 0 0 auto; width: ${percent(1 / n)}`, { child: ' > *' }])], { soft: true, wide: true });
  family('layout', 'grid-fill', 'Grid otomatis', 'Khas FMS: jumlah kolomnya menyesuaikan sendiri dengan lebar yang ada, tanpa ukuran layar.', [['xs', 140], ['sm', 200], ['md', 260], ['lg', 340]].map(([size, px]) => [`grid-fill-${size}`, `display: grid; grid-template-columns: repeat(auto-fill, minmax(min(100%, ${px}px), 1fr))`]));

  /* ----- spacing ----- */
  const spacing = (letter, steps) => ['', 'x', 'y', 't', 'b', 's', 'e'].flatMap(side => each(`${letter}${side}|-{}${{ s: ` ${letter}l|-{}`, e: ` ${letter}r|-{}` }[side] ?? ''}`, steps, v => ({ wide: v === 'auto' || WIDE.includes(v) })));
  family('jarak', 'margin', 'Margin', 'Jarak di luar elemen.', spacing('m', [...STEPS, 'px', 'auto']), { sides: ['m', 'mx', 'my', 'mt', 'mb', 'ms', 'me'] });
  family('jarak', 'padding', 'Padding', 'Jarak di dalam elemen.', spacing('p', [...STEPS, 'px']), { sides: ['p', 'px', 'py', 'pt', 'pb', 'ps', 'pe'] });
  family('jarak', 'gap', 'Gap', 'Jarak antar anak di flex dan grid.', ['gap|-{}', 't:gap-x-{} b:column-gap|-{}', 't:gap-y-{} b:row-gap|-{}'].flatMap(pattern => each(pattern, STEPS, v => ({ wide: WIDE.includes(v) }))), { sides: ['gap', 'gap-x', 'gap-y'] });
  family('jarak', 'negative', 'Margin negatif', 'Menarik elemen keluar dari tempatnya.', ['x', 'y', 't', 'b', 's', 'e'].flatMap(side => each(`-m${side}-{} b:m${side}-n{}`, [1, 2, 3, 4, 5, 6, 8]).map(([names, ...rest]) => [`t:${names}`, ...rest])), { sides: ['-mx', '-my', '-mt', '-mb', '-ms', '-me'] });
  family('jarak', 'space-between', 'Jarak antar anak', 'Margin untuk semua anak kecuali yang pertama, tanpa flex. Nilai negatif membuat anak bertumpuk.', [...each('t:space-y-{}', [1, 2, 3, 4, 5, 6, 8, 10]), ...each('t:space-x-{}', [1, 2, 3, 4, 5, 6, 8]), ...each('t:-space-x-{}', [1, 2, 3, 4])]);

  /* ----- flex and grid ----- */
  family('susunan', 'display', 'Display', 'Menampilkan, menyembunyikan, dan memilih cara menyusun.', [
    ['t:block b:d|-block', 'display: block'], ['t:inline-block b:d|-inline-block', 'display: inline-block'], ['t:inline b:d|-inline', 'display: inline'], ['t:flex b:d|-flex', 'display: flex'], ['t:inline-flex b:d|-inline-flex', 'display: inline-flex'],
    ['t:grid b:d|-grid', 'display: grid'], ['t:inline-grid b:d|-inline-grid', 'display: inline-grid'], ['t:table b:d|-table', 'display: table'], ['t:table-row b:d|-table-row', 'display: table-row'], ['t:table-cell b:d|-table-cell', 'display: table-cell'],
    ['t:contents b:d|-contents', 'display: contents'], ['t:flow-root b:d|-flow-root', 'display: flow-root'], ['t:hidden b:d|-none', 'display: none'],
    ...words('t:{}', 'display', ['inline-table', 'table-caption', 'table-column', 'table-column-group', 'table-header-group', 'table-row-group', 'table-footer-group', 'list-item'], { rare: true, wide: false }),
  ], { wide: true });
  family('susunan', 'flex', 'Arah flex', 'Untuk elemen yang sudah flex.', [
    ['flex|-row', 'flex-direction: row'], ['t:flex-col b:flex|-column', 'flex-direction: column'], ['flex|-row-reverse', 'flex-direction: row-reverse'], ['t:flex-col-reverse b:flex|-column-reverse', 'flex-direction: column-reverse'],
    ['flex|-wrap', 'flex-wrap: wrap'], ['flex|-nowrap', 'flex-wrap: nowrap'], ['flex|-wrap-reverse', 'flex-wrap: wrap-reverse'],
  ], { wide: true });
  family('susunan', 'flex-size', 'Ukuran anak flex', 'Siapa yang melebar dan siapa yang tetap.', [
    ['t:flex|-1', 'flex: 1 1 0%; min-width: 0'], ['t:flex-auto b:flex|-fill', 'flex: 1 1 auto'], ['t:flex|-initial', 'flex: 0 1 auto'], ['t:flex|-none', 'flex: none'], ['t:grow b:flex|-grow-1', 'flex-grow: 1'], ['t:grow-0 b:flex|-grow-0', 'flex-grow: 0'], ['t:shrink b:flex|-shrink-1', 'flex-shrink: 1'], ['t:shrink-0 b:flex|-shrink-0', 'flex-shrink: 0'],
    ['t:basis|-auto', 'flex-basis: auto'], ['t:basis|-full', 'flex-basis: 100%'], ...each('t:basis|-{}', ['1/2', '1/3', '2/3', '1/4', '3/4']),
  ], { wide: true });
  const START = [['start', 'flex-start'], ['center', 'center'], ['end', 'flex-end']];
  const SPREAD = [['between', 'space-between'], ['around', 'space-around'], ['evenly', 'space-evenly']];
  const ONCE = { wide: false };
  family('susunan', 'justify', 'Rata mendatar', 'justify-content membagi sisa tempat di arah utama. justify-items dan justify-self untuk grid.', [
    ...[...START, ...SPREAD].map(([name, value]) => [`t:justify-${name} b:justify-content|-${name}`, `justify-content: ${value}`]), ['t:justify-stretch', 'justify-content: stretch', ONCE], ['t:justify-normal', 'justify-content: normal', ONCE],
    ...['start', 'center', 'end', 'stretch'].flatMap(name => [[`t:justify-items-${name}`, `justify-items: ${name}`, ONCE], [`t:justify-self-${name}`, `justify-self: ${name}`, ONCE]]), ['t:justify-self-auto', 'justify-self: auto', ONCE],
  ], { wide: true });
  family('susunan', 'items', 'Rata tegak', 'Meratakan anak di arah menyilang.', [
    ...[...START, ['baseline', 'baseline'], ['stretch', 'stretch']].flatMap(([name, value]) => [[`t:items-${name} b:align-items|-${name}`, `align-items: ${value}`], [`t:self-${name} b:align-self|-${name}`, `align-self: ${value}`]]),
    ['t:self-auto b:align-self|-auto', 'align-self: auto'],
    ...[...START, ...SPREAD, ['stretch', 'stretch']].map(([name, value]) => [`t:content-${name} b:align-content|-${name}`, `align-content: ${value}`]),
    ...['start', 'center', 'end', 'stretch', 'baseline'].flatMap(name => ['items', 'content', 'self'].filter(part => name !== 'baseline' || part !== 'self').map(part => [`t:place-${part}-${name}`, `place-${part}: ${name}`, ONCE])),
    ...SPREAD.map(([name, value]) => [`t:place-content-${name}`, `place-content: ${value}`, ONCE]),
  ], { wide: true });
  family('susunan', 'order', 'Urutan', 'Mengubah urutan tampil. Urutan bacanya tetap mengikuti HTML.', [['order|-first', 'order: -1'], ...each('order|-{}', range(0, 5)), ...each('t:order-{}', range(6, 12), ONCE), ['order|-last', 'order: 99'], ['t:order-none', 'order: 0', ONCE]], { wide: true });
  family('susunan', 'grid-cols', 'Kolom grid', 'Kolom sama lebar. col-span menentukan berapa kolom yang dipakai.', [
    ...each('t:grid-cols|-{}', range(1, 12)), ['t:grid-cols|-none', 'grid-template-columns: none'], ['t:grid-cols-subgrid', 'grid-template-columns: subgrid', ONCE],
    ...each('t:col-span|-{}', range(1, 12)), ['t:col-span|-full', 'grid-column: 1 / -1'], ...each('t:col-start-{}', range(1, 13), ONCE), ...each('t:col-end-{}', range(1, 13), ONCE), ['t:col-start-auto', 'grid-column-start: auto', ONCE], ['t:col-end-auto', 'grid-column-end: auto', ONCE],
  ], { wide: true });
  family('susunan', 'grid-rows', 'Baris grid', '', [
    ...each('t:grid-rows-{}', range(1, 6)), ['t:grid-rows-none', 'grid-template-rows: none'], ['t:grid-rows-subgrid', 'grid-template-rows: subgrid'], ...each('t:row-span|-{}', range(1, 6), { wide: true }), ['t:row-span-full', 'grid-row: 1 / -1'], ...each('t:row-start-{}', range(1, 7)), ...each('t:row-end-{}', range(1, 7)),
  ]);
  family('susunan', 'grid-flow', 'Aliran grid', '', [
    ...[['row', 'row'], ['col', 'column'], ['dense', 'dense'], ['row-dense', 'row dense'], ['col-dense', 'column dense']].map(([n, v]) => [`t:grid-flow-${n}`, `grid-auto-flow: ${v}`]),
    ...[['auto', 'auto'], ['min', 'min-content'], ['max', 'max-content'], ['fr', 'minmax(0, 1fr)']].flatMap(([n, v]) => [[`t:auto-cols-${n}`, `grid-auto-columns: ${v}`], [`t:auto-rows-${n}`, `grid-auto-rows: ${v}`]]),
  ]);
  family('susunan', 'stacks', 'Tumpukan cepat', 'Flex yang sudah diatur arahnya. Tambahkan gap untuk jaraknya.', [
    ['vstack', 'display: flex; flex: 1 1 auto; flex-direction: column; align-self: stretch'], ['hstack', 'display: flex; align-items: center; align-self: stretch'], ['b:vr', `display: inline-block; align-self: stretch; width: 1px; min-height: 1em; background-color: ${C.line}`],
  ]);

  /* ----- sizes ----- */
  const HALF = { '1/2': 50, '1/4': 25, '3/4': 75 };
  family('ukuran', 'width', 'Lebar', 'Pecahan, persen, atau angka kali satu langkah.', [
    ...['1/2', '1/3', '2/3', '1/4', '3/4', '1/5', '2/5', '3/5', '4/5', '1/6', '5/6'].flatMap(p => each(`t:w|-{}${HALF[p] ? ` b:w|-${HALF[p]}` : ''}`, [p])), ['t:w-full b:w|-100', 'width: 100%'], ['w|-auto', 'width: auto'],
    ...[['t:w-screen b:vw-100', '100vw'], ['t:w-min', 'min-content'], ['t:w-max', 'max-content'], ['t:w-fit', 'fit-content']].map(([n, v]) => [n, `width: ${v}`, ONCE]),
    ...each('t:w-{}', ['px', ...BOX], ONCE),
  ], { wide: true });
  family('ukuran', 'max-width', 'Lebar maksimum dan minimum', 'Menjaga baris teks dan form tidak terlalu panjang.', [
    ...each('t:max-w-{}', ['xs', 'sm', 'md', 'lg', 'xl', '2xl', '3xl', '4xl', '5xl', '6xl', '7xl', 'none', 'fit']), ['t:max-w-prose', 'max-width: 65ch'], ['t:max-w-full b:mw-100', 'max-width: 100%'], ['t:max-w-screen', 'max-width: 100vw'],
    ...each('t:min-w-{}', [0, 'full', 'min', 'max', 'fit', 'auto']), ['t:min-w-screen b:min-vw-100', 'min-width: 100vw'],
  ]);
  family('ukuran', 'height', 'Tinggi', 'Tinggi layar memakai dvh, jadi pas di ponsel yang bilah alamatnya naik turun.', [
    ['t:h-full b:h-100', 'height: 100%'], ['h-auto', 'height: auto'], ['t:h-1/2 b:h-50', 'height: 50%'], ['b:h-25', 'height: 25%'], ['b:h-75', 'height: 75%'], ['t:h-screen b:vh-100', 'height: 100dvh'], ['t:h-fit', 'height: fit-content'], ...each('t:h-{}', ['px', ...BOX]),
    ['t:min-h-screen b:min-vh-100', 'min-height: 100dvh'], ...each('t:min-h-{}', ['full', 0, 'fit']), ['t:max-h-screen', 'max-height: 100dvh'], ['t:max-h-full b:mh-100', 'max-height: 100%'], ...each('t:max-h-{}', [40, 48, 64, 80, 96, 'none', 'fit']),
  ]);
  family('ukuran', 'size', 'Lebar dan tinggi sekaligus', 'Untuk ikon, foto, dan tombol bulat.', [...each('t:size-{}', [...BOX, 'full', 'fit', 'auto'])]);
  family('ukuran', 'ratio', 'Rasio', 'Menjaga bentuk gambar atau video sebelum selesai dimuat. ratio memenuhi kotaknya dengan isi di dalamnya.', [
    ['b:ratio', 'position: relative; width: 100%', { parts: [[' > *', 'position: absolute; inset: 0; width: 100%; height: 100%']] }],
    ...[['square', '1x1', '1'], ['video', '16x9', '16 / 9'], ['4/3', '4x3', '4 / 3'], ['3/2', '', '3 / 2'], ['21/9', '21x9', '21 / 9'], ['auto', '', 'auto']].map(([tw, bs, v]) => [`t:aspect-${tw}${bs && ` b:ratio-${bs}`}`, `aspect-ratio: ${v}`]),
  ]);
  family('ukuran', 'object', 'Gambar di dalam kotaknya', '', [
    ...['cover', 'contain', 'fill', 'none', 'scale-down'].map(v => [`t:object-${v} b:object-fit|-${v === 'scale-down' ? 'scale' : v}`, `object-fit: ${v}`, { wide: true }]),
    ...words('t:object-{}', 'object-position', ['center', 'top', 'bottom', 'left', 'right']), ...words('t:object-{}', 'object-position', ['top left', 'top right', 'bottom left', 'bottom right'], RARE), ['b:img-fluid', 'max-width: 100%; height: auto'],
  ]);
  family('ukuran', 'columns', 'Kolom teks dan pemisah halaman', 'columns membagi teks panjang seperti koran. break mengatur potongannya, juga saat dicetak.', [
    ...each('t:columns-{}', [1, 2, 3, 4]), ['t:break-inside-avoid', 'break-inside: avoid'], ['t:break-before-page', 'break-before: page'], ['t:break-after-page', 'break-after: page'], ['t:box-border', 'box-sizing: border-box'], ['t:box-content', 'box-sizing: content-box'],
    ...['before', 'after'].flatMap(side => words(`t:break-${side}-{}`, `break-${side}`, ['auto', 'avoid', 'avoid-page', 'left', 'right', 'column'], RARE)), ...words('t:break-inside-{}', 'break-inside', ['auto', 'avoid-page', 'avoid-column'], RARE),
  ]);

  /* ----- text ----- */
  family('teks', 'size', 'Ukuran huruf', 'Berpatokan pada ukuran huruf tema.', [
    ['t:text-xs', `font-size: ${text(-4)}; line-height: 1.35`], ['t:text-sm b:small', `font-size: ${text(-2)}`], ['t:text-base b:fs|-6', `font-size: ${text(0)}`], ['t:text-lg b:fs|-5', `font-size: ${text(2)}`],
    ['t:text-xl b:fs|-4', `font-size: ${text(4)}; line-height: 1.35`], ['t:text-2xl b:fs|-3', `font-size: ${text(8)}; line-height: 1.3`], ['t:text-3xl b:fs|-2', `font-size: ${text(14)}; line-height: 1.2`], ['t:text-4xl b:fs|-1 b:display-6', `font-size: ${text(20)}; line-height: 1.15`],
    ['t:text-5xl b:display-5', `font-size: ${text(32)}; line-height: 1.05`], ['t:text-6xl b:display-4', `font-size: ${text(44)}; line-height: 1`], ['t:text-7xl b:display-3', `font-size: ${text(56)}; line-height: 1`], ['t:text-8xl b:display-2', `font-size: ${text(80)}; line-height: 1`, ONCE], ['t:text-9xl b:display-1', `font-size: ${text(112)}; line-height: 1`, ONCE],
  ], { wide: true });
  family('teks', 'heading', 'Judul', 'Tampilan judul tanpa mengubah tag-nya, jadi urutan h1 sampai h6 tetap benar.', [
    ...[[20, 1.15, -0.02], [14, 1.2, -0.02], [8, 1.25, -0.015], [4, 1.3, -0.01], [2, 1.35, 0], [0, 1.4, 0]].map(([size, height, track], i) => [`b:h${i + 1}`, `font-size: ${text(size)}; font-weight: var(--fms-${i < 3 ? 'heavy, 800' : 'bold, 700'}); line-height: ${height}; letter-spacing: ${track ? `${track}em` : 'normal'}`]),
    ['b:lead', `font-size: ${text(3)}; line-height: 1.6`],
  ]);
  family('teks', 'align', 'Rata teks', '', [['t:text-left text|-start', 'text-align: left'], ['text|-center', 'text-align: center'], ['t:text-right text|-end', 'text-align: right'], ['t:text|-justify', 'text-align: justify']], { wide: true });
  family('teks', 'weight', 'Tebal huruf', 'Semibold, bold, dan extrabold mengikuti tema, jadi Corporate lebih tipis dari Global.', [
    ['t:font-thin', 'font-weight: 100'], ['t:font-extralight', 'font-weight: 200'], ['t:font-light b:fw-light', 'font-weight: 300'], ['b:fw-lighter', 'font-weight: lighter'], ['t:font-normal b:fw-normal', 'font-weight: 400'], ['t:font-medium b:fw-medium', 'font-weight: 500'],
    ['t:font-semibold b:fw-semibold', 'font-weight: var(--fms-semi, 600)'], ['t:font-bold b:fw-bold', 'font-weight: var(--fms-bold, 700)'], ['t:font-extrabold b:fw-bolder', 'font-weight: var(--fms-heavy, 800)'], ['t:font-black', 'font-weight: 900'],
  ]);
  family('teks', 'leading', 'Tinggi baris dan jarak huruf', '', [
    ['t:leading-none b:lh-1', 'line-height: 1'], ['t:leading-tight b:lh-sm', 'line-height: 1.25'], ['t:leading-snug', 'line-height: 1.375'], ['t:leading-normal b:lh-base', 'line-height: 1.5'], ['t:leading-relaxed', 'line-height: 1.625'], ['t:leading-loose b:lh-lg', 'line-height: 2'],
    ...[['tighter', '-.05em'], ['tight', '-.025em'], ['normal', '0'], ['wide', '.025em'], ['wider', '.05em'], ['widest', '.1em']].map(([n, v]) => [`t:tracking-${n}`, `letter-spacing: ${v}`]),
  ]);
  family('teks', 'style', 'Gaya huruf', '', [
    ['t:font-sans', `font-family: ${FONT}`], ['t:font-serif', 'font-family: ui-serif, Georgia, serif'], ['t:font-mono b:font-monospace', 'font-family: var(--fms-mono, ui-monospace, Menlo, Consolas, monospace)'], ['t:italic b:fst-italic', 'font-style: italic'], ['t:not-italic b:fst-normal', 'font-style: normal'],
    ...words('t:{} b:text-{}', 'text-transform', ['uppercase', 'lowercase', 'capitalize']), ['t:normal-case', 'text-transform: none'], ['t:antialiased', '-webkit-font-smoothing: antialiased; -moz-osx-font-smoothing: grayscale'], ['t:subpixel-antialiased', '-webkit-font-smoothing: auto; -moz-osx-font-smoothing: auto', RARE],
    ['t:tabular-nums', 'font-variant-numeric: tabular-nums'], ...words('t:{}', 'font-variant-numeric', ['slashed-zero', 'ordinal', 'lining-nums', 'oldstyle-nums', 'proportional-nums', 'diagonal-fractions', 'stacked-fractions'], RARE), ['t:normal-nums', 'font-variant-numeric: normal', RARE],
  ]);
  family('teks', 'decoration', 'Garis bawah', '', [
    ['t:underline b:text-decoration-underline', 'text-decoration-line: underline; text-underline-offset: .2em'], ['t:overline', 'text-decoration-line: overline'], ['t:line-through b:text-decoration-line-through', 'text-decoration-line: line-through'], ['t:no-underline b:text-decoration-none', 'text-decoration-line: none'],
    ...words('t:decoration-{}', 'text-decoration-style', ['solid', 'dashed', 'dotted', 'wavy', 'double']), ...each('t:decoration-{}', [1, 2, 4]), ...each('t:decoration-{}', ['brand', 'line']), ...each('t:underline-offset-{}', [2, 4, 8]), ['t:underline-offset-auto', 'text-underline-offset: auto', RARE],
  ]);
  family('teks', 'wrap', 'Baris dan pemotongan', '', [
    ['t:truncate b:text-truncate', 'overflow: hidden; text-overflow: ellipsis; white-space: nowrap'], ['t:text-ellipsis', 'text-overflow: ellipsis'], ['t:text-clip', 'text-overflow: clip', RARE], ...each('t:line-clamp-{}', range(1, 6)), ['t:line-clamp-none', 'display: block; overflow: visible; -webkit-line-clamp: unset'],
    ['text-wrap', 'text-wrap: wrap'], ['text-nowrap t:whitespace-nowrap', 'white-space: nowrap'], ['t:text-balance', 'text-wrap: balance'], ['t:text-pretty', 'text-wrap: pretty'], ...words('t:whitespace-{}', 'white-space', ['normal', 'pre', 'pre-line', 'pre-wrap', 'break-spaces']),
    ['t:break-words t:wrap-break-word b:text-break', 'overflow-wrap: break-word; word-break: break-word'], ['t:wrap-anywhere', 'overflow-wrap: anywhere', RARE], ['t:break-normal', 'overflow-wrap: normal; word-break: normal', RARE], ['t:break-all', 'word-break: break-all'], ['t:break-keep', 'word-break: keep-all'], ...words('t:hyphens-{}', 'hyphens', ['auto', 'none', 'manual']), ...each('t:indent-{}', [2, 4, 8]),
  ]);
  family('teks', 'list', 'Daftar dan rata baris', '', [
    ['t:list-none b:list-unstyled', '~padding-left: 0; list-style: none'], ['t:list-disc', '~padding-left: 1.3em; list-style: disc'], ['t:list-decimal', '~padding-left: 1.5em; list-style: decimal'], ['t:list-inside', '~padding-left: 0; list-style-position: inside'], ['t:list-outside', 'list-style-position: outside', RARE],
    ...words('align-{}', 'vertical-align', ['baseline', 'top', 'middle', 'bottom', 'text-top', 'text-bottom']), ...words('t:align-{}', 'vertical-align', ['sub', 'super'], RARE),
  ]);
  family('teks', 'prose', 'Artikel', 'Satu kelas di pembungkus untuk teks panjang dari editor: judul, daftar, kutipan, kode, dan tabel langsung rapi.', [
    ['prose', `max-width: 68ch; color: ${C.ink}; line-height: 1.7`, {
      soft: true,
      parts: [
        [' > * + *', 'margin-top: 1.1em'], [' > :first-child', 'margin-top: 0'], [' > :last-child', 'margin-bottom: 0'], [' :where(p, ul, ol, dl, blockquote, pre, table, figure)', 'margin-bottom: 0'],
        [' :where(h1, h2, h3, h4)', 'margin: 1.6em 0 0; font-weight: var(--fms-heavy, 800); line-height: 1.25; text-wrap: balance'], [' :where(h1)', 'font-size: 2em'], [' :where(h2)', 'font-size: 1.5em'], [' :where(h3)', 'font-size: 1.2em'], [' :where(h1, h2, h3, h4) + *', 'margin-top: .6em'],
        [' :where(ul)', 'padding-left: 1.3em; list-style: disc'], [' :where(ol)', 'padding-left: 1.5em; list-style: decimal'], [' :where(li + li, li > ul, li > ol)', 'margin-top: .4em'], [' :where(li)::marker', `color: ${C['brand-text']}; font-weight: var(--fms-bold, 700)`],
        [' :where(a)', `color: ${C['brand-text']}; text-decoration: underline; text-underline-offset: .2em`], [' :where(blockquote)', `margin-inline: 0; padding-left: 1.1em; border-left: 3px solid ${C.brand}; color: ${C.muted}`],
        [' :where(code)', `padding: .15em .35em; border-radius: 5px; background: ${C.subtle}; font-family: var(--fms-mono, ui-monospace, Menlo, Consolas, monospace); font-size: .88em`], [' :where(pre)', `padding: 1em 1.2em; border-radius: ${RADIUS}; background: ${C.subtle}; overflow-x: auto`], [' :where(pre code)', 'padding: 0; background: none'],
        [' :where(img, video)', `max-width: 100%; height: auto; border-radius: ${RADIUS}`], [' :where(hr)', `margin-block: 2em; border: 0; border-top: ${LINE}`],
        [' :where(table)', 'width: 100%; border-collapse: collapse'], [' :where(th, td)', `padding: .6em .8em .6em 0; border-bottom: ${LINE}; text-align: left; vertical-align: top`],
      ],
    }],
  ]);

  /* ----- color ----- */
  const STATUS = ['success', 'warning', 'danger', 'info'];
  const SHADES = ['brand', 'brand-soft', 'ink', 'muted', 'surface', 'subtle', ...STATUS];
  // The color also lands in a private name, so bg-opacity-50 knows what to thin out.
  const back = (color, ink) => `--fms-bg: ${color}; background-color: ${color}; color: ${ink}`;
  const fore = color => `--fms-fg: ${color}; color: ${color}`;
  const edged = color => `--fms-bd: ${color}; border-color: ${color}`;
  const thin = (key, fallback, share) => `color-mix(in srgb, var(--fms-${key}, ${fallback}) ${share}%, transparent)`;
  family('warna', 'habit', 'Teks gelap dan terang', 'Kebiasaan dari Bootstrap. Keduanya mengalah pada warna bawaan bg-*, jadi bg-warning text-dark tetap terbaca.', [['b:text-dark', `color: ${C.ink}`], ['b:text-light', 'color: #f8f7f5']], { soft: true });
  // Backgrounds come first so that a text color written next to one still wins.
  family('warna', 'background', 'Warna latar', 'Sekaligus mengatur warna teks yang cocok. Ikut mode gelap, kecuali bg-white, bg-black, dan bg-dark.', [
    ['t:bg-surface b:bg-body', back(C.surface, C.ink)], ['t:bg-subtle b:bg-light b:text-bg-light b:bg-body-tertiary b:bg-body-secondary b:bg-secondary-subtle b:bg-light-subtle', back(C.subtle, C.ink)], ['t:bg-brand-soft b:bg-primary-subtle', back(C['brand-soft'], C.ink)],
    ['t:bg-brand b:bg-primary b:text-bg-primary', back(C.brand, C['on-brand'])], ['t:bg-ink', back(C.ink, C.surface)], ['t:bg-muted b:bg-secondary b:text-bg-secondary', back(C.muted, C.surface)], ['t:bg-line b:bg-dark-subtle', back(C.line, C.ink)],
    ...STATUS.flatMap(name => [[`bg-${name} b:text-bg-${name}`, back(C[name], C.surface)], [`bg-${name}-subtle`, back(tint(C[name], 14), C.ink)]]),
    ['bg-white', back('#ffffff', '#1c1a17')], ['bg-black', back('#000000', '#ffffff')], ['b:bg-dark b:text-bg-dark', back('#1c1a17', '#ffffff')], ['bg-transparent', 'background-color: transparent'],
  ]);
  family('warna', 'color', 'Warna teks', 'Terbaca di atas permukaan terang dan gelap, kecuali text-white dan text-black yang tetap.', [
    ['t:text-ink b:text-body b:text-body-emphasis b:text-dark-emphasis', fore(C.ink)], ['text-muted b:text-secondary b:text-body-secondary b:text-body-tertiary b:text-secondary-emphasis b:text-light-emphasis', fore(C.muted)], ['t:text-brand t:text-brand-text b:text-primary b:text-primary-emphasis', fore(C['brand-text'])], ['t:text-on-brand', fore(C['on-brand'])],
    ...STATUS.map(name => [`text-${name} b:text-${name}-emphasis`, fore(C[name])]), ['t:text-surface', fore(C.surface)], ['text-white', fore('#ffffff')], ['text-black', fore('#000000')], ['b:text-white-50', 'color: rgb(255 255 255 / 50%)'], ['b:text-black-50', 'color: rgb(0 0 0 / 50%)'], ['t:text-inherit b:text-reset', 'color: inherit'],
  ]);
  family('warna', 'thin', 'Warna tembus pandang', 'Dipasang bersama warnanya. Di versi "hanya yang dipakai", bg-brand/20 juga bisa.', [
    ...[10, 25, 50, 75, 100].flatMap(n => [[`b:bg-opacity-${n}`, `background-color: ${thin('bg', C.surface, n)}`], ...(n === 10 ? [] : [[`b:text-opacity-${n}`, `color: ${thin('fg', 'currentColor', n)}`]])]),
    ['b:bg-gradient', 'background-image: linear-gradient(rgb(255 255 255 / 15%), rgb(255 255 255 / 0))'],
  ]);
  family('warna', 'link', 'Warna tautan', 'link-underline-opacity-0 menyembunyikan garisnya, versi -hover memunculkannya lagi saat ditunjuk.', [
    ['b:link-primary', fore(C['brand-text'])], ['b:link-secondary', fore(C.muted)], ['b:link-dark b:link-body-emphasis', fore(C.ink)], ['b:link-light', fore('#f8f7f5')], ...STATUS.map(name => [`b:link-${name}`, fore(C[name])]),
    ['b:link-underline', 'text-decoration-line: underline'], ...[0, 10, 25, 50, 75, 100].map(n => [`b:link-underline-opacity-${n}`, `text-decoration-color: color-mix(in srgb, currentColor ${n}%, transparent)`]), ...[1, 2, 3].map(n => [`b:link-offset-${n}`, `text-underline-offset: ${n * 0.125}em`]), ...[10, 25, 50, 75, 100].map(n => [`b:link-opacity-${n}`, `opacity: ${n / 100}`]),
    ...['primary', 'secondary', ...STATUS].map(name => [`b:link-underline-${name}`, `text-decoration-color: ${{ primary: C['brand-text'], secondary: C.muted }[name] ?? C[name]}`]), ['b:link-underline-dark', `text-decoration-color: ${C.ink}`], ['b:link-underline-light', 'text-decoration-color: #f8f7f5'],
    ['b:icon-link', 'display: inline-flex; align-items: center; gap: .4em; text-underline-offset: .25em'], ['b:icon-link-hover', 'transition: translate .2s ease-out', { child: ' > :is(svg, i)', parts: [[':is(:hover, :focus-visible) > :is(svg, i)', 'translate: .25em 0']] }],
  ]);
  const TO = [['t', 'top'], ['tr', 'top right'], ['r', 'right'], ['br', 'bottom right'], ['b', 'bottom'], ['bl', 'bottom left'], ['l', 'left'], ['tl', 'top left']];
  family('warna', 'gradient', 'Gradasi', 'Pilih arahnya, lalu warna awal, tengah, dan akhir.', [
    ...TO.map(([n, to]) => [`t:bg-gradient-to-${n} t:bg-linear-to-${n}`, `background-image: linear-gradient(to ${to}, ${STOPS})`]), ['t:bg-radial', `background-image: radial-gradient(${STOPS})`], ['t:bg-conic', `background-image: conic-gradient(${STOPS})`],
    ['t:bg-none', 'background-image: none'], ...['from', 'via', 'to'].flatMap(p => each(`t:${p}-{}`, [...SHADES, 'transparent'])),
  ]);
  family('warna', 'bg-image', 'Gambar latar', '', [
    ...words('t:bg-{}', 'background-size', ['cover', 'contain', 'auto']), ...words('t:bg-{}', 'background-position', ['center', 'top', 'bottom', 'left', 'right']), ...words('t:bg-{}', 'background-position', ['top left', 'top right', 'bottom left', 'bottom right'], RARE), ...words('t:bg-{}', 'background-repeat', ['no-repeat', 'repeat', 'repeat-x', 'repeat-y']), ...['round', 'space'].map(v => [`t:bg-repeat-${v}`, `background-repeat: ${v}`, RARE]),
    ...words('t:bg-{}', 'background-attachment', ['fixed', 'local', 'scroll']), ['t:bg-clip-text', '-webkit-background-clip: text; background-clip: text; color: transparent'], ...['border', 'padding', 'content'].flatMap(v => [[`t:bg-clip-${v}`, `background-clip: ${v}-box`, RARE], [`t:bg-origin-${v}`, `background-origin: ${v}-box`, RARE]]),
  ]);
  family('warna', 'svg', 'Warna ikon dan kontrol', '', [...each('t:fill-{}', ['current', ...SHADES]), ['t:fill-none', 'fill: none'], ...each('t:stroke-{}', ['current', ...SHADES, 1, 2]), ['t:stroke-none', 'stroke: none'], ...each('t:accent-{}', ['brand', 'brand-text', 'ink', 'success']), ['t:accent-auto', 'accent-color: auto'], ...each('t:caret-{}', ['brand', 'brand-text', 'ink'])]);
  family('warna', 'opacity', 'Transparansi elemen', '', each('opacity-{}', [0, 5, 10, 20, 25, 30, 40, 50, 60, 70, 75, 80, 90, 100]));

  /* ----- borders ----- */
  const only = (...edges) => edges.map(edge => `border-${edge}: ${LINE}`).join('; ');
  family('garis', 'border', 'Garis', 'Tebal dan warnanya mengikuti tema.', [
    ['border', `border: ${LINE}`], ['t:border-x', only('left', 'right')], ['t:border-y', only('top', 'bottom')], ['t:border-t b:border-top', only('top')], ['t:border-b b:border-bottom', only('bottom')], ['t:border-l t:border-s b:border-start', only('left')], ['t:border-r t:border-e b:border-end', only('right')],
    ['border-0', 'border-width: 0'], ['t:border-t-0 b:border-top-0', 'border-top-width: 0'], ['t:border-b-0 b:border-bottom-0', 'border-bottom-width: 0'], ['t:border-l-0 t:border-s-0 b:border-start-0', 'border-left-width: 0'], ['t:border-r-0 t:border-e-0 b:border-end-0', 'border-right-width: 0'],
    ...each('b:border-{}', [1, 3, 5]), ...each('border-{}', [2, 4]), ...each('t:border-{}', [8]), ...words('t:border-{}', 'border-style', ['solid', 'dashed', 'dotted', 'double', 'none']),
  ]);
  family('garis', 'border-color', 'Warna garis', '', [
    ['t:border-brand b:border-primary', edged(C.brand)], ['t:border-brand-soft b:border-primary-subtle', edged(C['brand-soft'])], ['t:border-muted b:border-secondary', edged(C.muted)], ['t:border-line b:border-light b:border-secondary-subtle b:border-light-subtle b:border-dark-subtle', edged(C.line)], ['t:border-ink b:border-dark', edged(C.ink)], ['t:border-edge', edged(C.edge)], ['t:border-surface', edged(C.surface)],
    ...STATUS.flatMap(name => [[`border-${name}`, edged(C[name])], [`border-${name}-subtle`, edged(tint(C[name], 35))]]), ['border-white', edged('#ffffff')], ['border-black', edged('#000000')], ['t:border-current', edged('currentColor')], ['t:border-transparent', 'border-color: transparent'],
    ...[10, 25, 50, 75, 100].map(n => [`b:border-opacity-${n}`, `border-color: ${thin('bd', C.line, n)}`]),
  ]);
  family('garis', 'divide', 'Garis antar anak', '', [['t:divide-y', `border-top: ${LINE}`, { child: ' > * + *' }], ['t:divide-x', `border-left: ${LINE}`, { child: ' > * + *' }], ...words('t:divide-{}', 'border-style', ['solid', 'dashed', 'dotted', 'none'], { child: ' > * + *' }), ...each('t:divide-{}', ['brand', 'ink', 'muted'])]);
  const ROUND = [['none', 0, '0'], ['sm', 1, `var(--fms-small-radius, calc(${RADIUS} * .6))`], ['md', 2, RADIUS], ['lg', 3, `var(--fms-box-radius, calc(${RADIUS} * 1.5))`], ['xl', 4, `calc(${RADIUS} * 2)`], ['2xl', 5, `calc(${RADIUS} * 2.6)`], ['full', 'pill', '999px']];
  const SIDE = { t: 'top', b: 'bottom', l: 'start', r: 'end' };
  family('garis', 'rounded', 'Sudut', 'Diturunkan dari satu nilai rounded di Setelan.', [
    ['rounded t:rounded-md b:rounded-2', corner('', RADIUS)], ...ROUND.filter(([n]) => n !== 'md').map(([tw, bs, v]) => [`t:rounded-${tw} b:rounded-${bs}`, corner('', v)]), ['b:rounded-circle', 'border-radius: 50%'],
    ...Object.entries(SIDE).flatMap(([tw, bs]) => {
      const both = end => `t:rounded-${tw}${end}${{ l: ` t:rounded-s${end}`, r: ` t:rounded-e${end}` }[tw] ?? ''}`;
      return [[`${both('')} ${both('-md')} b:rounded-${bs} b:rounded-${bs}-2`, corner(tw, RADIUS)], ...ROUND.filter(([n]) => n !== 'md').map(([a, b, v]) => [`${both(`-${a}`)} b:rounded-${bs}-${b}`, corner(tw, v)]), [`b:rounded-${bs}-circle`, corner(tw, '50%')]];
    }),
    ...['tl', 'tr', 'bl', 'br'].flatMap(side => [[`t:rounded-${side} t:rounded-${side}-md`, corner(side, RADIUS)], ...ROUND.filter(([n]) => n !== 'md').map(([a, , v]) => [`t:rounded-${side}-${a}`, corner(side, v), a === 'none' || a === 'lg' ? {} : RARE])]),
  ]);
  family('garis', 'outline', 'Outline dan ring', 'Ring adalah garis luar yang tidak menggeser isi. focus-ring baru muncul saat elemen difokus dengan keyboard.', [
    ['t:outline-none t:outline-hidden', 'outline: 2px solid transparent; outline-offset: 2px'], ['t:outline', `outline: var(--fms-ring, 3px) solid ${C['brand-text']}`], ...words('t:outline-{}', 'outline-style', ['dashed', 'dotted', 'double'], RARE), ...each('t:outline-offset-{}', [0, 1, 2, 4]),
    ['t:ring', ring('var(--fms-ring, 3px)')], ...each('t:ring-{}', [0, 1, 2, 4]), ...each('t:ring-{}', ['brand', 'ink', 'line', 'surface', ...STATUS]), ...each('t:ring-offset-{}', [0, 1, 2, 4]), ...each('t:inset-ring-{}', [1, 2]),
    ['b:focus-ring', `outline: var(--fms-ring, 3px) solid var(--fms-ring-color, ${C['brand-text']}); outline-offset: 2px`, { child: ':focus-visible' }], ...Object.entries({ primary: C['brand-text'], secondary: C.muted, light: C.subtle, dark: C.ink, success: C.success, warning: C.warning, danger: C.danger, info: C.info }).map(([n, v]) => [`b:focus-ring-${n}`, `--fms-ring-color: ${v}`]),
  ]);
  family('garis', 'table', 'Tabel', '', [['t:border-collapse', 'border-collapse: collapse'], ['t:border-separate', 'border-collapse: separate'], ...each('t:border-spacing-{}', [0, 1, 2, 4]), ['t:table-auto', 'table-layout: auto'], ['t:table-fixed', 'table-layout: fixed'], ['caption-top', 'caption-side: top'], ['t:caption-bottom', 'caption-side: bottom']]);

  /* ----- effects ----- */
  const drop = (y, blur, share) => `0 ${y}px ${blur}px rgb(0 0 0 / ${share}%)`;
  family('efek', 'shadow', 'Bayangan', 'shadow mengikuti setelan bayangan tema.', [
    ['shadow-none', 'box-shadow: none'], ['t:shadow-xs', `box-shadow: ${drop(1, 2, 10)}`], ['shadow-sm', `box-shadow: ${drop(1, 3, 14)}`], ['t:shadow-md', `box-shadow: ${drop(6, 16, 14)}`], ['shadow', 'box-shadow: var(--fms-shadow, 0 18px 40px rgb(0 0 0 / 16%))'], ['shadow-lg', `box-shadow: ${drop(28, 64, 24)}`], ['t:shadow-xl', `box-shadow: ${drop(34, 80, 28)}`], ['t:shadow-2xl', `box-shadow: ${drop(44, 100, 34)}`],
    ['t:shadow-inner t:inset-shadow-sm', 'box-shadow: inset 0 2px 5px rgb(0 0 0 / 12%)'], ['t:text-shadow-sm', `text-shadow: ${drop(1, 2, 30)}`], ['t:text-shadow-lg', `text-shadow: ${drop(3, 10, 40)}`], ['t:text-shadow-none', 'text-shadow: none'],
  ]);
  const BLUR = [['xs', 4], ['sm', 8], ['', 8], ['md', 12], ['lg', 16], ['xl', 24], ['2xl', 40], ['3xl', 64]];
  const blurs = (prefix, make) => BLUR.map(([n, px]) => [`t:${prefix}${n && `-${n}`}`, make('blur', `${px}px`), /xs|\dxl/.test(n) ? RARE : {}]);
  const whole = (prefix, make) => ['grayscale', 'invert', 'sepia'].flatMap(n => [[`t:${prefix}${n}`, make(n, 1)], [`t:${prefix}${n}-0`, make(n, 0)]]);
  family('efek', 'filter', 'Filter', 'Bisa digabung, misalnya grayscale blur-sm.', [
    ...blurs('blur', filter), ['t:blur-none', filter('blur', '0')], ...each('t:brightness-{}', [50, 75, 90, 110, 125, 150]), ...each('t:contrast-{}', [50, 75, 125, 150]), ...each('t:saturate-{}', [0, 50, 150, 200]), ...each('t:hue-rotate-{}', [15, 30, 60, 90, 180]), ...whole('', filter),
    ...[['-sm', 1, 2, 18], ['', 3, 6, 18], ['-md', 5, 10, 20], ['-lg', 10, 18, 22]].map(([n, y, blur, share]) => [`t:drop-shadow${n}`, filter('drop-shadow', drop(y, blur, share))]), ['t:filter-none', 'filter: none'],
  ]);
  family('efek', 'backdrop', 'Filter di belakang', 'Untuk bilah atau panel tembus pandang di atas isi yang bergerak.', [...blurs('backdrop-blur', behind), ['t:backdrop-blur-none', behind('blur', '0')], ...each('t:backdrop-brightness-{}', [50, 75, 125]), ...each('t:backdrop-saturate-{}', [150, 200]), ...whole('backdrop-', behind).map(([n, css]) => [n, css, RARE])]);
  const BLEND = ['normal', 'multiply', 'screen', 'overlay', 'darken', 'lighten', 'color-dodge', 'color-burn', 'hard-light', 'soft-light', 'difference', 'exclusion', 'hue', 'saturation', 'color', 'luminosity'];
  family('efek', 'blend', 'Campuran warna', '', [...words('t:mix-blend-{}', 'mix-blend-mode', BLEND.slice(0, 6)), ...words('t:mix-blend-{}', 'mix-blend-mode', BLEND.slice(6), RARE), ...words('t:bg-blend-{}', 'background-blend-mode', BLEND, RARE)]);

  /* ----- motion ----- */
  const TRANSITION = properties => `transition: ${properties.split(' ').map(p => `${p} .2s ease-out`).join(', ')}`;
  family('gerak', 'transition', 'Transisi', 'ease-spring dan duration-fms memakai kurva pegas dan lama gerak dari tema.', [
    ['t:transition-none', 'transition: none'], ['t:transition', TRANSITION('color background-color border-color box-shadow opacity translate scale rotate transform filter')], ['t:transition-all', TRANSITION('all')], ['t:transition-colors', TRANSITION('color background-color border-color text-decoration-color fill stroke')],
    ['t:transition-opacity', TRANSITION('opacity')], ['t:transition-shadow', TRANSITION('box-shadow')], ['t:transition-transform', TRANSITION('translate scale rotate transform')], ...each('t:duration-{}', [75, 100, 150, 200, 300, 500, 700, 1000]), ['duration-fms', 'transition-duration: var(--fms-dur, 675ms)'], ...each('t:delay-{}', [75, 100, 150, 200, 300, 500]),
    ['t:ease-linear', 'transition-timing-function: linear'], ['t:ease-in', 'transition-timing-function: cubic-bezier(.4, 0, 1, 1)'], ['t:ease-out', 'transition-timing-function: cubic-bezier(0, 0, .2, 1)'], ['t:ease-in-out', 'transition-timing-function: cubic-bezier(.4, 0, .2, 1)'], ['ease-spring', 'transition-timing-function: var(--fms-spring, cubic-bezier(.34, 1.56, .64, 1))'],
  ]);
  const FRAMES = {
    spin: 'to { rotate: 1turn; }', ping: '75%, 100% { scale: 2; opacity: 0; }', pulse: '50% { opacity: .5; }', bounce: '0%, 100% { translate: 0 -25%; animation-timing-function: cubic-bezier(.8, 0, 1, 1); } 50% { translate: 0 0; animation-timing-function: cubic-bezier(0, 0, .2, 1); }',
    fade: 'from { opacity: 0; }', rise: 'from { translate: 0 14px; opacity: 0; }', pop: 'from { scale: .8; opacity: 0; }', shake: '20%, 60% { translate: -6px 0; } 40%, 80% { translate: 6px 0; }',
  };
  family('gerak', 'animate', 'Animasi', 'Berhenti sendiri untuk orang yang mematikan animasi di perangkatnya.', [
    ...[['spin', '1s linear infinite'], ['ping', '1s cubic-bezier(0, 0, .2, 1) infinite'], ['pulse', '2s ease-in-out infinite'], ['bounce', '1s infinite']].map(([n, v]) => [`t:animate-${n}`, `animation: fms-u-${n} ${v}`]),
    ['animate-fade', 'animation: fms-u-fade .3s ease-out both'], ['animate-rise', 'animation: fms-u-rise var(--fms-dur, 675ms) var(--fms-spring, ease-out) both'], ['animate-pop', 'animation: fms-u-pop var(--fms-dur, 675ms) var(--fms-spring, ease-out) both'], ['animate-shake', 'animation: fms-u-shake .4s ease-in-out'], ['t:animate-none', 'animation: none'],
  ]);
  const MOVE = [1, 2, 4, 8, '1/2', 'full'];
  family('gerak', 'transform', 'Geser, putar, besarkan', 'Ketiganya bisa dipakai bersamaan.', [
    ...['x', 'y'].flatMap(axis => [...each(`t:translate-${axis}-{}`, [0, ...MOVE]), ...each(`t:-translate-${axis}-{}`, MOVE)]), ['t:-translate-1/2 b:translate-middle', 'translate: -50% -50%'], ['b:translate-middle-x', 'translate: -50% 0'], ['b:translate-middle-y', 'translate: 0 -50%'],
    ...each('t:scale-{}', [0, 50, 75, 90, 95, 100, 105, 110, 125, 150]), ['t:-scale-x-100', 'scale: -1 1'], ['t:-scale-y-100', 'scale: 1 -1'], ...each('t:rotate-{}', [0, 1, 2, 3, 6, 12, 45, 90, 180]), ...each('t:-rotate-{}', [1, 2, 3, 6, 12, 45, 90, 180]), ...each('t:skew-x-{}', [3, 6, 12]), ...each('t:-skew-x-{}', [3, 6, 12]), ['t:transform-none', 'translate: none; scale: none; rotate: none; transform: none'],
    ...words('t:origin-{}', 'transform-origin', ['center', 'top', 'right', 'bottom', 'left', 'top left', 'top right', 'bottom left', 'bottom right']),
  ]);
  family('gerak', 'turn', 'Tiga dimensi', 'Untuk kartu yang berbalik: perspective di luar, transform-3d di kartu, backface-hidden di kedua sisinya.', [...each('t:perspective-{}', [500, 1000]), ...each('t:rotate-x-{}', [45, 90, 180]), ...each('t:rotate-y-{}', [0, 45, 90, 180]), ['t:transform-3d', 'transform-style: preserve-3d'], ['t:backface-hidden', '-webkit-backface-visibility: hidden; backface-visibility: hidden'], ...words('t:will-change-{}', 'will-change', ['transform', 'scroll', 'contents', 'auto'], RARE).map(([n, css, x]) => [n, css.replace('scroll', 'scroll-position'), x])]);

  /* ----- position ----- */
  family('posisi', 'position', 'Posisi', '', ['static', 'relative', 'absolute', 'fixed', 'sticky'].map(v => [`t:${v} b:position|-${v}`, `position: ${v}`]), { wide: true });
  family('posisi', 'pin', 'Menempel di tepi', 'Bilah yang selalu terlihat di atas atau di bawah layar. safe-bottom memberi tempat untuk garis geser iPhone.', [
    ['b:sticky|-top', 'position: sticky; top: 0; z-index: 20', { wide: true }], ['b:sticky|-bottom', 'position: sticky; bottom: 0; z-index: 20', { wide: true }], ['b:fixed-top', 'position: fixed; inset: 0 0 auto; z-index: 30'], ['b:fixed-bottom', 'position: fixed; inset: auto 0 0; z-index: 30'], ['safe-top', 'padding-top: env(safe-area-inset-top)'], ['safe-bottom', 'padding-bottom: env(safe-area-inset-bottom)'],
  ]);
  const EDGE = [0, 1, 2, 3, 4, 5, 6, 8];
  family('posisi', 'inset', 'Jarak dari tepi', '', [
    ...each('t:inset-{}', EDGE), ...each('t:inset-x-{}', [0, 2, 4]), ...each('t:inset-y-{}', [0, 2, 4]), ...each('top-{}', EDGE), ...each('bottom-{}', EDGE), ...each('t:left-{} b:start-{}', EDGE), ...each('t:right-{} b:end-{}', EDGE),
    ['t:top-1/2 b:top-50', 'top: 50%'], ['b:bottom-50', 'bottom: 50%'], ['t:left-1/2 b:start-50', 'left: 50%'], ['b:end-50', 'right: 50%'], ['t:top-full b:top-100', 'top: 100%'], ['t:bottom-full b:bottom-100', 'bottom: 100%'], ['t:left-full b:start-100', 'left: 100%'], ['t:right-full b:end-100', 'right: 100%'], ...['inset', 'top', 'bottom', 'left', 'right'].map(p => [`t:${p}-auto`, `${p}: auto`]),
    ...['top', 'right', 'bottom', 'left'].flatMap(p => each(`t:-${p}-{}`, [1, 2, 4])),
  ]);
  family('posisi', 'z', 'Lapisan', '', [...each('z-{}', [0]), ...each('t:z-{}', [10, 20, 30, 40, 50]), ...each('b:z-{}', [1, 2, 3]), ['t:z-auto', 'z-index: auto'], ['b:z-n1', 'z-index: -1'], ...each('t:-z-{}', [10]), ['t:isolate', 'isolation: isolate']]);
  family('posisi', 'overflow', 'Isi yang melebihi', '', [
    ...words('overflow-{}', 'overflow', ['auto', 'hidden', 'visible', 'scroll']), ['t:overflow-clip', 'overflow: clip'], ...['x', 'y'].flatMap(axis => words(`overflow-${axis}-{}`, `overflow-${axis}`, ['auto', 'hidden', 'visible', 'scroll'])), ...words('t:overscroll-{}', 'overscroll-behavior', ['contain', 'none', 'auto']), ...['x', 'y'].flatMap(axis => words(`t:overscroll-${axis}-{}`, `overscroll-behavior-${axis}`, ['contain', 'none', 'auto'], RARE)),
  ]);
  family('posisi', 'float', 'Float dan terlihat', '', [
    ['t:float-left b:float|-start', 'float: left', { wide: true }], ['t:float-right b:float|-end', 'float: right', { wide: true }], ['float|-none', 'float: none', { wide: true }], ...words('t:clear-{}', 'clear', ['both', 'left', 'right', 'none']), ['b:clearfix', 'content: ""; display: block; clear: both', { child: '::after' }], ['visible', 'visibility: visible'], ['invisible', 'visibility: hidden'],
  ]);

  /* ----- interaction ----- */
  family('interaksi', 'cursor', 'Kursor dan sentuhan', '', [
    ['cursor-pointer', 'cursor: pointer'], ...words('t:cursor-{}', 'cursor', ['auto', 'default', 'wait', 'text', 'move', 'help', 'not-allowed', 'grab', 'grabbing', 'zoom-in', 'zoom-out', 'none', 'progress']), ...words('t:cursor-{}', 'cursor', ['crosshair', 'copy', 'context-menu', 'cell', 'alias', 'no-drop', 'all-scroll', 'col-resize', 'row-resize', 'ew-resize', 'ns-resize', 'nesw-resize', 'nwse-resize'], RARE),
    ...['none', 'text', 'all', 'auto'].map(v => [`${v === 'text' ? '' : `b:user-select-${v} `}t:select-${v}`, `-webkit-user-select: ${v}; user-select: ${v}`]), ['t:pointer-events-none b:pe-none', 'pointer-events: none'], ['t:pointer-events-auto b:pe-auto', 'pointer-events: auto'], ...words('t:touch-{}', 'touch-action', ['manipulation', 'none', 'auto', 'pan-x', 'pan-y']),
    ['t:resize', 'resize: both'], ['t:resize-y', 'resize: vertical'], ['t:resize-x', 'resize: horizontal'], ['t:resize-none', 'resize: none'], ['t:appearance-none', '-webkit-appearance: none; appearance: none'], ['t:appearance-auto', '-webkit-appearance: auto; appearance: auto', RARE], ['t:field-sizing-content', 'field-sizing: content'],
  ]);
  family('interaksi', 'scroll', 'Scroll', 'snap membuat geseran berhenti pas di setiap anak. scroll-mt memberi jarak saat melompat ke judul di bawah bilah yang menempel.', [
    ...words('t:scroll-{}', 'scroll-behavior', ['smooth', 'auto']), ...['x', 'y', 'both'].map(v => [`t:snap-${v}`, `scroll-snap-type: ${v} mandatory`]), ['t:snap-none', 'scroll-snap-type: none'], ...words('t:snap-{}', 'scroll-snap-align', ['start', 'center', 'end']), ['t:snap-align-none', 'scroll-snap-align: none', RARE], ...words('t:snap-{}', 'scroll-snap-stop', ['always', 'normal'], RARE),
    ...each('t:scroll-mt-{}', [4, 8, 16, 20, 24]), ['scrollbar-none', 'scrollbar-width: none'], ['scrollbar-thin', 'scrollbar-width: thin'],
  ]);
  const HIDE = 'position: absolute; width: 1px; height: 1px; margin: -1px; padding: 0; overflow: hidden; clip-path: inset(50%); white-space: nowrap; border-width: 0';
  family('interaksi', 'access', 'Aksesibilitas', 'Teks yang hanya dibaca pembaca layar, dan tautan yang memenuhi kartunya.', [
    ['t:sr-only b:visually-hidden', HIDE], ['b:visually-hidden-focusable', HIDE, { child: ':not(:focus, :focus-within)' }], ['t:not-sr-only', 'position: static; width: auto; height: auto; margin: 0; padding: 0; overflow: visible; clip-path: none; white-space: normal'], ['b:stretched-link', 'position: absolute; inset: 0; z-index: 1; content: ""', { child: '::after' }],
    ...words('t:scheme-{}', 'color-scheme', ['light', 'dark', 'light dark']), ['t:forced-color-adjust-none', 'forced-color-adjust: none', RARE], ['t:content-none', 'content: none', RARE],
  ]);

  const GROUPS = [['layout', 'Layout'], ['jarak', 'Jarak'], ['susunan', 'Flex dan grid'], ['ukuran', 'Ukuran'], ['teks', 'Teks'], ['warna', 'Warna'], ['garis', 'Garis dan sudut'], ['efek', 'Efek'], ['gerak', 'Gerak'], ['posisi', 'Posisi'], ['interaksi', 'Interaksi']];

  /* ---------- states: hover:bg-subtle, or bg-light-hover the Bootstrap way ----------
     [name, selector around the class or the media query, when to use it, classes that the full sheet has] */
  const TINTS = ['bg-surface', 'bg-subtle', 'bg-brand-soft', 'bg-brand', 'bg-ink', 'bg-success', 'bg-warning', 'bg-danger', 'bg-transparent'];
  const INKS = ['text-ink', 'text-muted', 'text-brand', 'text-success', 'text-warning', 'text-danger', 'text-white'];
  const LINES = ['border-brand', 'border-ink', 'border-muted', 'border-danger'];
  const add = after => selector => `${selector}${after}`;
  const STATES = [
    ['first', add(':first-child'), 'Anak pertama', ['mt-0', 'pt-0', 'border-0']],
    ['last', add(':last-child'), 'Anak terakhir', ['mb-0', 'pb-0', 'border-0', 'border-b-0']],
    ['only', add(':only-child'), 'Anak satu-satunya', []],
    ['odd', add(':nth-child(odd)'), 'Baris ganjil', ['bg-subtle', 'bg-surface']],
    ['even', add(':nth-child(even)'), 'Baris genap', ['bg-subtle', 'bg-surface']],
    ['empty', add(':empty'), 'Elemen kosong', ['hidden']],
    ['placeholder', add('::placeholder'), 'Teks contoh di kolom isian', ['text-muted', 'italic']],
    ['before', add('::before'), 'Isi buatan sebelum elemen', []],
    ['after', add('::after'), 'Isi buatan sesudah elemen', []],
    ['marker', add(' ::marker'), 'Titik atau angka daftar', []],
    ['selection', add('::selection'), 'Teks yang sedang diblok', []],
    ['checked', add(':checked'), 'Checkbox atau radio terpilih', ['bg-brand', 'border-brand']],
    ['required', add(':required'), 'Kolom wajib', []],
    ['valid', add(':user-valid'), 'Isian benar', []],
    ['invalid', add(':user-invalid'), 'Isian salah, setelah disentuh', ['border-danger', 'text-danger']],
    ['read-only', add(':read-only'), 'Hanya dibaca', []],
    ['open', add(':is([open], :popover-open)'), 'Dialog, details, atau popover terbuka', ['rounded-b-none', 'shadow', 'bg-subtle']],
    ['target', add(':target'), 'Tujuan tautan #', []],
    ['visited', add(':visited'), 'Tautan yang pernah dibuka', []],
    ['focus-within', add(':focus-within'), 'Ada anak yang difokus', ['ring', 'border-brand', 'border-ink', 'bg-surface']],
    ['hover', add(':hover'), 'Ditunjuk kursor', [...TINTS, ...INKS, ...LINES, 'underline', 'no-underline', 'shadow', 'shadow-lg', 'shadow-none', 'opacity-75', 'opacity-100', 'scale-105', 'scale-110', '-translate-y-1', 'brightness-90', 'brightness-110', ...[0, 10, 25, 50, 75, 100].map(n => `link-underline-opacity-${n}`), ...[10, 25, 50, 75, 100].map(n => `link-opacity-${n}`), ...[1, 2, 3].map(n => `link-offset-${n}`)]],
    ['focus', add(':focus'), 'Difokus', ['outline-none', 'ring', 'border-brand', 'border-ink', 'bg-surface']],
    ['focus-visible', add(':focus-visible'), 'Difokus lewat keyboard', ['outline', 'outline-none', 'ring', 'underline']],
    ['active', add(':active'), 'Sedang ditekan', ['scale-95', 'scale-90', 'opacity-75', 'bg-subtle', 'bg-brand-soft', 'translate-y-0']],
    ['disabled', add(':is(:disabled, [aria-disabled="true"])'), 'Tidak aktif', ['opacity-50', 'cursor-not-allowed', 'pointer-events-none', 'bg-subtle']],
    ['rtl', s => `[dir="rtl"] ${s}`, 'Halaman kanan ke kiri', []],
    ['ltr', s => `[dir="ltr"] ${s}`, 'Halaman kiri ke kanan', []],
    ['motion-safe', '(prefers-reduced-motion: no-preference)', 'Animasi diizinkan', []],
    ['motion-reduce', '(prefers-reduced-motion: reduce)', 'Animasi dimatikan pengunjung', ['transition-none', 'animate-none', 'hidden']],
    ['contrast-more', '(prefers-contrast: more)', 'Kontras tinggi diminta', []],
    ['landscape', '(orientation: landscape)', 'Layar mendatar', []],
    ['portrait', '(orientation: portrait)', 'Layar tegak', []],
    ['dark', 'dark', 'Mode gelap', ['hidden', 'block', 'flex', 'bg-surface', 'bg-subtle', 'bg-ink', 'text-white', 'border', 'shadow-none', 'opacity-75', 'brightness-75']],
    ['print', 'print', 'Dicetak', ['hidden', 'block', 'inline', 'inline-block', 'flex', 'inline-flex', 'grid', 'inline-grid', 'table', 'table-row', 'table-cell', 'text-black', 'shadow-none', 'border-0']],
  ];
  const STATE = new Map(STATES.map(([id, use, about, list], i) => [id, { id, use, about, full: list, rank: i + 1 }]));
  // The full sheet has these two for the most common card and switch patterns; on demand, any state works.
  const NEAR = [['group-hover', ['opacity-100', 'visible', 'underline', 'text-brand', 'bg-brand', 'translate-x-1', '-translate-y-1', 'scale-105', 'block']], ['peer-checked', ['bg-brand', 'text-brand', 'block', 'border-brand']]];

  /* A state by name. Besides the list: group-*, peer-*, aria-*, data-[…], has-[…], not-*, *, @md, min-[…], max-[…], [&>p]. */
  function stateOf(id) {
    if (STATE.has(id)) return STATE.get(id);
    const near = id.match(/^(group|peer)-(.+)$/);
    const inner = near && stateOf(near[2]);
    if (inner && typeof inner.use === 'function' && inner.rank) return { id, rank: inner.rank, hover: near[2] === 'hover', use: (s, p) => (near[1] === 'group' ? `${inner.use(`.${p}group`)} ${s}` : `${inner.use(`.${p}peer`)} ~ ${s}`) };
    const not = id.match(/^not-(.+)$/);
    const other = not && STATE.get(not[1]);
    if (other && typeof other.use === 'function' && !/::| /.test(other.use('&'))) return { id, rank: other.rank, use: s => `${s}:not(${other.use('')})` };
    const value = v => KINDS.any(v)?.replace(/^([\w-]+)$/, '$1');
    const set = id.match(/^(aria|data)-(.+)$/);
    if (set) {
      const test = value(set[2]) ?? (/^[\w-]+$/.test(set[2]) ? (set[1] === 'aria' ? `${set[2]}=true` : set[2]) : null);
      return test && { id, rank: 20, use: add(`[${set[1]}-${test.replace(/=(.+)$/, (_, v) => `="${v.replace(/["']/g, '')}"`)}]`) };
    }
    const has = id.match(/^has-(\[.+\])$/);
    if (has) return { id, rank: 20, use: add(`:has(${value(has[1])})`) };
    if (id === '*') return { id, rank: 0.5, use: add(' > *') };
    const box = id.match(/^@(.+)$/);
    const width = box && (KINDS.any(box[1]) ?? (Object.hasOwn(NAMED, box[1]) ? `${NAMED[box[1]]}px` : null));
    if (width) return { id, rank: 60 + parseFloat(width) / 1e4, use: `@container (min-width: ${width})` };
    const limit = id.match(/^(min|max)-(\[.+\])$/);
    if (limit) return { id, rank: limit[1] === 'min' ? 50 : 49, use: `(${limit[1]}-width: ${KINDS.any(limit[2])})` };
    const free = /^\[.*&.*\]$/.test(id) && KINDS.any(id);
    return free ? { id, rank: 20, use: s => free.replace(/&/g, s) } : null;
  }

  /* ---------- naming ---------- */
  const escape = name => name.replace(/[^\w-]/g, '\\$&').replace(/^(-?)(\d)/, '$1\\3$2 ');

  /* The class names of one rule in the chosen style, with an optional breakpoint or state. */
  function names(rule, { syntax = 'both', prefix = '' } = {}, point, state) {
    const out = [];
    const infix = Object.keys(INFIX).find(k => INFIX[k] === point) ?? point;
    for (const raw of rule.names) {
      let mark = raw[1] === ':' ? raw[0] : '';
      // A word that only one of them has works in both ways of writing: grid-cols-md-3 next to col-md-4.
      if (mark && syntax !== 'both' && rule.names.every(n => n.startsWith(`${mark}:`))) mark = '';
      const name = raw.replace(/^[tb]:/, '');
      const tail = name.replace('|', '');
      const own = tail[0] === '-' ? `-${prefix}${tail.slice(1)}` : prefix + tail;
      const lead = `${point ? `${point}:` : ''}${state ? `${state}:` : ''}`;
      // With both styles on, a class that only Bootstrap has, such as col-4, still answers to md:col-4.
      if (syntax !== 'bootstrap' && (mark !== 'b' || (syntax === 'both' && lead && rule.names.every(n => n.startsWith('b:'))))) out.push(lead + own);
      if (syntax === 'tailwind' || mark === 't') continue;
      if (state) out.push(/^(print|dark)$/.test(state) && /^d\|?-/.test(name) ? prefix + name.replace(/^d\|?-/, `d-${state}-`) : `${own}-${state}`);
      else if (!point) out.push(own);
      else if (name.includes('|')) out.push(prefix + name.replace('|', `-${infix}`));
    }
    return [...new Set(out)];
  }

  /* ---------- writing ---------- */
  const INDEX = new Map(); // plain name -> rule
  FAMILIES.flatMap(f => f.rules.map(rule => ({ rule, f }))).forEach(({ rule, f }, i) => {
    rule.rank = i;
    rule.family = f.id;
    for (const raw of rule.names) {
      if (INDEX.has(bare(raw))) throw new Error(`Utilitas ${bare(raw)} ditulis dua kali`);
      INDEX.set(bare(raw), rule);
    }
  });

  const body = (css, soft) => (soft ? css : css.split('; ').map(part => (part[0] === '~' ? part.slice(1) : part.startsWith('--') ? part : `${part} !important`)).join('; '));
  const wrap = (at, lines) => (at ? [`${at} {`, ...lines.map(line => `  ${line}`), '}'] : lines);

  /* The lines of one rule for a list of selectors. Children and later widths come right after it. */
  function lines(rule, selectors, media = '@media') {
    const write = (suffix, css) => `${selectors.map(s => s + suffix).join(', ')} { ${body(css, rule.soft)}; }`;
    return [write(rule.child ?? '', rule.css), ...(rule.parts ?? []).flatMap(([suffix, css, px]) => (px ? wrap(`${media} (min-width: ${px}px)`, [write(suffix, css)]) : [write(suffix, css)]))];
  }

  /* Reset with zero specificity, so any other rule wins over it. */
  const BASE = `/* ---------- dasar ---------- */
*, ::before, ::after { box-sizing: border-box; }
:where(h1, h2, h3, h4, h5, h6, p, ul, ol, dl, dd, figure, blockquote, pre) { margin: 0; }
:where(h1, h2, h3, h4, h5, h6) { line-height: 1.25; }
:where(:is(p, ul, ol, dl, figure, blockquote, pre):not(:last-child)) { margin-bottom: ${GAP}; }
:where(:is(h1, h2, h3, h4, h5, h6):not(:last-child)) { margin-bottom: calc(${SPACE} * 2); }
:where(img, video) { max-width: 100%; height: auto; }
:where(button, input, select, textarea) { font: inherit; }
`;
  // Private names that must not leak into children.
  const PRIVATE = ['bg', 'fg', 'bd', 'tx', 'ty', 'sx', 'sy', 'rx', 'ry', 'kx', 'ky', 'from', 'via', 'to', 'ring-gap', 'ring-color', ...EFFECTS, ...BEHIND.map(n => `back-${n}`)];
  const property = name => `@property --fms-${name} { syntax: "*"; inherits: false; }`;
  const frame = name => `@keyframes fms-u-${name} { ${FRAMES[name]} }`;
  const CALM = name => `@media (prefers-reduced-motion: reduce) { ${name} { animation: none !important; } }`;

  /* Wraps selectors in a state. Returns [at-rule, selectors][] because dark mode needs two. */
  function inState(state, selectors, options) {
    const { use } = state;
    if (typeof use === 'function') return [[state.id === 'hover' || state.hover ? '@media (hover: hover)' : '', selectors.map(s => use(s, options.prefix ?? ''))]];
    if (use !== 'dark') return [[use[0] === '@' ? use : `@media ${use}`, selectors]];
    if (options.dark !== undefined) return options.dark ? [['', selectors]] : []; // a preview that already knows its mode
    return [['', selectors.map(s => `:root[data-theme="dark"] ${s}`)], ['@media (prefers-color-scheme: dark)', selectors.map(s => `:root:not([data-theme="light"]) ${s}`)]];
  }

  const css = parts => `${parts.join('\n').trim()}\n`;
  const pick = list => list.map(name => `.${escape(name)}`);

  /* The whole sheet. options: syntax 'both' | 'tailwind' | 'bootstrap', prefix, base (the reset, on by default). */
  function full(options = {}) {
    const out = options.base === false ? [] : [BASE];
    out.push(...PRIVATE.map(property), '');
    const usual = FAMILIES.flatMap(f => f.rules.filter(rule => !rule.rare).map(rule => [f.group, rule]));
    for (const [id, name] of GROUPS) {
      const rows = usual.filter(([group]) => group === id).map(([, rule]) => [rule, names(rule, options)]).filter(([, list]) => list.length);
      out.push(`/* ---------- ${name.toLowerCase()} ---------- */`, ...rows.flatMap(([rule, list]) => lines(rule, pick(list))));
      if (id === 'gerak') {
        const used = rows.map(([rule]) => rule.css).join();
        out.push(...Object.keys(FRAMES).filter(n => used.includes(`fms-u-${n} `)).map(frame), CALM(`[class*="${options.prefix ?? ''}animate-"]`));
      }
      out.push('');
    }
    for (const [id, list] of [...NEAR, ...[...STATE.values()].map(s => [s.id, s.full])]) {
      const rows = list.map(name => INDEX.get(name)).map(rule => [rule, names(rule, options, '', id)]).filter(([, classes]) => classes.length);
      if (!rows.length) continue;
      const groups = new Map();
      for (const [rule, classes] of rows) for (const [at, selectors] of inState(stateOf(id), pick(classes), options)) groups.set(at, [...(groups.get(at) ?? []), ...lines(rule, selectors)]);
      out.push(`/* ---------- ${id} ---------- */`, ...[...groups].flatMap(([at, all]) => wrap(at, all)), '');
    }
    for (const [point, px] of BREAKPOINTS) {
      const rows = usual.filter(([, rule]) => rule.wide).map(([, rule]) => [rule, names(rule, options, point)]).filter(([, list]) => list.length);
      out.push(`/* ---------- ${point}: mulai ${px} px ---------- */`, ...wrap(`@media (min-width: ${px}px)`, rows.flatMap(([rule, list]) => lines(rule, pick(list)))), '');
    }
    return css(out);
  }

  /* ---------- one class at a time ---------- */
  const POINT = new Map(BREAKPOINTS);
  const markOf = (rule, name) => rule.names.find(raw => bare(raw) === name)?.match(/^([tb]):/)?.[1];
  // Bootstrap names that take a breakpoint in the middle, by what stands before it: mb, col, d, justify-content.
  const MIDDLE = new Set(FAMILIES.flatMap(f => f.rules.flatMap(rule => rule.names.filter(raw => raw.includes('|')).map(raw => raw.replace(/^[tb]:/, '').split('|')[0]))));
  // bg-light-hover: longer states first, so focus-visible is not read as visible.
  const BEHIND_NAME = new RegExp(`^(.+?)-(${[...NEAR.map(([id]) => id), ...STATE.keys()].sort((a, b) => b.length - a.length).join('|')})$`);

  /* Reads one class. Returns null when it is not a utility. */
  function read(token, { syntax = 'both', prefix = '' } = {}) {
    // Colons inside [brackets] belong to the value.
    const at = token.split(/:(?![^[]*\])/);
    let name = at.pop();
    let point = '';
    let below = '';
    const states = [];
    for (const part of at) {
      if (POINT.has(part)) point = part;
      else if (part.startsWith('max-') && POINT.has(part.slice(4))) below = part.slice(4);
      else {
        const state = part && stateOf(part);
        if (!state) return null;
        states.push(state);
      }
    }
    if (at.length && syntax === 'bootstrap') return null;
    const minus = name[0] === '-' ? '-' : '';
    if (!name || !name.slice(minus.length).startsWith(prefix)) return null;
    name = minus + name.slice(minus.length + prefix.length);

    const fits = wanted => {
      const rule = INDEX.get(wanted);
      const mark = rule && markOf(rule, wanted);
      if (!mark || syntax === 'both' || mark === syntax[0]) return rule ?? null;
      return rule.names.every(n => n.startsWith(`${mark}:`)) ? rule : null;
    };
    let rule = fits(name);
    if (!rule && syntax !== 'tailwind' && !at.length) {
      const print = name.match(/^d-(print|dark)-(.+)$/);
      const state = name.match(BEHIND_NAME);
      const infix = name.match(/^(.+?)-(sm|md|lg|xl|xxl)(-.+)?$/);
      if (print && fits(`d-${print[2]}`)) [rule, name] = [fits(`d-${print[2]}`), `d-${print[2]}`, states.push(STATE.get(print[1]))];
      else if (state && fits(state[1])) [rule, name] = [fits(state[1]), state[1], states.push(stateOf(state[2]))];
      else if (infix && MIDDLE.has(infix[1])) {
        const short = infix[1] + (infix[3] ?? '');
        rule = fits(short);
        if (rule || (infix[3] && OPEN[infix[1]])) [name, point] = [short, INFIX[infix[2]]];
      }
    }
    if (!rule) {
      const whole = minus ? name.slice(1) : name;
      // The longest prefix wins: gap-x before gap, border-t before border.
      for (let i = whole.includes('[') ? whole.indexOf('-[') : whole.lastIndexOf('-'); i > 0 && !rule; i = whole.lastIndexOf('-', i - 1)) {
        const start = whole.slice(0, i);
        const made = fit(start, whole.slice(i + 1), !!minus);
        if (!made) continue;
        // It sorts right after its listed relatives.
        const near = FAMILIES.flatMap(f => f.rules).filter(r => r.names.some(raw => bare(raw).replace(/^-/, '').startsWith(`${start}-`) && !bare(raw).slice(start.length + 1).replace(/^-/, '').includes('-')));
        rule = { names: [name], css: made, soft: OPEN[start].soft, child: OPEN[start].child, rank: (near.at(-1)?.rank ?? INDEX.size) + 0.5, family: near.at(-1)?.family };
      }
      if (!rule) return null;
    }
    return { token, name, rule, point, below, states };
  }

  /* The same class in another style: md:mb-4 and mb-md-4, flex and d-flex. Unchanged when the other style has no word for it. */
  function rename(token, from = {}, to = {}) {
    const hit = read(token, from);
    if (!hit) return token;
    const { prefix = '', syntax = 'both' } = to;
    const rule = INDEX.get(hit.name);
    const simple = hit.states.length < 2 && !hit.below && !(hit.point && hit.states.length && syntax === 'bootstrap');
    if (syntax !== 'both' && rule && simple) {
      const state = hit.states[0]?.id;
      const [next] = names(rule, to, hit.point, state).filter(name => read(name, to));
      if (next && (!hit.point || !state)) return next;
      if (next && syntax === 'tailwind') return next;
    }
    const at = token.split(/:(?![^[]*\])/);
    const name = at.pop();
    const minus = name[0] === '-' ? '-' : '';
    return [...at, `${minus}${prefix}${name.slice(minus.length + (from.prefix ?? '').length)}`].join(':');
  }

  const tokens = source => new Set([...String(source).matchAll(/[^\s"'`<>=;]*(?:\[[^\]\s]*\][^\s"'`<>=;]*)+|[^\s"'`<>=;]+/g)].map(m => m[0].replace(/^[.{(,]+|[,.)}]+$/g, '')).filter(Boolean));

  /* Only the classes found in `source` (HTML, PHP, JSX, anything with class names in it). */
  function onlyUsed(source, options = {}) {
    const media = options.at === 'container' ? '@container' : '@media';
    const order = [...tokens(source)]
      .map(token => read(token, options))
      .filter(Boolean)
      .map(hit => ({ ...hit, wide: hit.point ? POINT.get(hit.point) : 0, narrow: hit.below ? 1e4 - POINT.get(hit.below) : 0, state: Math.max(0, ...hit.states.map(s => s.rank)) }))
      .sort((a, b) => a.narrow - b.narrow || a.wide - b.wide || a.state - b.state || a.rule.rank - b.rule.rank);
    const out = options.base === false ? [] : [BASE];
    const all = order.map(hit => [hit.rule.css, ...(hit.rule.parts ?? []).map(p => p[1])].join(';')).join(';');
    const kept = PRIVATE.filter(name => all.includes(`--fms-${name}: `));
    if (kept.length) out.push(...kept.map(property), '');
    const moves = Object.keys(FRAMES).filter(name => all.includes(`fms-u-${name} `));
    if (moves.length) out.push(...moves.map(frame), '');
    for (const hit of order) {
      let sets = [[[], [`.${escape(hit.token)}`]]];
      for (const state of [...hit.states].reverse()) sets = sets.flatMap(([at, selectors]) => inState(state, selectors, options).map(([more, next]) => [more ? [more, ...at] : at, next]));
      if (hit.wide) sets = sets.map(([at, s]) => [[`${media} (min-width: ${hit.wide}px)`, ...at], s]);
      if (hit.below) sets = sets.map(([at, s]) => [[`${media} (max-width: ${POINT.get(hit.below) - 0.02}px)`, ...at], s]);
      for (const [at, selectors] of sets) out.push(...at.reduceRight((inner, rule) => wrap(rule, inner), lines(hit.rule, selectors, media)));
      if (/animation: fms-u-/.test(hit.rule.css)) out.push(CALM(`.${escape(hit.token)}`));
    }
    return css(out);
  }

  return { BREAKPOINTS, STEPS, GROUPS, FAMILIES, STATES: [...STATE.values()], COLORS, PRIVATE, names, read, rename, tokens, css: full, only: onlyUsed };
});
