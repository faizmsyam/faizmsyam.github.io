// Every component, in both styles, light and dark: no script errors, no accessibility findings, and it fits a phone.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { LOOKS, ids, open, read } from './kit.mjs';

const WCAG = {
  runOnly: { type: 'tag', values: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'] },
  // Experimental in axe-core. It reads the children of a tree item and the events in a calendar cell as part of the label.
  rules: { 'label-content-name-mismatch': { enabled: false } },
};

for (const [look, sheet] of Object.entries(LOOKS)) {
  for (const theme of ['light', 'dark']) {
    test(`${look}, ${theme}`, async t => {
      const css = read(sheet);
      const { page, errors, show, audit, close } = await open(theme);
      t.after(close);
      for (const id of ids) {
        await t.test(id, async () => {
          await show([id], css);
          assert.deepEqual(await audit(WCAG), []);
          await page.setViewportSize({ width: 360, height: 780 });
          // Some parts measure themselves again after a resize, so give them a moment.
          const fits = () => document.documentElement.scrollWidth <= innerWidth;
          await page.waitForFunction(fits, null, { timeout: 1500 }).catch(() => {});
          const spill = await page.evaluate(() => document.documentElement.scrollWidth - innerWidth);
          await page.setViewportSize({ width: 1100, height: 900 });
          assert.ok(spill <= 0, `${spill} px lebih lebar dari layar 360 px`);
          assert.deepEqual(errors, []);
        });
      }
    });
  }
}
