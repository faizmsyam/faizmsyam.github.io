// The sign-up and forgotten password screens, from the first mistake to the last step.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { LOOKS, open, read } from './kit.mjs';

for (const [look, sheet] of Object.entries(LOOKS)) {
  test(`${look}: daftar akun`, async t => {
    const { page, errors, show, close } = await open();
    t.after(close);
    await show(['screen-register'], read(sheet));
    await page.evaluate(() => {
      window.calls = [];
      addEventListener('fms:register', ({ detail: { until, ...values } }) => {
        window.calls.push(values);
        until(values.email === 'rani@contoh.id' ? Promise.reject({ field: 'email', message: 'Sudah terdaftar.' }) : Promise.resolve());
      });
    });
    const root = page.locator('.fms-register');
    const send = root.locator('[type="submit"]');

    await send.click();
    assert.equal(await root.locator('em').count(), 4, 'setiap kolom wajib menampilkan galat');
    assert.equal(await page.evaluate(() => document.activeElement.name), 'name', 'fokus ke kolom pertama yang salah');

    await page.fill('[name="name"]', 'Rani Putri');
    await page.fill('[name="email"]', 'rani@contoh.id');
    await page.fill('[name="password"]', 'kopi-pagi');
    await page.check('[name="agree"]');
    assert.equal(await root.locator('em').count(), 0, 'galat hilang begitu isinya benar');
    assert.equal(await root.locator('[data-initials]').textContent(), 'RP');

    await send.click();
    assert.equal(await root.locator('em').textContent(), 'Sudah terdaftar.', 'pesan server ada di kolomnya');
    assert.equal(await page.evaluate(() => document.activeElement.name), 'email');
    assert.equal(await root.getAttribute('data-step'), '0');
    await page.keyboard.press('Tab');
    assert.equal(await root.locator('em').count(), 1, 'pesan server tetap ada setelah pindah kolom');

    await page.fill('[name="email"]', 'rani.putri@contoh.id');
    assert.equal(await root.locator('em').count(), 0, 'pesan server hilang begitu emailnya diganti');
    await send.click();
    await page.waitForSelector('.fms-register[data-step="1"]');
    assert.deepEqual(await page.evaluate(() => window.calls.at(-1)), { name: 'Rani Putri', email: 'rani.putri@contoh.id', password: 'kopi-pagi' });
    assert.equal(await root.locator('.fms-register-done b').textContent(), 'rani.putri@contoh.id');
    assert.equal(await root.locator('[data-resend]').getAttribute('aria-disabled'), 'true', 'kirim ulang menunggu dulu');

    await root.locator('[data-back]').click();
    assert.equal(await page.evaluate(() => document.activeElement.name), 'email');
    assert.deepEqual(errors, []);
  });

  test(`${look}: lupa sandi`, async t => {
    const { page, errors, show, close } = await open();
    t.after(close);
    await show(['screen-reset'], read(sheet));
    await page.evaluate(() => {
      window.calls = [];
      for (const type of ['fms:ask', 'fms:check', 'fms:save', 'fms:done']) {
        addEventListener(type, ({ detail }) => {
          const { until, ...values } = detail ?? {};
          window.calls.push([type, values]);
          until?.(type === 'fms:check' && values.code !== '482913' ? Promise.reject(new Error('Kode salah.')) : Promise.resolve());
        });
      }
    });
    const root = page.locator('.fms-reset');
    const step = n => page.waitForSelector(`.fms-reset[data-step="${n}"]`);

    await page.fill('#fms-reset-email', 'rani@');
    await root.locator('form').nth(0).locator('[type="submit"]').click();
    assert.equal(await root.locator('em').count(), 1);
    await page.fill('#fms-reset-email', 'rani@contoh.id');
    await root.locator('form').nth(0).locator('[type="submit"]').click();
    await step(1);

    await page.keyboard.type('111111');
    await page.waitForFunction(() => document.querySelector('.fms-reset em')?.textContent === 'Kode salah.');
    assert.equal(await page.inputValue('#fms-reset-code'), '', 'kode yang salah dikosongkan');
    await page.keyboard.type('482913');
    await step(2);

    await page.keyboard.type('kopi');
    await page.keyboard.press('Enter');
    assert.equal(await root.locator('em').count(), 1, 'kata sandi pendek ditolak');
    await page.keyboard.type('-pagi');
    await page.keyboard.press('Enter');
    await step(3);
    assert.equal(await page.inputValue('#fms-reset-password'), '', 'kata sandi tidak tertinggal di halaman');
    await root.locator('[data-finish]').click();

    assert.deepEqual(await page.evaluate(() => window.calls), [
      ['fms:ask', { email: 'rani@contoh.id' }],
      ['fms:check', { email: 'rani@contoh.id', code: '111111' }],
      ['fms:check', { email: 'rani@contoh.id', code: '482913' }],
      ['fms:save', { email: 'rani@contoh.id', code: '482913', password: 'kopi-pagi' }],
      ['fms:done', {}],
    ]);
    assert.deepEqual(errors, []);
  });
}
