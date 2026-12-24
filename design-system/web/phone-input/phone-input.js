/* code, dial code, how the digits are grouped, fewest and most digits */
const FMS_PHONE = 'ID 62 345 9 12|MY 60 244 8 10|SG 65 44 8 8|BN 673 34 7 7|TL 670 44 7 8|TH 66 234 8 9|VN 84 333 9 10|PH 63 334 10 10|KH 855 234 8 9|LA 856 244 8 10|MM 95 234 7 10|AU 61 333 9 9|NZ 64 234 8 10|JP 81 244 9 10|KR 82 244 8 10|CN 86 344 11 11|HK 852 44 8 8|TW 886 333 8 9|IN 91 55 10 10|SA 966 234 8 9|AE 971 234 8 9|TR 90 334 10 10|EG 20 334 9 10|GB 44 46 9 10|NL 31 144 9 9|DE 49 344 7 11|FR 33 12222 9 9|US 1 334 10 10'
  .split('|')
  .map(row => row.split(' '))
  .map(([code, dial, groups, min, max]) => ({ code, dial, groups: [...groups].map(Number), min: +min, max: +max }));

for (const root of document.querySelectorAll('.fms-phone')) {
  const input = root.querySelector('input');
  const note = root.querySelector('small');
  const lang = (root.closest('[lang]')?.lang || 'id').slice(0, 2);
  const words = lang === 'en' ? { pick: 'Country code', find: 'Find a country or code', none: 'Not found', short: n => `${n} more ${n === 1 ? 'digit' : 'digits'} needed` } : { pick: 'Kode negara', find: 'Cari negara atau kode', none: 'Tidak ada', short: n => `Kurang ${n} angka lagi` };
  const names = new Intl.DisplayNames([lang], { type: 'region' });
  const only = root.dataset.countries?.split(/[\s,]+/);
  const countries = FMS_PHONE.filter(c => !only || only.includes(c.code)).map(c => ({ ...c, name: names.of(c.code) }));
  let country = countries.find(c => c.code === (root.dataset.country || 'ID')) ?? countries[0];
  let hits = countries;
  let active = 0;

  const box = Object.assign(document.createElement('div'), { className: 'fms-phone-box' });
  box.innerHTML = '<button type="button" aria-haspopup="listbox" aria-expanded="false"><i></i><span></span></button><input type="hidden"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5.5 12.5 4.5 4.5 8.5-10"/></svg>';
  const [button, hidden, tick] = box.children;
  const pop = Object.assign(document.createElement('div'), { className: 'fms-phone-pop' });
  pop.innerHTML = `<input type="text" role="combobox" aria-expanded="true" aria-autocomplete="list" autocomplete="off" aria-controls="${input.id}-list" aria-label="${words.find}" placeholder="${words.find}"><ul id="${input.id}-list" role="listbox" aria-label="${words.pick}"></ul>`;
  const [find, list] = pop.children;
  input.before(box);
  tick.before(input);
  box.append(pop);
  hidden.name = input.name;
  input.removeAttribute('name');
  const help = note?.textContent;

  const digits = text => text.replace(/\D/g, '');
  const group = number => {
    let [out, at] = ['', 0];
    for (const [i, size] of country.groups.entries()) {
      const last = i === country.groups.length - 1;
      const part = number.slice(at, last ? undefined : at + size);
      if (part) out += (out && ' ') + part;
      at += size;
    }
    return out;
  };
  const show = turned => {
    const [code, dial] = button.children;
    if (turned) {
      code.classList.remove('is-new');
      void code.offsetWidth;
      code.classList.add('is-new');
    }
    code.textContent = country.code;
    dial.textContent = `+${country.dial}`;
    button.setAttribute('aria-label', `${words.pick}: ${country.code} +${country.dial}, ${country.name}`);
    input.placeholder = group('81234567890'.slice(0, country.max));
  };
  const read = () => {
    let number = digits(input.value);
    const before = digits(input.value.slice(0, input.selectionStart)).length;
    let cut = 0;
    // A pasted +62 or 0062 also chooses the country. Typed by hand it waits until the code is known.
    if (/^\s*(\+|00)/.test(input.value)) {
      const abroad = input.value.trim().startsWith('+') ? number : number.slice(2);
      const found = countries.find(c => abroad.startsWith(c.dial));
      if (!found) {
        root.classList.remove('is-full');
        hidden.value = '';
        return;
      }
      cut = number.length - abroad.length + found.dial.length;
      const turned = found !== country;
      country = found;
      show(turned);
    }
    if (number[cut] === '0') cut++; // the 0 in front belongs to calls inside the country
    number = number.slice(cut).slice(0, country.max);
    input.value = group(number);
    if (input.getRootNode().activeElement === input) {
      let at = 0;
      for (let seen = 0; seen < Math.max(0, before - cut) && at < input.value.length; at++) if (/\d/.test(input.value[at])) seen++;
      input.setSelectionRange(at, at);
    }
    const full = number.length >= country.min;
    root.classList.toggle('is-full', full);
    if (full) complain(false);
    hidden.value = full ? `+${country.dial}${number}` : '';
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: { value: hidden.value, country: country.code, valid: full } }));
  };
  const complain = on => {
    const missing = country.min - digits(input.value).length;
    const bad = on && missing > 0 && missing < country.min;
    root.classList.toggle('is-short', bad);
    input.setAttribute('aria-invalid', bad);
    if (note) note.textContent = bad ? words.short(missing) : help;
  };

  const light = i => {
    active = i;
    [...list.children].forEach((row, n) => row.classList.toggle('is-active', n === i));
    const row = list.children[i];
    if (!hits.length) return find.removeAttribute('aria-activedescendant');
    find.setAttribute('aria-activedescendant', row.id);
    if (row.offsetTop < list.scrollTop || row.offsetTop + row.offsetHeight > list.scrollTop + list.clientHeight) list.scrollTop = row.offsetTop - list.clientHeight / 2;
  };
  const search = () => {
    const q = find.value.trim().toLowerCase().replace(/^\+/, '');
    hits = countries.filter(c => !q || c.name.toLowerCase().includes(q) || c.dial.startsWith(q) || c.code.toLowerCase() === q);
    list.innerHTML = hits.map((c, n) => `<li role="option" id="${input.id}-${n}" aria-selected="${c === country}"><i>${c.code}</i><span>${c.name}</span><b>+${c.dial}</b></li>`).join('') || `<p>${words.none}</p>`;
    light(Math.max(0, hits.indexOf(country)));
  };
  const toggle = open => {
    if (open === root.classList.contains('is-open')) return;
    if (open) {
      find.value = '';
      const at = box.getBoundingClientRect();
      root.classList.toggle('is-up', innerHeight - at.bottom < 290 && at.top > 290);
    }
    root.classList.toggle('is-open', open);
    button.setAttribute('aria-expanded', open);
    if (open) {
      search();
      find.focus();
    }
  };
  const pick = chosen => {
    const turned = chosen !== country;
    country = chosen;
    show(turned);
    toggle(false);
    input.focus();
    read();
  };

  input.addEventListener('input', read);
  input.addEventListener('blur', () => complain(true));
  button.addEventListener('click', () => toggle(!root.classList.contains('is-open')));
  find.addEventListener('input', event => {
    event.stopPropagation();
    search();
  });
  find.addEventListener('keydown', event => {
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      if (hits.length) light((active + (event.key === 'ArrowDown' ? 1 : -1) + hits.length) % hits.length);
    }
    if (event.key === 'Enter') {
      event.preventDefault();
      if (hits[active]) pick(hits[active]);
    }
    if (event.key === 'Escape') {
      event.stopPropagation();
      toggle(false);
      button.focus();
    }
    if (event.key === 'Tab') toggle(false);
  });
  list.addEventListener('pointerdown', event => event.preventDefault());
  list.addEventListener('click', event => {
    const i = [...list.children].indexOf(event.target.closest('li'));
    if (i >= 0) pick(hits[i]);
  });
  addEventListener('pointerdown', event => !event.composedPath().includes(root) && toggle(false));
  show();
  if (input.value) read();
}
