// Text keeps a contrast of 4.5 : 1 in every palette, not only in the two that dist/ ships with.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import { ids, open, read, root } from './kit.mjs';

const T = createRequire(import.meta.url)('../assets/theme.js');
const readIf = file => (fs.existsSync(path.join(root, file)) ? read(file) : '');
const parts = ids.map(id => ({ id, css: read(`web/${id}/${id}.css`), corporate: readIf(`web/${id}/${id}.corporate.css`) }));

for (const theme of ['light', 'dark']) {
  test(theme, async t => {
    const { show, audit, close } = await open(theme);
    t.after(close);
    for (const style of ['global', 'corporate']) {
      for (const { id: palette, name } of T.PALETTES) {
        await t.test(`${style}, ${name}`, async () => {
          const look = T.build({ ...T.clean({ palette }, style), style });
          const css = T.bakeWeb(`${T.toCss(look)}\n${parts.map(part => T.sheetOf(part, style)).join('\n')}`, look);
          const found = [];
          for (let i = 0; i < ids.length; i += 15) {
            await show(ids.slice(i, i + 15), css);
            found.push(...(await audit({ runOnly: ['color-contrast'] })));
          }
          assert.deepEqual(found, []);
        });
      }
    }
  });
}
