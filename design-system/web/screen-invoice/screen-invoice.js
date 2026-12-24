for (const root of document.querySelectorAll('.fms-bill')) {
  const paper = root.querySelector('article');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { sub: 'Subtotal', tax: n => `Tax ${n}%`, total: 'Total', paid: 'PAID', mark: 'Mark as paid', undo: 'Undo', copy: 'Copy link', copied: 'Link copied' }
    : { sub: 'Subtotal', tax: n => `Pajak ${n}%`, total: 'Total', paid: 'LUNAS', mark: 'Tandai lunas', undo: 'Batalkan lunas', copy: 'Salin tautan', copied: 'Tautan disalin' };
  const number = value => Math.round(value).toLocaleString(english ? 'en' : 'id');
  const cell = (tag, text) => Object.assign(document.createElement(tag), { textContent: text });

  /* Only price and count are written down; the rest is worked out here. */
  let sum = 0;
  for (const row of root.querySelectorAll('tbody tr')) {
    const [name, count] = row.children;
    const [price, many] = [+row.dataset.price, +count.textContent.replace(/\D/g, '')];
    sum += price * many;
    name.append(cell('small', `${number(price)} × ${number(many)}`));
    row.append(cell('td', number(price)), cell('td', number(price * many)));
  }
  const table = root.querySelector('table');
  const sheet = document.createElement('div');
  sheet.className = 'fms-bill-sheet'; // the stamp is placed from here, over the empty part beside the totals
  table.replaceWith(sheet);
  sheet.append(table);
  const foot = root.querySelector('tfoot');
  const rate = +(foot.dataset.tax ?? 0);
  const lines = [[words.sub, sum], ...(rate ? [[words.tax(rate), (sum * rate) / 100]] : []), [words.total, sum * (1 + rate / 100), true]];
  for (const [label, value, last] of lines) {
    const row = document.createElement('tr');
    const head = cell('th', label);
    head.scope = 'row';
    head.colSpan = 1;
    const amount = cell('td', last ? `${english ? 'IDR' : 'Rp'}\u00a0${number(value)}` : number(value));
    amount.colSpan = 3;
    row.append(head, amount);
    foot.append(row);
  }

  const pay = root.querySelector('[data-paid]');
  let stamp = null;
  pay?.addEventListener('click', () => {
    if (stamp) {
      stamp.remove();
      stamp = null;
      paper.classList.remove('is-hit');
    } else {
      stamp = cell('div', words.paid);
      stamp.className = 'fms-bill-stamp is-new';
      stamp.setAttribute('role', 'status');
      stamp.append(cell('small', new Date().toLocaleDateString(english ? 'en' : 'id', { day: 'numeric', month: 'long', year: 'numeric' })));
      sheet.append(stamp);
      paper.classList.add('is-hit');
    }
    pay.textContent = stamp ? words.undo : words.mark;
    root.dispatchEvent(new CustomEvent('fms:paid', { bubbles: true, detail: !!stamp }));
  });
  root.querySelector('[data-print]')?.addEventListener('click', () => print());
  root.querySelector('[data-copy]')?.addEventListener('click', async ({ currentTarget: button }) => {
    try {
      await navigator.clipboard.writeText(root.dataset.link || location.href);
      button.textContent = words.copied;
      setTimeout(() => (button.textContent = words.copy), 1800);
    } catch {} // the browser may refuse; the address bar still has the link
  });
}
