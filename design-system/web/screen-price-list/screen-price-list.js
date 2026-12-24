for (const root of document.querySelectorAll('.fms-prices')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { less: 'Fewer', more: 'Add', out: 'Sold out', count: n => `${n} ${n === 1 ? 'item' : 'items'}`, see: 'show order', hide: 'hide order', sent: 'Order sent', fail: 'Not sent yet. Try again.', none: q => `Nothing matches "${q}".` }
    : { less: 'Kurangi', more: 'Tambah', out: 'Habis', count: n => `${n} pilihan`, see: 'lihat pesanan', hide: 'tutup pesanan', sent: 'Pesanan terkirim', fail: 'Belum terkirim. Coba lagi.', none: q => `Tidak ada produk bernama "${q}".` };
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const lively = () => !calm.matches && getComputedStyle(root).getPropertyValue('--motion') > 0;
  const number = value => value.toLocaleString(english ? 'en' : 'id');
  const money = value => `${english ? 'IDR' : 'Rp'}\u00a0${number(value)}`;
  const make = (tag, text = '', more) => Object.assign(document.createElement(tag), { textContent: text }, more);
  const send = (name, detail) => root.dispatchEvent(new CustomEvent(name, { bubbles: true, detail }));
  const [find, nav, cart, order] = ['[type="search"]', 'nav', 'aside', '[data-order]'].map(s => root.querySelector(s));
  root.tabIndex = -1;

  /* The markup only holds names, notes, and prices. Dots, amounts, and buttons are added here. */
  const items = [...root.querySelectorAll('[data-price]')].map(row => {
    const title = row.querySelector('b');
    const name = title.textContent;
    const item = { row, name, price: +row.dataset.price, count: 0, words: row.textContent.toLowerCase(), output: make('output', '0') };
    const note = [...row.childNodes].filter(node => node.nodeType === 3).map(node => node.data).join('').trim();
    const tools = make('span');
    tools.setAttribute('role', 'group');
    tools.setAttribute('aria-label', name);
    const [less, more] = [-1, 1].map(by => {
      const button = make('button', '', { type: 'button' });
      button.dataset[by > 0 ? 'more' : 'less'] = '';
      button.setAttribute('aria-label', `${by > 0 ? words.more : words.less} ${name}`);
      button.addEventListener('click', () => {
        item.count = Math.min(99, Math.max(0, item.count + by));
        if (!item.count) more.focus();
        paint();
        if (by > 0) fly(button);
        send('fms:cart', picked());
      });
      return button;
    });
    tools.append(less, item.output, more);
    row.replaceChildren(title, make('i'), make('data', number(item.price), { value: item.price }), make('small', note), tools, make('em', words.out));
    return item;
  });
  const picked = () => items.filter(item => item.count).map(({ name, price, count }) => ({ name, price, count }));

  const lines = make('div');
  lines.dataset.lines = '';
  lines.append(make('ul'));
  const sum = make('button', '', { type: 'button' });
  sum.dataset.sum = '';
  const [many, total] = [make('span'), make('b')];
  sum.append(many, total);
  order.before(lines, sum);

  let [shown, frame, done] = [0, 0, null];
  const roll = to => {
    cancelAnimationFrame(frame);
    const [from, start, still] = [shown, performance.now(), !lively()];
    const step = now => {
      const t = still ? 1 : Math.min(1, Math.max(0, now - start) / 360);
      shown = Math.round(from + (to - from) * (1 - (1 - t) ** 3));
      total.textContent = money(shown);
      if (t < 1) frame = requestAnimationFrame(step);
    };
    step(start);
  };
  const unfold = open => {
    cart.classList.toggle('is-open', open);
    sum.setAttribute('aria-expanded', open);
    sum.setAttribute('aria-label', `${many.textContent}, ${money(sum.value | 0)}, ${open ? words.hide : words.see}`);
  };
  const paint = () => {
    const now = picked();
    const amount = now.reduce((all, item) => all + item.price * item.count, 0);
    for (const item of items) {
      item.row.classList.toggle('is-picked', item.count > 0);
      if (item.output.textContent !== String(item.count)) item.output.textContent = item.count;
    }
    if (now.length) {
      lines.firstChild.replaceChildren(...now.map(item => {
        const line = make('li');
        line.append(make('b', `${item.count}×`), item.name, make('span', number(item.price * item.count)));
        return line;
      }));
      many.textContent = words.count(now.reduce((all, item) => all + item.count, 0));
      sum.value = amount;
      roll(amount);
    } else shown = 0;
    cart.classList.toggle('is-empty', !now.length && !done);
    order.disabled = !now.length;
    unfold(now.length > 0 && cart.classList.contains('is-open'));
  };
  sum.addEventListener('click', () => unfold(!cart.classList.contains('is-open')));

  /* What was picked jumps into the order. */
  const fly = from => {
    if (!lively()) return;
    const drop = make('i', '', { className: 'fms-prices-drop' });
    root.append(drop);
    const [zero, a, box] = [drop, from, root].map(e => e.getBoundingClientRect());
    const [x, y] = [a.x + a.width / 2 - 9 - zero.x, a.y + a.height / 2 - 9 - zero.y];
    const [X, Y] = [box.x + cart.offsetLeft + 24 - zero.x, box.y + cart.offsetTop - root.scrollTop + 22 - zero.y];
    const end = () => {
      drop.remove();
      cart.classList.remove('is-bump');
      void cart.offsetWidth;
      cart.classList.add('is-bump');
    };
    drop.animate([
      { transform: `translate(${x}px, ${y}px)`, easing: 'cubic-bezier(.2, .6, .5, 1)' },
      { offset: .35, transform: `translate(${x + (X - x) * .3}px, ${Math.min(y, Y) - 44}px)`, easing: 'cubic-bezier(.5, 0, .9, .5)' },
      { transform: `translate(${X}px, ${Y}px) scale(.5)` },
    ], 460).finished.then(end, end);
  };

  /* Send the order. It is only emptied once the kitchen has it. */
  order.addEventListener('click', async () => {
    if (order.ariaBusy) return;
    let wait;
    send('fms:order', { items: picked(), total: +sum.value, until: promise => (wait = promise) });
    order.ariaBusy = true;
    let ok = true;
    try {
      await wait;
    } catch {
      ok = false;
    }
    order.ariaBusy = null;
    done?.remove();
    const note = (done = make('div', ok ? words.sent : words.fail, { className: `fms-prices-done${ok ? '' : ' is-bad'}` }));
    note.setAttribute('role', 'status');
    cart.append(note);
    if (ok) {
      if (cart.contains(document.activeElement)) root.focus({ preventScroll: true });
      for (const item of items) item.count = 0;
      paint();
    }
    setTimeout(() => {
      if (done !== note) return;
      done = null;
      paint();
      setTimeout(() => note.remove(), ok ? 260 : 0);
    }, ok ? 2200 : 2800);
  });

  /* The kitchen ran out: { name, out } */
  root.addEventListener('fms:stock', ({ detail }) => {
    const item = items.find(other => other.name === detail.name);
    if (!item) return;
    item.row.toggleAttribute('data-out', detail.out);
    if (detail.out) item.count = 0;
    paint();
  });

  const links = [...nav.querySelectorAll('a')];
  const parts = links.map(link => root.querySelector(link.hash));
  let told = null; // the group somebody asked for, until they scroll themselves
  const mark = () => {
    const open = parts.filter(part => !part.hidden);
    const edge = nav.getBoundingClientRect().bottom + 24;
    const end = root.scrollTop > 0 && root.scrollTop + root.clientHeight >= root.scrollHeight - 4;
    const now = told ?? (end ? open.at(-1) : null) ?? open.findLast(part => part.getBoundingClientRect().top <= edge) ?? open[0];
    links.forEach((link, i) => {
      const on = parts[i] === now;
      if (on === link.hasAttribute('aria-current')) return;
      if (!on) return link.removeAttribute('aria-current');
      link.setAttribute('aria-current', true);
      nav.scrollTo({ left: link.offsetLeft - 40, behavior: calm.matches ? 'auto' : 'smooth' });
    });
  };
  for (const kind of ['wheel', 'touchmove', 'keydown']) root.addEventListener(kind, () => (told = null), { passive: true });
  root.addEventListener('scroll', mark, { passive: true });
  links.forEach((link, i) =>
    link.addEventListener('click', event => {
      event.preventDefault();
      told = parts[i];
      parts[i].scrollIntoView({ behavior: calm.matches ? 'auto' : 'smooth', block: 'start' });
      mark();
    }),
  );

  const none = make('p', '', { className: 'fms-prices-none', hidden: true });
  none.setAttribute('role', 'status');
  parts.at(-1).after(none);
  find.addEventListener('input', () => {
    const q = find.value.trim().toLowerCase();
    for (const item of items) item.row.hidden = !item.words.includes(q);
    parts.forEach((part, i) => (part.hidden = links[i].hidden = !part.querySelector('[data-price]:not([hidden])')));
    none.hidden = parts.some(part => !part.hidden);
    none.textContent = none.hidden ? '' : words.none(find.value.trim());
    told = null;
    mark();
  });
  paint();
  mark();
}
