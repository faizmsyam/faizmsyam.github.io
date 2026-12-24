/*! FMS Design System | MIT License | (c) 2026 FMS Projects */
// Builds the docs catalog, dist/ and the Flutter package.
//   node tools/build.mjs
// Sources: web/<id>/<id>.{html,css,js,corporate.css}, flutter/lib/src/*.dart, tools/catalog.mjs
// Settings: fms.config.json
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { CATEGORIES, COMPONENTS } from './catalog.mjs';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const require = createRequire(import.meta.url);
const T = require('../assets/theme.js');
const read = file => fs.readFileSync(path.join(root, file), 'utf8');
const readIf = file => (fs.existsSync(path.join(root, file)) ? read(file) : '');
const write = (file, text) => {
  fs.mkdirSync(path.dirname(path.join(root, file)), { recursive: true });
  fs.writeFileSync(path.join(root, file), text);
};
const fail = message => {
  console.error(`Build gagal: ${message}`);
  process.exit(1);
};

/* ---------- which Material library the Flutter code imports ---------- */
const MATERIAL = {
  material_ui: { uri: 'package:material_ui/material_ui.dart', sdk: '^3.13.0', flutter: '>=3.47.0', dependency: '\n  material_ui: ^1.0.0' },
  flutter: { uri: 'package:flutter/material.dart', sdk: '^3.6.0', flutter: '>=3.27.0', dependency: '' },
};
const config = JSON.parse(read('fms.config.json'));

/* ---------- settings: each style keeps its own ---------- */
const NUMBERS = Object.fromEntries([...T.SETTINGS.map(x => [x.key, [x.min, x.max]]), ['shadow', [0, 200]], ['bounce', [0, 0.7]], ['duration', [200, 900]]]);
function settings(style) {
  // Before 2.0 the file held one flat theme; those keys still mean the Global style.
  const { palette, brand, radius, bounce, duration } = config;
  const input = { ...(style === 'global' ? { palette, brand, radius, bounce, duration } : {}), ...config[style] };
  for (const [key, value] of Object.entries(input)) {
    if (value === undefined || value === null) continue;
    const where = `fms.config.json, ${style}.${key}`;
    if (key === 'palette' && !T.PALETTES.some(p => p.id === value)) fail(`${where}: "${value}" tidak dikenal, pilih ${T.PALETTES.map(p => p.id).join(', ')}`);
    else if (key === 'brand' && !T.parseHex(value)) fail(`${where}: "${value}" bukan kode hex`);
    else if (T.CHOICES[key] && !T.CHOICES[key].includes(value)) fail(`${where}: "${value}" tidak dikenal, pilih ${T.CHOICES[key].join(' atau ')}`);
    else if (NUMBERS[key] && !(value >= NUMBERS[key][0] && value <= NUMBERS[key][1])) fail(`${where}: isi angka ${NUMBERS[key].join(' sampai ')}`);
    else if (!(key in T.STYLES[style])) fail(`${where} tidak dikenal, pilih ${Object.keys(T.STYLES[style]).join(', ')}`);
  }
  return T.build({ ...T.clean(input, style), style });
}
const theme = settings('global');
const corporate = settings('corporate');
const wanted = config.components ?? 'all';
if (wanted !== 'all') {
  const unknown = [].concat(wanted).filter(id => !COMPONENTS.some(c => c.id === id));
  if (unknown.length) fail(`fms.config.json, components: ${unknown.join(', ')} tidak ada`);
}
const material = MATERIAL[config.flutterImport];
if (!material) fail(`flutterImport "${config.flutterImport}" tidak dikenal, pilih material_ui atau flutter`);
const swap = (text, uri) => text.replace(/^import 'package:(?:material_ui\/material_ui|flutter\/material)\.dart';$/m, `import '${uri}';`);

const pubspec = (name, description, extra) => `name: ${name}
description: ${description}
version: ${T.VERSION}
publish_to: none

environment:
  sdk: ${material.sdk}
  flutter: "${material.flutter}"

dependencies:
  flutter:
    sdk: flutter${extra}${material.dependency}

flutter:
  uses-material-design: true
`;

function readWeb(id) {
  const at = `web/${id}/${id}`;
  const [html, css, corporateCss, js] = [read(`${at}.html`), read(`${at}.css`), readIf(`${at}.corporate.css`), readIf(`${at}.js`)].map(text => text.trimEnd());
  if (js.includes("'--motion'") && !css.includes('--motion:')) fail(`${at}.js membaca --motion, tapi ${at}.css tidak menulisnya`);
  if (js) new vm.Script(`(function (document) {${js}\n})`, { filename: `${at}.js` });
  return { html, css, corporate: corporateCss, js };
}

/* Parts that many widgets share travel inside fms_theme.dart, so a copied widget needs one extra file only. */
const shared = read('tools/shared.dart');
const themeDart = () => `${T.toFlutter(theme, corporate)}\n${shared}`;

