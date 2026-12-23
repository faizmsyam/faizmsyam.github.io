/*! FMS Design System v1.0.0 | MIT License | (c) 2026 FMS Projects */
/* Runs before first paint: restores the saved theme and writes it as CSS custom properties. */
(function () {
  'use strict';
  const T = window.FmsTheme;
  const KEY = 'fms-theme';
  const read = () => {
    try {
      return JSON.parse(localStorage.getItem(KEY)) || {};
    } catch {
      return {};
    }
  };
  const saved = read();
  const state = { ...T.DEFAULTS };
  if (T.PALETTES.some(p => p.id === saved.palette)) state.palette = saved.palette;
  if (saved.brand && T.parseHex(saved.brand)) state.brand = saved.brand;
  for (const [key, min, max] of [['radius', 0, 28], ['bounce', 0, 0.7], ['duration', 200, 900]]) {
    if (Number.isFinite(saved[key])) state[key] = Math.min(max, Math.max(min, saved[key]));
  }
  if (saved.mode === 'dark' || saved.mode === 'light') state.mode = document.documentElement.dataset.theme = saved.mode;

  const sheet = document.createElement('style');
  document.head.append(sheet);
  const vars = set => Object.entries(set).map(([k, v]) => `--fms-${k}:${v}`).join(';');

  function apply() {
    const t = T.build(state);
    const { bright, deep } = t.palette;
    const light = `color-scheme:light;${vars(t.light)};--field:${bright};--field-ink:${deep};--pale:${t.ramp[0].hex};--night:${deep}`;
    const dark = `color-scheme:dark;${vars(t.dark)};--field:${deep};--field-ink:${bright};--pale:${t.dark.subtle};--night:${T.lchToHex(0.17, T.hexToLch(deep).c * 0.6, T.hexToLch(deep).h)}`;
    sheet.textContent = `:root{${light};--bright:${bright};--deep:${deep};--fms-radius:${t.radius}px;--fms-dur:${t.motion.settle}ms;--fms-spring:${t.motion.css};--fms-font:${t.font}}
@media (prefers-color-scheme:dark){:root:not([data-theme=light]){${dark}}}
:root[data-theme=dark]{${dark}}
.tone-light{color-scheme:light;${vars(t.light)}}
.tone-pale,.tone-light.d-stage{--fms-subtle:color-mix(in oklab,var(--pale) 93%,var(--fms-brand-text))}
.tone-ink{color-scheme:dark;${vars(t.dark)};--fms-surface:${T.lchToHex(0.3, T.hexToLch(deep).c * 0.8, T.hexToLch(deep).h)};--fms-subtle:${T.lchToHex(0.36, T.hexToLch(deep).c * 0.9, T.hexToLch(deep).h)};--fms-line:${T.lchToHex(0.44, T.hexToLch(deep).c, T.hexToLch(deep).h)}}
.tone-bright{color-scheme:light;${vars(t.bright)}}`;
    window.FMS.theme = t;
    return t;
  }

  window.FMS = {
    state,
    theme: null,
    set(patch) {
      Object.assign(state, patch);
      if (patch.mode) document.documentElement.dataset.theme = patch.mode;
      const t = apply();
      try {
        localStorage.setItem(KEY, JSON.stringify(state));
      } catch {
        /* storage can be blocked; the theme still works for this visit */
      }
      window.dispatchEvent(new CustomEvent('fms:theme', { detail: t }));
      return t;
    },
  };
  apply();
})();
