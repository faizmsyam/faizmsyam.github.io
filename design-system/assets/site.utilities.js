/*! FMS Design System | MIT License | (c) 2026 FMS Projects */
/* The "Utilitas" section: the playground, the list of classes and the downloads. */
(function () {
  'use strict';

  const U = window.FMS_UTIL;
  const T = window.FmsTheme;
  const FMS = window.FMS;
  const ICON = window.FmsIcons;
  const CATALOG = window.FMS_CATALOG || [];
  const { $, esc, copy, radios, codeBlock, download, scoped, prefs, setPref, isDark, bakeDart } = window.FMS_SITE;

  const options = { syntax: ['tailwind', 'bootstrap'].includes(prefs.syntax) ? prefs.syntax : 'both', prefix: /^[a-z][a-z0-9]*-$/.test(prefs.prefix) ? prefs.prefix : '' };
  const nameOf = token => U.rename(token, {}, options);
  const sheet = () => `/*! FMS Design System utilities v${T.VERSION} | MIT License | (c) 2026 FMS Projects */\n/* Muat setelah fms.css atau fms-corporate.css; nilainya ikut tema yang dimuat. */\n${T.bakeWeb(U.css(options), FMS.theme)}`;

  /* ---------- examples ---------- */
  const PLANS = [['Hemat', 'Rp 18.000', 'Satu desain dan cetak'], ['Lengkap', 'Rp 27.000', 'Dua desain, revisi, dan cetak'], ['Rapat', 'Rp 39.000', 'Semua layanan dan pendampingan']];
  const SAMPLES = [
    {
      id: 'kolom', name: 'Kolom',
      bootstrap: `<section class="container py-5">
  <h2 class="fs-2 fw-bolder mb-1">Paket layanan</h2>
  <p class="text-muted mb-4">Harga per paket, minimal 20 paket.</p>
  <div class="row g-4">
${PLANS.map(([name, price, what], i) => `    <div class="col-12 col-md-4">
      <div class="h-100 p-4 rounded border${i === 1 ? ' border-primary bg-primary-subtle' : ''}">
        <h3 class="fs-5 fw-bold mb-0">${name}</h3>
        <p class="fs-3 fw-bolder mb-1">${price}</p>
        <p class="text-muted mb-4">${what}</p>
        <button class="fms-button w-100"${i === 1 ? '' : ' data-variant="outline"'}>Pilih</button>
      </div>
    </div>`).join('\n')}
  </div>
</section>`,
      tailwind: `<section class="container py-5">
  <h2 class="text-3xl font-extrabold mb-1">Paket layanan</h2>
  <p class="text-muted mb-4">Harga per paket, minimal 20 paket.</p>
  <div class="grid gap-4 md:grid-cols-3">
${PLANS.map(([name, price, what], i) => `    <div class="p-4 rounded border${i === 1 ? ' border-brand bg-brand-soft' : ''}">
      <h3 class="text-lg font-bold mb-0">${name}</h3>
      <p class="text-2xl font-extrabold mb-1">${price}</p>
      <p class="text-muted mb-4">${what}</p>
      <button class="fms-button w-full"${i === 1 ? '' : ' data-variant="outline"'}>Pilih</button>
    </div>`).join('\n')}
  </div>
</section>`,
    },
    {
      id: 'kerangka', name: 'Kerangka',
      html: `<div class="layout-app" style="--side: 230px">
  <header class="flex items-center justify-between px-5 py-3 border-b">
    <strong class="text-lg font-extrabold">Tim gudang Rani</strong>
    <span class="text-sm text-muted">Shift pagi</span>
  </header>
  <aside class="p-3 bg-subtle">
    <nav class="flex lg:flex-col gap-1">
      <a href="#" class="px-3 py-2 rounded no-underline text-brand
                         bg-brand-soft font-semibold">Pesanan</a>
      <a href="#" class="px-3 py-2 rounded no-underline text-ink
                         hover:bg-surface">Menu</a>
      <a href="#" class="px-3 py-2 rounded no-underline text-ink
                         hover:bg-surface">Laporan</a>
    </nav>
  </aside>
  <main class="p-5">
    <h1 class="text-2xl font-extrabold mb-4">Pesanan masuk</h1>
    <div class="grid sm:grid-cols-2 gap-3">
      <div class="p-4 border rounded">Order 104, tiga barang</div>
      <div class="p-4 border rounded">Bungkus, Pak Dedi</div>
      <div class="p-4 border rounded">Order 109, dua barang</div>
    </div>
  </main>
  <footer class="px-5 py-3 border-t text-sm text-muted">Tersinkron 2 menit lalu</footer>
</div>`,
    },
    {
      id: 'bento', name: 'Bento',
      html: `<div class="layout-bento p-4">
  <div class="col-span-2 row-span-2 p-5 rounded-lg bg-brand
              flex flex-col justify-between">
    <p class="font-semibold">Terjual hari ini</p>
    <p class="text-5xl font-extrabold">Rp 4,2 jt</p>
  </div>
  <div class="p-5 rounded-lg bg-subtle">
    <p class="text-muted mb-1">Pesanan</p>
    <p class="text-3xl font-extrabold tabular-nums">128</p>
  </div>
  <div class="p-5 rounded-lg bg-success-subtle">
    <p class="mb-1">Siap diantar</p>
    <p class="text-3xl font-extrabold tabular-nums">17</p>
  </div>
  <div class="col-span-2 p-5 rounded-lg border">
    <p class="text-muted mb-1">Paling laris</p>
    <p class="text-xl font-bold">Kartu undangan</p>
  </div>
</div>`,
    },
    {
      id: 'bilah', name: 'Bilah atas',
      html: `<header class="flex items-center gap-4 px-5 py-3 border-b">
  <strong class="text-lg font-extrabold">Tim gudang Rani</strong>
  <nav class="hidden md:flex gap-5 ms-auto">
    <a href="#" class="text-ink no-underline hover:underline">Menu</a>
    <a href="#" class="text-ink no-underline hover:underline">Cabang</a>
    <a href="#" class="text-ink no-underline hover:underline">Kontak</a>
  </nav>
  <button class="fms-button ms-auto md:ms-0">Pesan</button>
</header>
<p class="p-5 text-muted md:hidden">Menunya muncul mulai 768 px. Geser lebar layarnya.</p>
<div class="layout-reel p-5" style="--min: 230px">
  <div class="p-5 rounded bg-subtle">Kartu undangan</div>
  <div class="p-5 rounded bg-subtle">Soto Lamongan</div>
  <div class="p-5 rounded bg-subtle">Gado-gado</div>
  <div class="p-5 rounded bg-subtle">Es kelapa jeruk</div>
</div>`,
    },
    {
      id: 'gerak', name: 'Gerak',
      html: `<div class="grid-fill-md gap-4 p-5">
  <a href="#" class="group p-5 rounded border no-underline text-ink
                     transition hover:-translate-y-1 hover:shadow">
    <p class="text-lg font-bold mb-1">Laporan harian</p>
    <p class="text-brand transition group-hover:translate-x-1">Buka laporan</p>
  </a>
  <div class="flex items-center gap-3 p-5 rounded border">
    <i class="size-6 rounded-full border-4 border-line
              border-t-[var(--fms-brand)] animate-spin"></i>
    Menyimpan pesanan
  </div>
  <div class="relative p-5 rounded border">
    <i class="absolute top-4 right-4 size-3 rounded-full bg-danger animate-ping"></i>
    <i class="absolute top-4 right-4 size-3 rounded-full bg-danger"></i>
    <p class="font-bold mb-1">Tim gudang</p>
    <p class="text-muted">3 pesanan baru</p>
  </div>
</div>`,
    },
    {
      id: 'artikel', name: 'Artikel',
      html: `<article class="prose p-5">
  <h2>Menyimpan bumbu supaya tahan lama</h2>
  <p>Bumbu halus cepat asam kalau kena udara. Simpan dalam wadah kecil,
     cukup untuk <a href="#">sekali produksi</a>.</p>
  <ol>
    <li>Tumis dulu sampai airnya habis.</li>
    <li>Dinginkan, lalu tutup rapat.</li>
    <li>Tulis tanggalnya di wadah.</li>
  </ol>
  <blockquote>Di kulkas tahan seminggu, di freezer tahan sebulan.</blockquote>
  <table>
    <tr><th>Bumbu</th><th>Kulkas</th><th>Freezer</th></tr>
    <tr><td>Merah</td><td>7 hari</td><td>30 hari</td></tr>
    <tr><td>Kuning</td><td>5 hari</td><td>30 hari</td></tr>
  </table>
</article>`,
    },
  ];

  /* Rewrites every class in the markup to the chosen style. */
  const inClasses = (html, change) => html.replace(/(\bclass=")([^"]*)(")/g, (_, a, list, z) => a + list.replace(/\S+/g, change) + z);
  const sampleText = s => (s.html ? inClasses(s.html, t => (options.syntax === 'both' ? nameOf(t) : U.rename(U.rename(t, {}, { syntax: options.syntax }), { syntax: options.syntax }, options))) : inClasses(s[options.syntax === 'tailwind' ? 'tailwind' : 'bootstrap'], nameOf));

  /* ---------- the playground ---------- */
  const text = $('try-text');
  const page = $('try-page');
  const stage = $('try-stage');
  const shadow = page.attachShadow({ mode: 'open' });
  document.head.append(Object.assign(document.createElement('style'), { textContent: U.PRIVATE.map(name => `@property --fms-${name}{syntax:"*";inherits:false}`).join('') }));

  const roots = new Map(CATALOG.flatMap(c => [...c.html.matchAll(/class="([^"]+)"/g)].flatMap(m => m[1].split(' ')).filter(name => name.startsWith('fms-')).map(name => [name, c])).reverse());
  const ownWord = token => /^(fms-|is-)/.test(token) || token === `${options.prefix}group` || token === `${options.prefix}peer`;
  const known = token => ownWord(token) || !!U.read(token, options);

  function paint(html) {
    const piece = (kind, s) => `<span class="t-${kind}">${esc(s)}</span>`;
    return html
      .split(/(<!--[\s\S]*?-->|<[^>]*>)/)
      .map(part => {
        if (part.startsWith('<!--')) return piece('c', part);
        if (part[0] !== '<') return esc(part);
        let out = '';
        let last = 0;
        for (const m of part.matchAll(/^<\/?[\w-]+|([\w:@-]+)="([^"]*)"|\/?>$/g)) {
          out += esc(part.slice(last, m.index));
          last = m.index + m[0].length;
          if (m[1] === undefined) out += piece('k', m[0]);
          else if (m[1] !== 'class') out += `${piece('f', m[1])}="${piece('s', m[2])}"`;
          else out += `${piece('f', 'class')}="${m[2].replace(/\s+|\S+/g, t => (/\s/.test(t) ? t : known(t) ? piece(t.startsWith('fms-') ? 'n' : 's', t) : `<span class="t-bad">${esc(t)}</span>`))}"`;
        }
        return out + esc(part.slice(last));
      })
      .join('');
  }

  /* The text is the visitor's own, but it still runs in this page: no scripts, no handlers. */
  function clean(html) {
    const doc = new DOMParser().parseFromString(html, 'text/html');
    for (const el of doc.body.querySelectorAll('*')) {
      if (/^(script|style|link|meta|base|iframe|object|embed|template|frame)$/.test(el.localName)) {
        el.remove();
        continue;
      }
      for (const { name, value } of [...el.attributes]) if (/^on|^srcdoc$/i.test(name) || (/^(href|src|action|formaction|xlink:href)$/i.test(name) && !/^(#|\/|https?:|data:image\/)/i.test(value.trim()))) el.removeAttribute(name);
    }
    return doc.body.innerHTML;
  }

  const classesIn = html => new Set([...html.matchAll(/\bclass="([^"]*)"/g)].flatMap(m => m[1].split(/\s+/)).filter(Boolean));
  const smallCss = html => U.only([...classesIn(html)].join(' '), options);

  let sample = SAMPLES.some(s => s.id === prefs.sample) ? prefs.sample : 'kolom';
  let touched = false;
  function render() {
    const html = text.value;
    $('try-paint').innerHTML = `${paint(html)}\n`;
    const used = classesIn(html);
    const unknown = [...used].filter(t => !known(t));
    $('try-note').textContent = unknown.length ? `Tidak dikenal: ${unknown.slice(0, 4).join(', ')}${unknown.length > 4 ? `, dan ${unknown.length - 4} lagi` : ''}` : `${[...used].filter(t => !ownWord(t)).length} kelas, semuanya dikenal`;
    $('try-note').classList.toggle('is-bad', unknown.length > 0);
    const parts = [...used].map(t => roots.get(t)).filter((c, i, all) => c && all.indexOf(c) === i);
    // Container queries stand in for the screen, so the slider can change it.
    const css = U.only([...used].join(' '), { ...options, at: 'container', dark: isDark() })
      .replace(/100dvh/g, '460px')
      .replace(/100vw/g, '100cqw');
    shadow.innerHTML = `<style>:host{font:var(--fms-text)/1.5 var(--fms-font);color:var(--fms-ink)}${parts.map(c => T.sheetOf(c, FMS.state.style)).join('\n')}\n${css}</style>${clean(html)}`;
    for (const c of parts) {
      try {
        c.js?.(scoped(shadow));
      } catch (error) {
        console.error(`FMS playground "${c.id}"`, error);
      }
    }
    fitPage();
  }
  shadow.addEventListener('click', e => e.target.closest('a') && e.preventDefault());

  const width = $('try-width');
  function fitPage() {
    const w = +width.value;
    const room = stage.clientWidth;
    const k = Math.min(1, room / w);
    page.style.cssText = `width:${w}px;transform:scale(${k})`;
    stage.style.height = `${Math.min(620, Math.max(300, page.offsetHeight * k))}px`;
    const point = U.BREAKPOINTS.filter(([, px]) => w >= px).at(-1)?.[0];
    $('try-out').textContent = `${w} px${point ? `, ${options.syntax === 'bootstrap' && point === '2xl' ? 'xxl' : point}` : ''}`;
    for (const b of $('try-stops').children) b.setAttribute('aria-pressed', +b.dataset.px === w);
  }
  width.oninput = fitPage;
  // Fitting changes the size again, so it waits for the next frame.
  let fitting = 0;
  const refit = new ResizeObserver(() => {
    cancelAnimationFrame(fitting);
    fitting = requestAnimationFrame(fitPage);
  });
  refit.observe(stage);
  refit.observe(page);
  function drawStops() {
    $('try-stops').innerHTML = [['Ponsel', 392], ...U.BREAKPOINTS].map(([name, px]) => `<button type="button" data-px="${px}" style="--at:${((px - width.min) / (width.max - width.min)).toFixed(4)}">${options.syntax === 'bootstrap' && name === '2xl' ? 'xxl' : name}</button>`).join('');
  }
  $('try-stops').onclick = e => {
    const px = e.target.closest('[data-px]')?.dataset.px;
    if (!px) return;
    width.value = px;
    fitPage();
  };

  let wait;
  text.addEventListener('input', () => {
    touched = true;
    $('try-paint').innerHTML = `${paint(text.value)}\n`;
    clearTimeout(wait);
    wait = setTimeout(render, 160);
  });
  const tabs = $('try-tabs');
  tabs.innerHTML = SAMPLES.map(s => `<button type="button" role="tab" data-sample="${s.id}">${s.name}</button>`).join('');
  function load(id) {
    sample = id;
    touched = false;
    setPref({ sample: id });
    for (const b of tabs.children) {
      const on = b.dataset.sample === id;
      b.setAttribute('aria-selected', on);
      b.tabIndex = on ? 0 : -1;
    }
    text.value = sampleText(SAMPLES.find(s => s.id === id));
    render();
    $('try-code').scrollTo(0, 0);
  }
  tabs.onclick = e => e.target.dataset.sample && load(e.target.dataset.sample);
  tabs.onkeydown = e => {
    const dir = { ArrowRight: 1, ArrowLeft: -1 }[e.key];
    if (!dir) return;
    e.preventDefault();
    e.stopPropagation();
    const next = tabs.children[([...tabs.children].indexOf(e.target) + dir + SAMPLES.length) % SAMPLES.length];
    next.focus();
    next.click();
  };
  $('try-copy').innerHTML = `${ICON.svg('copy')}Salin CSS`;
  $('try-copy').onclick = () => copy(smallCss(text.value), 'CSS untuk contoh ini');

  /* ---------- the list of classes ---------- */
  const list = $('u-list');
  const sides = { margin: 'mb', padding: 'px', gap: 'gap', gutter: 'g', negative: '-mt' };
  let group = 'layout';

  /* CSS as a reader wants it: the theme's values filled in, sums worked out. */
  function readable(css) {
    const t = FMS.theme;
    const set = { ...(isDark() ? t.dark : t.light), ...t.size, font: t.font };
    for (const [k, v] of Object.entries(t.links)) set[k] = v ? set[v] : 'transparent';
    const words = { bg: 'warna latar', fg: 'warna teks', bd: 'warna garis' };
    let out = css.replace(/var\(--fms-(bg|fg|bd), (?:[^()]|\([^()]*\))*\)/g, (_, k) => `(${words[k]})`).split('; ').filter((part, i, all) => !part.startsWith('--fms-') || all.length === 1 || /^--fms-(gx|gy|ring|from|via|to)/.test(part)).join('; ').replace(/~/g, '');
    for (let before; before !== out; ) {
      before = out;
      out = out.replace(/var\(--fms-([\w-]+)(?:,\s*((?:[^()]|\((?:[^()]|\([^()]*\))*\))*))?\)/g, (all, name, fallback) => (/^(gx|gy|tx|ty|bg|fg|bd)$/.test(name) ? all : (set[name] ?? fallback ?? all)));
      out = out.replace(/calc\((-?[\d.]+)px ([*+-]) (-?[\d.]+)(?:px)?\)/g, (_, a, op, b) => `${+(op === '*' ? a * b : op === '+' ? +a + +b : a - b).toFixed(2)}px`);
      out = out.replace(/(margin|padding)-left: ([^;]+); \1-right: \2(?=;|$)/, '$1-inline: $2').replace(/(margin|padding)-top: ([^;]+); \1-bottom: \2(?=;|$)/, '$1-block: $2');
      if (!/var\(--fms-(?!gx|gy|tx|ty|bg|fg|bd)/.test(out)) out = out.replace(/var\(--fms-\w+,\)\s*/g, '').trim();
    }
    return out;
  }

  const SHOWN = {
    background: css => css, color: css => `${css};background:currentColor`, 'border-color': css => `background:${css.match(/border-color: ([^;]+)/)?.[1]}`, link: css => (/^[^;]*color: /.test(css.replace(/--fms-\w+: [^;]+; /, '')) ? `${css};background:currentColor` : ''),
    rounded: css => `${css.replace(/999px/, '99px')};background:var(--fms-brand)`, shadow: css => `${css.replace(/(\d+)px (\d+)px/, (_, y, b) => `${Math.min(8, y)}px ${Math.min(16, b)}px`)};background:var(--fms-surface)`, border: css => css, gradient: css => (/gradient\(/.test(css) ? `--fms-from:var(--fms-brand);--fms-to:var(--fms-brand-soft);${css}` : ''), opacity: css => `${css};background:var(--fms-ink)`,
    svg: css => (/^(fill|stroke): (?!none)/.test(css) ? `background:${css.split(': ')[1]}` : ''),
  };
  const DEMOS = {
    'layout-app': ['--side:34px;min-height:0;height:100%;gap:3px;grid-template-rows:10px 1fr 9px', '<p class="header"></p><p class="aside"></p><p class="main big"></p><p class="footer"></p>'],
    'layout-sidebar': ['--side:30px;--gap:4px;height:100%', '<p></p><p class="big"></p>'],
    'layout-split': ['--min:36px;--gap:4px;height:100%', '<p class="big"></p><p class="big"></p>'],
    'layout-center': ['min-height:0;height:100%;padding:0', '<p class="big" style="width:44px;height:26px"></p>'],
    'layout-cover': ['min-height:0;height:100%;gap:3px;grid-template-rows:10px 1fr 9px', '<p></p><p class="big"></p><p></p>'],
    'layout-bento': ['--min:0;--gap:4px;height:100%;grid-template-rows:1fr 1fr', '<p class="big" style="grid-area:span 2/span 2"></p><p></p><p></p><p style="grid-column:span 2"></p>'],
    'layout-masonry': ['--min:28px;--gap:4px;height:100%;column-fill:auto', '<p style="height:26px"></p><p class="big" style="height:32px"></p><p class="big" style="height:42px"></p><p style="height:16px"></p><p style="height:20px"></p><p class="big" style="height:38px"></p>'],
    'layout-reel': ['--min:42px;--gap:4px;height:100%;overflow:hidden', '<p class="big"></p><p></p><p class="big"></p><p></p>'],
    'layout-cluster': ['--gap:4px;align-content:center;height:100%', '<p style="width:30px;height:13px"></p><p class="big" style="width:46px;height:13px"></p><p style="width:24px;height:13px"></p><p style="width:38px;height:13px"></p><p class="big" style="width:28px;height:13px"></p>'],
    'layout-section': ['padding-block:18px;height:100%;background:color-mix(in oklab,var(--fms-brand) 14%,var(--fms-surface))', '<p class="big" style="height:100%"></p>'],
    'layout-bleed': ['width:auto;margin:0;height:100%;display:grid;gap:4px;grid-template-rows:1fr 1.4fr 1fr', '<p style="margin-inline:22px"></p><p class="big"></p><p style="margin-inline:22px"></p>'],
  };

  const shownNames = rule => {
    const all = U.names(rule, options);
    if (options.syntax !== 'both') return all.slice(0, 2);
    const [tw] = U.names(rule, { ...options, syntax: 'tailwind' });
    const [bs] = U.names(rule, { ...options, syntax: 'bootstrap' });
    return [...new Set([tw, bs])].filter(Boolean);
  };
  const attr = s => esc(s);
  function row(rule, { bar } = {}) {
    const names = shownNames(rule);
    if (!names.length) return '';
    const css = readable(rule.css);
    const look = SHOWN[rule.family]?.(rule.css.replace(/~/g, ''));
    const plain = rule.names[0].replace(/^[tb]:/, '');
    const share = /^(row|row-cols|width)$/.test(rule.family) && css.match(/(?:width|margin-left): ([\d.]+)%/)?.[1];
    const eg = DEMOS[plain] ? `<span class="u-demo" data-demo="${plain}"></span>` : bar !== undefined ? `<i class="u-bar-eg" style="width:${Math.min(100, bar)}%"></i>` : share ? `<i class="u-part" style="--w:${share}%"></i>` : look ? `<i class="u-eg" style="${attr(look)}"></i>` : '';
    return `<div class="u-row${DEMOS[plain] ? ' is-demo' : ''}">${bar === undefined ? eg : ''}<span class="u-names">${names.map(n => `<button type="button" data-class="${attr(n)}">${esc(n)}</button>`).join(' ')}${rule.rare ? '<em>berkas kecil</em>' : ''}</span><span class="u-css" title="${attr(css)}">${rule.about ? esc(rule.about) : esc(css)}</span>${bar === undefined ? '' : eg}</div>`;
  }
  function familyBlock(f) {
    const about = (more = '') => `<div class="u-about"><h4>${f.name}</h4>${f.note ? `<p>${f.note}</p>` : ''}${more}</div>`;
    const wides = f.rules.filter(rule => rule.wide && shownNames(rule).length);
    const wide = wides.find(rule => /-(4|1\/2|center)$/.test(rule.names[0])) ?? wides[Math.min(3, wides.length - 1)];
    const perScreen = rule => {
      const forms = options.syntax === 'both' ? [U.names(rule, { ...options, syntax: 'tailwind' }, 'md')[0], U.names(rule, { ...options, syntax: 'bootstrap' }, 'md')[0]] : [U.names(rule, options, 'md')[0]];
      const words = [...new Set(forms)].filter(Boolean);
      return words.length ? `<p class="u-wide">Per layar: ${words.map(w => `<code>${esc(w)}</code>`).join(' atau ')}</p>` : '';
    };
    if (!f.sides) {
      const rows = f.rules.map(rule => row(rule)).join('');
      return rows && `<section class="u-fam" data-family="${f.id}">${about(wide ? perScreen(wide) : '')}<div class="u-rows">${rows}</div></section>`;
    }
    // Spacing: pick the side once, then read the scale.
    const at = f.rules.filter(rule => rule.names.some(raw => raw.replace(/^[tb]:/, '').replace('|', '').replace(/-(\d[\d.]*|px|auto)$/, '') === sides[f.id]));
    const most = 24 * FMS.theme.state.space;
    const pick = `<div class="u-sides" role="radiogroup" aria-label="Sisi ${f.name.toLowerCase()}">${f.sides.map(s => `<button type="button" role="radio" data-side="${s}" aria-checked="${s === sides[f.id]}" tabindex="${s === sides[f.id] ? 0 : -1}">${esc(nameOf(`${s}-4`).replace(/-?4$/, ''))}</button>`).join('')}</div>`;
    return `<section class="u-fam" data-family="${f.id}">${about(`${pick}${perScreen(at.find(rule => /-4$/.test(rule.names[0])))}`)}<div class="u-rows is-scale">${at.map(rule => row(rule, { bar: (parseFloat(readable(rule.css).match(/: (-?[\d.]+)px/)?.[1] ?? 0) / most) * 100 })).join('')}</div></section>`;
  }

  function drawDemos() {
    for (const host of list.querySelectorAll('[data-demo]')) {
      const [style, html] = DEMOS[host.dataset.demo];
      const css = U.only(`${host.dataset.demo}`, { base: false, at: 'container' }).replace(/min-width: \d+px/g, 'min-width: 1px').replace(/> (header|aside|main|footer)/g, '> .$1');
      host.attachShadow({ mode: 'open' }).innerHTML = `<style>*{box-sizing:border-box;margin:0;background:color-mix(in oklab,var(--fms-brand) 38%,var(--fms-surface));border-radius:min(4px,calc(var(--fms-radius)*.4))}.big{background:var(--fms-brand)}style{display:none}${css}.${host.dataset.demo}{background:none;border-radius:0}</style><div class="${host.dataset.demo}" style="${style}">${html}</div>`;
    }
  }

  function drawList() {
    const q = $('u-q').value.trim().toLowerCase();
    $('u-groups').hidden = !!q;
    if (!q) {
      list.innerHTML = U.FAMILIES.filter(f => f.group === group).map(familyBlock).join('');
      $('u-found').textContent = '';
    } else {
      const words = q.replace(/^\./, '').split(/\s+/);
      const hits = [];
      for (const f of U.FAMILIES)
        for (const rule of f.rules) {
          const names = U.names(rule, options);
          if (!names.length) continue;
          const all = `${names.join(' ')} ${f.name} ${f.note} ${rule.about ?? ''} ${rule.css}`.toLowerCase();
          if (!words.every(w => all.includes(w))) continue;
          hits.push([names.includes(q) ? 0 : names.some(n => n.startsWith(q)) ? 1 : names.some(n => n.includes(q)) ? 2 : 3, rule]);
        }
      hits.sort((a, b) => a[0] - b[0]);
      // A class that is not listed but still means something, such as md:hover:bg-brand/20.
      const made = U.read($('u-q').value.trim(), options);
      const extra = made && !hits.some(([rank]) => rank === 0) ? `<pre class="u-made" tabindex="0"><code>${esc(U.only($('u-q').value.trim(), { ...options, base: false }).trim())}</code></pre><p class="hint">Dibaca dari namanya, jadi hanya ada di berkas kecil, bukan di berkas lengkap.</p>` : '';
      list.innerHTML = `${extra}<div class="u-rows">${hits.slice(0, 90).map(([, rule]) => row(rule)).join('')}</div>${hits.length > 90 ? `<p class="hint">Dan ${hits.length - 90} kelas lain. Tulis lebih lengkap untuk mempersempit.</p>` : ''}${!hits.length && !made ? `<p class="hint">Tidak ada kelas yang cocok dengan ${esc($('u-q').value)}.</p>` : ''}`;
      $('u-found').textContent = `${hits.length} kelas cocok`;
    }
    drawDemos();
  }
  $('u-groups').innerHTML = U.GROUPS.map(([id, name]) => `<button type="button" data-group="${id}" aria-pressed="${id === group}">${name}</button>`).join('');
  $('u-groups').onclick = e => {
    const b = e.target.closest('[data-group]');
    if (!b) return;
    group = b.dataset.group;
    for (const x of $('u-groups').children) x.setAttribute('aria-pressed', x === b);
    drawList();
  };
  $('u-q').addEventListener('input', drawList);
  const pickSide = b => {
    const id = b.closest('[data-family]').dataset.family;
    sides[id] = b.dataset.side;
    drawList();
    list.querySelector(`[data-family="${id}"] [data-side="${sides[id]}"]`).focus({ preventScroll: true });
  };
  list.addEventListener('click', e => {
    const name = e.target.closest('[data-class]')?.dataset.class;
    if (name) copy(name, name);
    const side = e.target.closest('[data-side]');
    if (side) pickSide(side);
  });
  list.addEventListener('keydown', e => {
    const dir = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[e.key];
    const b = dir && e.target.closest('[data-side]');
    if (!b) return;
    e.preventDefault();
    e.stopPropagation();
    const all = [...b.parentElement.children];
    pickSide(all[(all.indexOf(b) + dir + all.length) % all.length]);
  });

  /* ---------- states and screens ---------- */
  function drawStates() {
    const boot = options.syntax === 'bootstrap';
    const p = options.prefix;
    $('u-states-lead').innerHTML = boot
      ? `Ukuran layar ditulis di tengah nama, keadaan di belakang: <code>${p}col-md-6</code>, <code>${p}bg-light-hover</code>. Penulisan Tailwind bisa menumpuk keduanya dan menerima selektor bebas.`
      : `Ditulis di depan kelas mana pun dan bisa ditumpuk: <code>md:hover:${p}bg-brand</code>. Berkas lengkap memuat gabungan yang paling sering dipakai, berkas kecil memuat semua yang kamu tulis.`;
    const screens = U.BREAKPOINTS.map(([name, px]) => [boot ? `-${name === '2xl' ? 'xxl' : name}-` : `${name}:`, `Mulai ${px.toLocaleString('id-ID')} px`]);
    const FIRST = ['hover', 'focus', 'focus-visible', 'active', 'disabled', 'dark', 'print', 'first', 'last', 'odd', 'even', 'checked', 'open', 'invalid'];
    const place = s => (FIRST.includes(s.id) ? FIRST.indexOf(s.id) : FIRST.length);
    const states = [...U.STATES].sort((a, b) => place(a) - place(b)).filter(s => !boot || !/^(print|dark)$/.test(s.id)).map(s => [boot ? `-${s.id}` : `${s.id}:`, s.about]);
    const free = boot
      ? [[`${p}d-print-none`, 'Hilang saat dicetak'], [`${p}d-dark-none`, 'Hilang di mode gelap'], ['-group-hover', `Saat induk ber-kelas ${p}group ditunjuk`], ['-peer-checked', `Saat saudara ber-kelas ${p}peer terpilih`]]
      : [['max-md:', 'Di bawah 768 px'], ['min-[900px]:', 'Ukuran layar bebas'], ['@md:', `Lebar ${p}@container di atasnya, mulai 448 px`], ['group-hover:', `Saat induk ber-kelas ${p}group ditunjuk`], ['peer-checked:', `Saat saudara ber-kelas ${p}peer terpilih`], ['has-[:checked]:', 'Punya anak yang cocok'], ['aria-expanded:', 'Atribut aria bernilai true'], ['data-[state=open]:', 'Atribut data bernilai tertentu'], ['not-first:', 'Kebalikan dari keadaan'], ['*:', 'Semua anak langsung'], ['[&>p]:', 'Selektor bebas']];
    $('u-states').innerHTML = [...screens, ...states, ...free].map(([name, about]) => `<div><code>${esc(name)}</code><span>${esc(about)}</span></div>`).join('');
  }

  /* ---------- Flutter ---------- */
  const DART_SAMPLE = `import 'package:flutter/material.dart';

import 'fms_theme.dart';
import 'fms_utilities.dart';

class PaketLayanan extends StatelessWidget {
  const PaketLayanan({super.key});

  @override
  Widget build(BuildContext context) => FmsContainer(
    child: FmsVStack(
      children: <Widget>[
        const Text('Paket layanan').text3xl().heavy(),
        const Text('Harga per paket, minimal 20 paket.').muted(),
        // Satu kolom di ponsel, tiga kolom mulai 768 px.
        FmsCols(
          gap: 4,
          children: <FmsCol>[
            for (final (String nama, String harga) in <(String, String)>[
              ('Hemat', 'Rp 18.000'),
              ('Lengkap', 'Rp 27.000'),
              ('Rapat', 'Rp 39.000'),
            ])
              FmsCol(
                span: 12,
                md: 4,
                child: FmsVStack(
                  gap: 1,
                  children: <Widget>[
                    Text(nama).textLg().bold(),
                    Text(harga).text2xl().heavy(),
                  ],
                ).p(4).box(),
              ),
          ],
        ),
      ],
    ).py(5),
  );
}
`;
  const dartUtilities = () => bakeDart(`${T.DART_HEAD}\n${window.FMS_UTIL_DART}`);
  let dartTab = 'contoh';
  const drawDart = () =>
    codeBlock($('u-dart'), [
      { id: 'contoh', name: 'Contoh', label: 'Contoh Flutter', lang: 'dart', text: () => bakeDart(DART_SAMPLE) },
      { id: 'berkas', name: 'fms_utilities.dart', label: 'fms_utilities.dart', lang: 'dart', text: dartUtilities },
    ], dartTab, id => {
      dartTab = id;
      drawDart();
    });

  /* ---------- names, prefix, download ---------- */
  const kb = n => `${Math.round(n / 1024).toLocaleString('id-ID')} KB`;
  let sizeRun = 0;
  async function drawSize() {
    const run = ++sizeRun;
    const css = sheet();
    $('u-save').innerHTML = `${ICON.svg('download')}fms-utilities.css`;
    let packed = '';
    if (window.CompressionStream) {
      const zipped = await new Response(new Blob([css]).stream().pipeThrough(new CompressionStream('gzip'))).blob();
      if (run !== sizeRun) return;
      packed = `, ${kb(zipped.size)} setelah gzip`;
    }
    const total = U.FAMILIES.flatMap(f => f.rules).filter(rule => !rule.rare && U.names(rule, options).length).length;
    $('u-note').textContent = `Berkas lengkap ${kb(css.length)}${packed}, ${total.toLocaleString('id-ID')} aturan dasar.${options.prefix ? '' : ' Isi awalan, misalnya f-, kalau halamannya sudah memuat Bootstrap atau Tailwind.'}`;
  }
  function drawWords() {
    const step = FMS.theme.state.space;
    $('u-step').textContent = `${step} px`;
    $('u-px').textContent = `${step * 4} px`;
    $('u-eg').textContent = nameOf('mb-4');
  }
  function renamed(before) {
    setPref({ syntax: options.syntax, prefix: options.prefix });
    if (touched) {
      text.value = inClasses(text.value, t => U.rename(t, before, options));
      render();
    } else load(sample);
    drawStops();
    fitPage();
    drawList();
    drawStates();
    drawWords();
    drawSize();
  }
  const setSyntax = radios($('u-syntax'), options.syntax, v => {
    const before = { ...options };
    options.syntax = v;
    renamed(before);
  });
  setSyntax(options.syntax);
  $('u-prefix').value = options.prefix;
  $('u-prefix').addEventListener('input', e => {
    const word = e.target.value.toLowerCase().replace(/[^a-z0-9]/g, '').replace(/^\d+/, '');
    const before = { ...options };
    options.prefix = word ? `${word}-` : '';
    if (before.prefix !== options.prefix) renamed(before);
  });
  $('u-prefix').addEventListener('change', e => (e.target.value = options.prefix));
  $('u-save').onclick = () => download('fms-utilities.css', sheet());

  /* ---------- in step with the theme ---------- */
  let late;
  const redraw = () => {
    clearTimeout(late);
    late = setTimeout(() => {
      render();
      drawList();
      drawWords();
      drawSize();
    }, 140);
  };
  addEventListener('fms:theme', redraw);
  new MutationObserver(redraw).observe(document.documentElement, { attributes: true, attributeFilter: ['data-theme'] });
  matchMedia('(prefers-color-scheme: dark)').addEventListener('change', redraw);

  width.value = innerWidth < 700 ? 392 : 800;
  drawStops();
  drawStates();
  drawWords();
  drawDart();
  // The rest is heavy enough to wait until someone comes near.
  const start = new IntersectionObserver(
    entries => {
      if (!entries.some(e => e.isIntersecting)) return;
      start.disconnect();
      load(sample);
      drawList();
      drawSize();
    },
    { rootMargin: '900px 0px' }
  );
  start.observe($('utilitas'));

  Object.assign(window.FMS_KIT, { utilities: sheet, utilitiesFor: smallCss, dartUtilities, dartUtilitiesSample: () => bakeDart(DART_SAMPLE) });
})();
