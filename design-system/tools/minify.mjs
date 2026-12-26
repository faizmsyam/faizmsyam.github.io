/*! FMS Design System | MIT License | (c) 2026 FMS Projects */
// Writes dist/*.min.css and dist/*.min.js. Runs by itself before npm pack and npm publish.
//   npm run minify
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { transform } from 'esbuild';

const dist = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'dist');
// Newer syntax stays as it is, so the browsers in README.md get the same rules as the full file.
const target = ['chrome114', 'firefox125', 'safari17'];
for (const file of fs.readdirSync(dist).filter(name => /^fms[\w-]*\.(css|js)$/.test(name))) {
  const loader = file.endsWith('.js') ? 'js' : 'css';
  const source = fs.readFileSync(path.join(dist, file), 'utf8');
  const { code } = await transform(source, { loader, minify: true, target, legalComments: 'inline' });
  const name = file.replace(/\.(css|js)$/, '.min.$1');
  fs.writeFileSync(path.join(dist, name), code);
  console.log(`${name}: ${Math.round(source.length / 1024)} KB menjadi ${Math.round(code.length / 1024)} KB`);
}
