// Opens components in Chromium the way a project uses them: one stylesheet from dist/, then fms.js.
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright';

const require = createRequire(import.meta.url);
export const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
export const read = file => fs.readFileSync(path.join(root, file), 'utf8');
export const ids = fs.readdirSync(path.join(root, 'web')).filter(name => !name.startsWith('.'));
export const LOOKS = { global: 'dist/fms.css', corporate: 'dist/fms-corporate.css' };

const script = read('dist/fms.js');
const axe = fs.readFileSync(require.resolve('axe-core/axe.min.js'), 'utf8');

export async function open(theme = 'light') {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1100, height: 900 }, colorScheme: theme, reducedMotion: 'reduce' });
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  page.on('console', message => message.type() === 'error' && errors.push(message.text()));
  return {
    page,
    errors,
    close: () => browser.close(),
    /** Shows some components with the given CSS, and starts them. */
    async show(names, css) {
      errors.length = 0;
      const body = names.map(id => `<section data-id="${id}" style="position:relative;min-height:60px;margin:0 0 40px">${read(`web/${id}/${id}.html`)}</section>`).join('');
      await page.setContent(`<!doctype html><html lang="id" data-theme="${theme}"><head><title>Test</title><style>${css}</style></head><body style="margin:0;background:var(--fms-surface);color:var(--fms-ink)"><main>${body}</main></body></html>`);
      await page.addScriptTag({ content: script });
      await page.waitForTimeout(120);
    },
    /** Runs axe-core and returns one readable line per finding. */
    async audit(options) {
      await page.addScriptTag({ content: axe });
      const found = await page.evaluate(rules => window.axe.run(document, { resultTypes: ['violations'], ...rules }).then(result => result.violations.flatMap(rule => rule.nodes.map(node => ({ rule: rule.id, html: node.html.slice(0, 120), why: node.any[0]?.message ?? node.failureSummary })))), options);
      return found.map(({ rule, html, why }) => `${rule}: ${why}\n    ${html}`);
    },
  };
}
