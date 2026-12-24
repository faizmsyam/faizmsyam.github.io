/*! FMS Design System | MIT License | (c) 2026 FMS Projects */
// Writes a small utility sheet with only the classes your files use.
//   node tools/utilities.mjs views public/index.html -o public/fms-utilities.css
//   --watch            keep writing while you work
//   --syntax tailwind  only one way of writing (tailwind or bootstrap, both by default)
//   --prefix f-        for pages that already load Bootstrap or Tailwind
//   --no-base          leave out the small reset at the top
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const require = createRequire(import.meta.url);
const U = require('../assets/utilities.js');
const T = require('../assets/theme.js');
const TYPES = /\.(html?|php|phtml|twig|erb|ejs|hbs|vue|svelte|astro|jsx?|tsx?|mjs|cshtml|jsp|liquid|njk|md|mdx)$/i;
const SKIP = /^(node_modules|vendor|dist|build|\..+)$/;

const usage = message => {
  console.error(`${message}\nPemakaian: node tools/utilities.mjs <folder atau berkas...> -o <hasil.css> [--watch] [--syntax tailwind|bootstrap] [--prefix f-] [--no-base]`);
  process.exit(1);
};

const config = JSON.parse(fs.readFileSync(path.join(root, 'fms.config.json'), 'utf8')).utilities ?? {};
const options = { syntax: config.syntax ?? 'both', prefix: config.prefix ?? '', base: config.base ?? true };
const sources = [];
let out = '';
let watch = false;
const args = process.argv.slice(2);
for (let i = 0; i < args.length; i++) {
  const next = () => args[++i] ?? usage(`${args[i - 1]} butuh nilai.`);
  if (args[i] === '-o' || args[i] === '--out') out = next();
  else if (args[i] === '--watch') watch = true;
  else if (args[i] === '--syntax') options.syntax = next();
  else if (args[i] === '--prefix') options.prefix = next();
  else if (args[i] === '--no-base') options.base = false;
  else if (args[i].startsWith('-')) usage(`Pilihan ${args[i]} tidak dikenal.`);
  else sources.push(args[i]);
}
if (!sources.length || !out) usage('Tulis folder yang dipindai dan berkas hasilnya.');
if (!['both', 'tailwind', 'bootstrap'].includes(options.syntax)) usage(`--syntax ${options.syntax} tidak dikenal.`);
for (const source of sources) if (!fs.existsSync(source)) usage(`${source} tidak ditemukan.`);

const target = path.resolve(out);
function* files(at) {
  if (!fs.statSync(at).isDirectory()) {
    if (path.resolve(at) !== target) yield at;
    return;
  }
  for (const entry of fs.readdirSync(at, { withFileTypes: true })) {
    if (SKIP.test(entry.name)) continue;
    const file = path.join(at, entry.name);
    if (entry.isDirectory()) yield* files(file);
    else if (TYPES.test(entry.name) && path.resolve(file) !== target) yield file;
  }
}

let last = '';
function write() {
  const list = sources.flatMap(source => [...files(source)]);
  const text = list.map(file => fs.readFileSync(file, 'utf8')).join('\n');
  const css = `/*! FMS Design System utilities v${T.VERSION} | MIT License | (c) 2026 FMS Projects */\n/* Hanya kelas yang dipakai, dibuat oleh tools/utilities.mjs. Muat setelah fms.css atau fms-corporate.css. */\n${U.only(text, options)}`;
  if (css === last) return;
  last = css;
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, css);
  const count = [...U.tokens(text)].filter(token => U.read(token, options)).length;
  console.log(`${list.length} berkas, ${count} kelas, ${out} ${(css.length / 1024).toFixed(1)} KB`);
}
write();
if (watch) {
  console.log('Memantau perubahan. Tekan Ctrl+C untuk berhenti.');
  let wait;
  for (const source of sources) fs.watch(source, { recursive: fs.statSync(source).isDirectory() }, (_, name) => {
    if (name && path.resolve(source, name) === target) return;
    clearTimeout(wait);
    wait = setTimeout(write, 80);
  });
}