const quote = text => '`' + text.replace(/\\/g, '\\\\').replace(/`/g, '\\`').replace(/\$\{/g, '\\${') + '`';

const items = COMPONENTS.map(meta => {
  const file = meta.id.replace(/-/g, '_');
  const web = readWeb(meta.id);
  if (meta.web) return { ...meta, ...web, dart: '' }; // a few parts only make sense on the web
  const path = `flutter/lib/src/fms_${file}.dart`;
  const source = read(path).trim() + '\n';
  write(path, swap(source, material.uri));
  // The docs swap the import themselves, so the catalog always holds the classic one.
  return { ...meta, ...web, dart: swap(source, MATERIAL.flutter.uri), file };
});

/* Two files that declare the same class would clash in the all-in-one Dart file. */
const owners = new Map();
for (const item of items) {
  for (const [, name] of item.dart.matchAll(/^(?:abstract |sealed |final |base )*(?:class|enum|mixin|typedef) (\w+)/gm)) {
    if (owners.has(name)) fail(`class ${name} ada di ${owners.get(name)} dan ${item.id}`);
    owners.set(name, item.id);
  }
}
const keyframes = new Map();
for (const item of items) {
  for (const [, name] of `${item.css}\n${item.corporate}`.matchAll(/@keyframes ([\w-]+)/g)) {
    if (keyframes.has(name)) fail(`@keyframes ${name} dipakai dua kali`);
    keyframes.set(name, item.id);
  }
}

/* ---------- docs catalog ---------- */
const fields = ['id', 'name', 'cat', 'tone', 'size', 'place', 'pops', 'lang', 'web', 'instead', 'scroll', 'hint', 'about', 'tags', 'when', 'attrs', 'params', 'a11y', 'usage', 'state'];
const catalog = items.map(item => {
  const meta = fields.filter(key => item[key] !== undefined).map(key => `    ${key}: ${JSON.stringify(item[key])},`).join('\n');
  const js = item.js ? `\n    js: function (document) {\n${item.js}\n    },` : '';
  return `  {\n${meta}\n    html: ${quote(item.html)},\n    css: ${quote(item.css)},${item.corporate ? `\n    corporate: ${quote(item.corporate)},` : ''}${js}\n    dart: ${quote(item.dart)},\n  },`;
});
write('assets/catalog.js', `${T.HEAD}\n/* Generated by tools/build.mjs. Edit web/, flutter/lib/src or tools/catalog.mjs instead. */\nwindow.FMS_SHARED = ${quote(shared)};\nwindow.FMS_CATEGORIES = ${JSON.stringify(CATEGORIES)};\nwindow.FMS_CATALOG = [\n${catalog.join('\n')}\n];\n`);

/* ---------- all-in-one files: one stylesheet per style, one script for both ---------- */
const picked = wanted === 'all' ? items : items.filter(item => wanted.includes(item.id));
const sheet = t => T.bakeWeb(`${T.toCss(t)}\n${picked.map(i => `/* ${i.name} */\n${T.sheetOf(i, t.style)}`).join('\n\n')}\n`, t);
write('dist/fms.css', sheet(theme));
write('dist/fms-corporate.css', sheet(corporate));
write('dist/fms.js', T.bundleJs(picked.filter(i => i.js)));
write('dist/tokens.json', T.toJson(theme));
write('dist/tokens-corporate.json', T.toJson(corporate));

write('dist/fms_ui.dart', swap(T.bundleDart([themeDart(), ...picked.filter(i => i.dart).map(i => i.dart)]), material.uri));

const npm = JSON.parse(read('package.json'));
write('package.json', `${JSON.stringify({ ...npm, version: T.VERSION, description: `${items.length} komponen interaktif untuk Web dan Flutter dalam dua gaya, dari FMS Projects.` }, null, 2)}\n`);
write('flutter/pubspec.yaml', pubspec('fms_ui', 'Widget FMS Design System untuk Flutter.', ''));
write('flutter/example/pubspec.yaml', pubspec('fms_ui_example', 'Katalog semua widget FMS Design System.', '\n  fms_ui:\n    path: ../'));
write('flutter/example/lib/main.dart', swap(read('flutter/example/lib/main.dart'), material.uri));
write('flutter/lib/src/fms_theme.dart', swap(themeDart(), material.uri));
write('flutter/lib/fms_ui.dart', `${T.DART_HEAD}\nlibrary;\n\n${['theme', ...items.filter(i => i.file).map(i => i.file)].sort().map(f => `export 'src/fms_${f}.dart';`).join('\n')}\n`);

console.log(`${T.VERSION}: ${items.length} komponen${wanted === 'all' ? '' : `, ${picked.length} dibundel`}, ${owners.size} class Dart, catalog.js ${(fs.statSync(path.join(root, 'assets/catalog.js')).size / 1024).toFixed(0)} KB`);
