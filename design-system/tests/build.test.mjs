// What is in the repo is what the build makes, and the npm package holds what it promises.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { read, root } from './kit.mjs';

test('dist/, katalog, dan package Flutter sama dengan hasil build', t => {
  const copy = fs.mkdtempSync(path.join(os.tmpdir(), 'fms-'));
  t.after(() => fs.rmSync(copy, { recursive: true, force: true }));
  fs.cpSync(root, copy, { recursive: true, filter: from => !/[\\/](node_modules|\.git)$/.test(from) });
  execFileSync(process.execPath, ['tools/build.mjs'], { cwd: copy });
  const stale = ['assets', 'dist', 'flutter', 'package.json'].flatMap(name => {
    const at = path.join(copy, name);
    return fs.statSync(at).isDirectory() ? fs.readdirSync(at, { recursive: true }).map(file => path.join(name, file)) : [name];
  }).filter(file => fs.statSync(path.join(copy, file)).isFile() && !(fs.existsSync(path.join(root, file)) && fs.readFileSync(path.join(root, file)).equals(fs.readFileSync(path.join(copy, file)))));
  assert.deepEqual(stale, [], 'jalankan npm run build, lalu simpan hasilnya');
});

test('berkas yang dijanjikan package.json ada', () => {
  const pack = JSON.parse(read('package.json'));
  const { types, style, default: main } = pack.exports['.'];
  for (const file of [pack.main, pack.types, pack.style, types, style, main]) assert.ok(fs.existsSync(path.join(root, file)), `${file} tidak ada`);
});
