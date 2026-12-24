for (const root of document.querySelectorAll('.fms-people')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { visits: 'Visits', total: 'Total', last: 'Last here', orders: 'Latest orders', back: 'All customers', chat: 'Send WhatsApp', none: q => `No customer matches "${q}".`, empty: 'Nobody in this group yet.' }
    : { visits: 'Datang', total: 'Total', last: 'Terakhir', orders: 'Pesanan terakhir', back: 'Semua pelanggan', chat: 'Kirim WhatsApp', none: q => `Tidak ada pelanggan bernama "${q}".`, empty: 'Belum ada di kelompok ini.' };
  /* Sample customers. Send your own list with a fms:data event. */
  let people = [
    { name: 'Rani Wijaya', phone: '0812 5550 1234', group: 'rutin', visits: 28, total: 1640000, last: 'Hari ini', orders: [['24 Des', 84000], ['21 Des', 62000], ['19 Des', 47000]] },
    { name: 'Bagas Pratama', phone: '0811 5550 3456', group: 'rutin', visits: 17, total: 912000, last: 'Kemarin', orders: [['23 Des', 58000], ['20 Des', 51000]] },
    { name: 'Sinta Maharani', phone: '0878 5550 2211', group: 'baru', visits: 1, total: 46000, last: '22 Des', orders: [['22 Des', 46000]] },
    { name: 'Yoga Saputra', phone: '0857 5550 9012', group: 'lama', visits: 9, total: 487000, last: '4 Okt', orders: [['4 Okt', 71000], ['27 Sep', 39000]] },
    { name: 'Dewi Lestari', phone: '0813 5550 7788', group: 'rutin', visits: 41, total: 3120000, last: '21 Des', orders: [['21 Des', 212000], ['14 Des', 138000], ['7 Des', 96000]] },
    { name: 'Hadi Gunawan', phone: '0822 5550 6677', group: 'baru', visits: 2, total: 73000, last: '20 Des', orders: [['20 Des', 35000], ['18 Des', 38000]] },
    { name: 'Putri Ayuningtyas', phone: '0819 5550 4040', group: 'lama', visits: 6, total: 254000, last: '18 Agu', orders: [['18 Agu', 42000]] },
  ];
  const money = value => `${english ? 'IDR' : 'Rp'}\u00a0${value.toLocaleString(english ? 'en' : 'id')}`;
  const [find, list, empty, page] = ['input', 'ul', '.fms-people-side > p', 'article'].map(s => root.querySelector(s));
  const make = (tag, text, more) => Object.assign(document.createElement(tag), { textContent: text ?? '' }, more);
  const face = person => {
    const box = make('span', person.name.split(' ').map(word => word[0]).slice(0, 2).join(''), { className: 'fms-people-face' });
    box.dataset.n = person.name.length % 3;
    box.setAttribute('aria-hidden', true);
    return box;
  };
  let group = '';
  let chosen = people[0];

  const paint = () => {
    const q = find.value.trim().toLowerCase();
    const hits = people.filter(p => (!group || p.group === group) && (!q || p.name.toLowerCase().includes(q) || p.phone.replace(/\D/g, '').includes(q.replace(/\D/g, '') || '-')));
    list.replaceChildren(...hits.map(person => {
      const row = make('li');
      const button = make('button', '', { type: 'button' });
      button.append(face(person), make('b', person.name), make('small', person.phone), make('span', person.last));
      if (person === chosen) button.setAttribute('aria-current', true);
      button.addEventListener('click', () => open(person));
      row.append(button);
      return row;
    }));
    empty.hidden = hits.length > 0;
    empty.textContent = q ? words.none(find.value.trim()) : words.empty;
  };
  const show = () => {
    const back = make('button', words.back, { type: 'button' });
    back.dataset.back = '';
    back.addEventListener('click', close);
    const facts = make('dl');
    for (const [term, value] of [[words.visits, `${chosen.visits}${english ? '×' : ' kali'}`], [words.total, money(chosen.total)], [words.last, chosen.last]]) {
      const cell = make('div');
      cell.append(make('dt', term), make('dd', value));
      facts.append(cell);
    }
    const orders = make('ol');
    for (const [day, value] of chosen.orders) {
      const row = make('li', day);
      row.append(make('b', money(value)));
      orders.append(row);
    }
    const chat = make('a', words.chat, { href: `https://wa.me/${chosen.phone.replace(/\D/g, '').replace(/^0/, '62')}`, target: '_blank', rel: 'noopener' });
    const parts = [back, face(chosen), make('h2', chosen.name), make('small', chosen.phone), facts, make('h3', words.orders), orders, chat];
    page.replaceChildren(...parts);
    page.setAttribute('aria-label', chosen.name);
  };
  const open = person => {
    const changed = person !== chosen;
    chosen = person;
    for (const button of list.querySelectorAll('button')) button.toggleAttribute('aria-current', button.querySelector('b').textContent === person.name);
    show();
    if (changed) for (const part of page.children) part.classList.add('is-new');
    root.classList.add('is-open');
    page.scrollTop = 0;
    page.focus({ preventScroll: true });
    root.dispatchEvent(new CustomEvent('fms:open', { bubbles: true, detail: person }));
  };
  const close = () => {
    root.classList.remove('is-open');
    list.querySelector('[aria-current]')?.focus();
  };

  find.addEventListener('input', paint);
  root.querySelector('[role="group"]').addEventListener('click', event => {
    const button = event.target.closest('button');
    if (!button) return;
    group = button.dataset.show;
    for (const other of button.parentElement.children) other.setAttribute('aria-pressed', other === button);
    paint();
  });
  root.querySelector('[data-add]').addEventListener('click', () => root.dispatchEvent(new CustomEvent('fms:add', { bubbles: true })));
  page.addEventListener('keydown', event => event.key === 'Escape' && close());
  root.addEventListener('fms:data', ({ detail }) => {
    people = detail;
    chosen = people[0];
    paint();
    if (chosen) show();
  });
  paint();
  show();
}
