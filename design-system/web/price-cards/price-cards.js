for (const root of document.querySelectorAll('.fms-pricing')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { free: 'Free', forever: 'No time limit', month: 'per month', year: total => `per month, ${total} billed yearly` }
    : { free: 'Gratis', forever: 'Tanpa batas waktu', month: 'per bulan', year: total => `per bulan, ditagih ${total} setahun` };
  const money = value => `${english ? 'IDR' : 'Rp'}\u00a0${value.toLocaleString(english ? 'en' : 'id')}`;
  const prices = [...root.querySelectorAll('data')];

  const paint = () => {
    const time = root.querySelector('fieldset input:checked')?.value ?? 'month';
    for (const price of prices) {
      const value = +price.dataset[time];
      const text = value ? money(value) : words.free;
      let note = price.nextElementSibling;
      if (note?.tagName !== 'SMALL') {
        note = document.createElement('small');
        price.after(note);
      }
      note.textContent = !value ? words.forever : time === 'year' ? words.year(money(value * 12)) : words.month;
      price.value = value;
      price.setAttribute('aria-label', text);
      price.setAttribute('role', 'text');

      // Counted from the right, so the ones stay the ones when a number gets shorter.
      const cells = [...text].map((sign, i) => ({ sign, at: text.length - i, digit: value && /\d/.test(sign) }));
      const old = new Map([...price.children].map(cell => [cell.dataset.at, cell]));
      price.replaceChildren(
        ...cells.map(({ sign, at, digit }) => {
          const key = `${digit ? 'n' : sign}${at}`;
          if (old.has(key)) return old.get(key);
          const cell = document.createElement('span');
          cell.dataset.at = key;
          cell.setAttribute('aria-hidden', true);
          if (digit) cell.innerHTML = `<i style="--n: 0; --at: ${at}">${[...'901234567890'].map(n => `<b>${n}</b>`).join('')}</i>`;
          else cell.textContent = sign;
          return cell;
        }),
      );
      void price.offsetHeight; // new reels start at zero
      cells.forEach(({ sign, digit }, i) => digit && price.children[i].firstElementChild.style.setProperty('--n', sign));
    }
    root.dispatchEvent(new CustomEvent('fms:period', { bubbles: true, detail: time }));
  };
  root.addEventListener('change', paint);
  paint();
}
