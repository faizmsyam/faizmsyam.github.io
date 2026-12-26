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
const U = require('../assets/utilities.js');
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

/* The utility classes as Dart methods. Its own file, because a copied widget never needs it. */
const dartUtilities = swap(read('flutter/lib/src/fms_utilities.dart').trim() + '\n', MATERIAL.flutter.uri);

const quote = text => '`' + text.replace(/\\/g, '\\\\').replace(/`/g, '\\`').replace(/\$\{/g, '\\${') + '`';

const items = COMPONENTS.map(meta => {
  if (!CATEGORIES.some(([id]) => id === meta.cat)) fail(`${meta.id} memakai kategori "${meta.cat}" yang tidak ada`);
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
const owners = new Map([...dartUtilities.matchAll(/^(?:class|enum|extension) (\w+)/gm)].map(([, name]) => [name, 'fms_utilities.dart']));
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

/* In the all-in-one stylesheet one class can belong to one component only. */
const styled = new Map();
for (const item of items) {
  for (const [, name] of new Set([...`${item.css}\n${item.corporate}`.replace(/\/\*[\s\S]*?\*\//g, '').matchAll(/\.(fms-[\w-]+)/g)].map(m => m[1])).entries()) {
    if (styled.has(name)) fail(`.${name} dipakai ${styled.get(name)} dan ${item.id}`);
    styled.set(name, item.id);
  }
}

/* ---------- release notes: CHANGELOG.md, also shown on the docs site ---------- */
const releases = read('CHANGELOG.md').split(/^## /m).slice(1).map(text => {
  const [head, ...lines] = text.trim().split('\n');
  const [, version, date] = head.match(/^(\S+) \((\d{4}-\d{2}-\d{2})\)$/) ?? fail(`CHANGELOG.md: judul "${head}" harus berbentuk "2.1.0 (2026-12-26)"`);
  const [note, ...groups] = lines.join('\n').split(/^### /m).map(part => part.trim());
  return { version, date, note, groups: groups.map(group => ({ name: group.split('\n')[0], items: [...group.matchAll(/^- (.+)$/gm)].map(m => m[1]) })) };
});
if (releases[0]?.version !== T.VERSION) fail(`CHANGELOG.md belum punya catatan untuk versi ${T.VERSION}`);

/* ---------- docs catalog ---------- */
const fields = ['id', 'name', 'cat', 'tone', 'size', 'place', 'pops', 'lang', 'web', 'instead', 'scroll', 'pad', 'fluid', 'hint', 'about', 'tags', 'when', 'attrs', 'params', 'a11y', 'usage', 'state', 'since'];
const catalog = items.map(item => {
  const meta = fields.filter(key => item[key] !== undefined).map(key => `    ${key}: ${JSON.stringify(item[key])},`).join('\n');
  const js = item.js ? `\n    js: function (document) {\n${item.js}\n    },` : '';
  // Moves the preview with sample data; never part of the code that visitors copy.
  if (item.demo) new vm.Script(`(function (document) {${item.demo}\n})`, { filename: `${item.id}, demo` });
  const demo = item.demo ? `\n    demo: function (document) {\n${item.demo}\n    },` : '';
  return `  {\n${meta}\n    html: ${quote(item.html)},\n    css: ${quote(item.css)},${item.corporate ? `\n    corporate: ${quote(item.corporate)},` : ''}${js}${demo}\n    dart: ${quote(item.dart)},\n  },`;
});
write('assets/catalog.js', `${T.HEAD}\n/* Generated by tools/build.mjs. Edit web/, flutter/lib/src or tools/catalog.mjs instead. */\nwindow.FMS_SHARED = ${quote(shared)};\nwindow.FMS_UTIL_DART = ${quote(dartUtilities)};\nwindow.FMS_CATEGORIES = ${JSON.stringify(CATEGORIES)};\nwindow.FMS_RELEASES = ${JSON.stringify(releases)};\nwindow.FMS_CATALOG = [\n${catalog.join('\n')}\n];\n`);

/* ---------- all-in-one files: one stylesheet per style, one script for both ---------- */
const picked = wanted === 'all' ? items : items.filter(item => wanted.includes(item.id));
const sheet = t => T.bakeWeb(`${T.toCss(t)}\n${picked.map(i => `/* ${i.name} */\n${T.sheetOf(i, t.style)}`).join('\n\n')}\n`, t);
write('dist/fms.css', sheet(theme));
write('dist/fms-corporate.css', sheet(corporate));
write('dist/fms.js', T.bundleJs(picked.filter(i => i.js)));
write('dist/fms.d.ts', `${T.HEAD}
interface FmsRuntime {
  /** Starts every component inside root. Elements that already run are skipped. */
  mount(root?: ParentNode): void;
}

declare global {
  interface Window {
    FMS: FmsRuntime;
  }
  var FMS: FmsRuntime;
}

export {};
`);

/* ---------- utility classes: the names people know, the values of the theme ---------- */
const { syntax = 'both', prefix = '', base = true } = config.utilities ?? {};
if (!['both', 'tailwind', 'bootstrap'].includes(syntax)) fail(`fms.config.json, utilities.syntax: "${syntax}" tidak dikenal, pilih both, tailwind, atau bootstrap`);
if (!/^([a-z][a-z0-9]*-)?$/.test(prefix)) fail(`fms.config.json, utilities.prefix: "${prefix}" harus huruf kecil dan diakhiri tanda hubung, misalnya f-`);
const utilities = `${T.HEAD}\n/* Kelas utilitas. Muat setelah fms.css atau fms-corporate.css; nilainya ikut tema yang dimuat. */\n${U.css({ syntax, prefix, base })}`;
write('dist/fms-utilities.css', utilities);
write('dist/tokens.json', T.toJson(theme));
write('dist/tokens-corporate.json', T.toJson(corporate));

write('dist/fms_ui.dart', swap(T.bundleDart([themeDart(), dartUtilities, ...picked.filter(i => i.dart).map(i => i.dart)]), material.uri));

const npm = JSON.parse(read('package.json'));
write('package.json', `${JSON.stringify({ ...npm, version: T.VERSION, description: `${items.length} komponen interaktif untuk Web dan Flutter dalam dua gaya, dari FMS Projects.` }, null, 2)}\n`);
write('flutter/pubspec.yaml', pubspec('fms_ui', 'Widget FMS Design System untuk Flutter.', ''));
write('flutter/example/pubspec.yaml', pubspec('fms_ui_example', 'Katalog semua widget FMS Design System.', '\n  fms_ui:\n    path: ../'));
write('flutter/example/lib/main.dart', swap(read('flutter/example/lib/main.dart'), material.uri));
/* The catalog app shows the same samples as the gallery. */
const dart = text => `'${text.replace(/[\\'$]/g, '\\$&')}'`;
const groups = Object.fromEntries(CATEGORIES);
const samples = items.filter(i => i.dart);
const states = samples.filter(i => i.state).map(i => i.state);
const demoNames = states.flatMap(text => [...text.matchAll(/\b(_demo\w+)\s*=/g)].map(m => m[1]));
const twice = demoNames.find((name, i) => demoNames.indexOf(name) !== i);
if (twice) fail(`${twice} dipakai dua contoh di tools/catalog.mjs`);
write('flutter/example/lib/demos.dart', swap(`// dart format off
${T.DART_HEAD}
// Dibuat oleh tools/build.mjs dari contoh di tools/catalog.mjs. Ubah di sana.
import 'package:material_ui/material_ui.dart';
${samples.some(i => /LogicalKeyboardKey/.test(i.usage)) ? "import 'package:flutter/services.dart';\n" : ''}import 'package:fms_ui/fms_ui.dart';

class Demo {
  const Demo(this.group, this.name, this.hint, this.build, {this.isScreen = false});

  final String group;
  final String name;
  final String hint;
  final Widget Function() build;
  final bool isScreen;
}

const List<String> groups = [${CATEGORIES.map(([, name]) => dart(name)).join(', ')}];

/// State of the samples. Lives outside the list, so it survives scrolling.
${states.join('\n')}

final List<Demo> demos = [
${samples.map(i => `  Demo(
    ${dart(groups[i.cat])},
    ${dart(i.name)},
    ${dart(i.hint)},
    () => ${i.usage.replace(/\n/g, '\n    ')},${i.cat === 'layar' ? '\n    isScreen: true,' : ''}
  ),`).join('\n')}
];
`, material.uri));
write('flutter/lib/src/fms_theme.dart', swap(themeDart(), material.uri));
write('flutter/lib/src/fms_utilities.dart', swap(dartUtilities, material.uri));
write('flutter/lib/fms_ui.dart', `${T.DART_HEAD}\nlibrary;\n\n${['theme', 'utilities', ...items.filter(i => i.file).map(i => i.file)].sort().map(f => `export 'src/fms_${f}.dart';`).join('\n')}\n`);

console.log(`${T.VERSION}: ${items.length} komponen${wanted === 'all' ? '' : `, ${picked.length} dibundel`}, ${owners.size} class Dart, catalog.js ${(fs.statSync(path.join(root, 'assets/catalog.js')).size / 1024).toFixed(0)} KB, fms-utilities.css ${(utilities.length / 1024).toFixed(0)} KB`);
