/*! FMS Design System | MIT License | (c) 2026 FMS Projects */
/* Runs before first paint: restores the saved style and its settings, then writes them as CSS custom properties. */
(function () {
  'use strict';
  const T = window.FmsTheme;
  const root = document.documentElement;
  const KEY = 'fms-theme-2';
  const read = key => {
    try {
      return JSON.parse(localStorage.getItem(key)) || null;
    } catch {
      return null;
    }
  };
  // Before 2.0 one flat theme was saved; it belongs to the Global style.
  const old = read('fms-theme') || {};
  const saved = read(KEY) || { mode: old.mode, global: old };
  const asked = new URLSearchParams(location.search).get('gaya');
  const all = {
    style: T.STYLES[asked] ? asked : T.STYLES[saved.style] ? saved.style : 'global',
    mode: saved.mode === 'dark' || saved.mode === 'light' ? saved.mode : undefined,
    global: T.clean(saved.global, 'global'),
    corporate: T.clean(saved.corporate, 'corporate'),
  };

  const sheet = document.createElement('style');
  document.head.append(sheet);
  const vars = set => Object.entries(set).map(([k, v]) => `--fms-${k}:${v}`).join(';');

  function apply() {
    const t = T.build({ ...all[all.style], style: all.style });
    const { bright, deep } = t.palette;
    const plain = all.style === 'corporate';
    const link = vars(T.linked(t));
    const { h, c } = T.hexToLch(deep);
    const night = plain ? T.lchToHex(0.21, 0.02, h) : deep;
    const light = `color-scheme:light;${vars(t.light)};--field:${plain ? t.light.surface : bright};--field-ink:${plain ? t.light.ink : deep};--pale:${plain ? t.light.subtle : t.ramp[0].hex};--night:${night}`;
    const dark = `color-scheme:dark;${vars(t.dark)};--field:${plain ? t.dark.surface : deep};--field-ink:${plain ? t.dark.ink : bright};--pale:${t.dark.subtle};--night:${plain ? T.lchToHex(0.17, 0.012, h) : T.lchToHex(0.17, c * 0.6, h)}`;
    sheet.textContent = `:root{${light};${link};${vars(t.size)};--bright:${bright};--deep:${deep};--fms-font:${t.font}}
@media (prefers-color-scheme:dark){:root:not([data-theme=light]){${dark}}}
:root[data-theme=dark]{${dark}}
${T.touch(t)}
.tone-light{color-scheme:light;${vars(t.light)};${link}}
.tone-pale,.tone-light.d-stage{--fms-subtle:color-mix(in oklab,var(--pale) 93%,var(--fms-brand-text));${link}}
.tone-ink{color-scheme:dark;${vars(t.dark)};${link}}
${plain ? '' : `.tone-ink{--fms-surface:${T.lchToHex(0.3, c * 0.8, h)};--fms-subtle:${T.lchToHex(0.36, c * 0.9, h)};--fms-line:${T.lchToHex(0.44, c, h)}}`}
.tone-bright{color-scheme:light;${vars(t.bright)};${link}}`;
    root.dataset.style = all.style;
    if (all.mode) root.dataset.theme = all.mode;
    window.FMS.theme = t;
    return t;
  }

  window.FMS = {
    theme: null,
    /* The settings of the active style, plus which style and which mode. */
    get state() {
      return { ...all[all.style], style: all.style, mode: all.mode };
    },
    set({ style, mode, ...patch }) {
      const before = all.style;
      if (T.STYLES[style]) all.style = style;
      if (mode) all.mode = mode;
      all[all.style] = T.clean({ ...all[all.style], ...patch }, all.style);
      const t = apply();
      try {
        localStorage.setItem(KEY, JSON.stringify(all));
      } catch {
        /* storage can be blocked; the settings still work for this visit */
      }
      window.dispatchEvent(new CustomEvent('fms:theme', { detail: { theme: t, restyled: before !== all.style } }));
      return t;
    },
    /* A style with its own saved settings, also when it is not the active one. */
    themeOf: style => T.build({ ...all[style], style }),
    reset() {
      all[all.style] = { ...T.STYLES[all.style] };
      return window.FMS.set({});
    },
  };
  apply();
})();
