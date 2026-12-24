for (const root of document.querySelectorAll('.fms-kanban')) {
  const columns = [...root.querySelectorAll('section')];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { help: 'Press Space to lift, arrows to move, Space to drop, Escape to cancel.', lift: 'Lifted.', at: (column, n, all) => `${column}, position ${n} of ${all}.`, drop: 'Dropped.', back: 'Cancelled.', full: column => `${column} is full.` }
    : { help: 'Tekan Spasi untuk mengangkat, panah untuk memindah, Spasi lagi untuk meletakkan, Escape untuk batal.', lift: 'Diangkat.', at: (column, n, all) => `${column}, urutan ${n} dari ${all}.`, drop: 'Diletakkan.', back: 'Dibatalkan.', full: column => `${column} sudah penuh.` };
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const lively = !still && +getComputedStyle(root).getPropertyValue('--motion') > 0;
  const say = Object.assign(document.createElement('div'), { className: 'fms-kanban-say', role: 'status' });
  root.append(say);
  const title = column => column.querySelector('h3').firstChild.textContent.trim();
  const list = column => column.querySelector('ul');
  for (const column of columns) {
    column.querySelector('h3').append(document.createElement('span'));
    column.setAttribute('aria-label', title(column));
  }
  for (const card of root.querySelectorAll('li')) {
    card.tabIndex = 0;
    card.setAttribute('aria-roledescription', words.help);
  }
  const count = () => {
    for (const column of columns) {
      const n = list(column).children.length;
      column.querySelector('h3 span').textContent = column.dataset.max ? `${n}/${column.dataset.max}` : n;
    }
  };
  const full = (column, card) => column.dataset.max && !list(column).contains(card) && list(column).children.length >= +column.dataset.max;

  /* Everything that shifts glides from where it was. */
  const glide = change => {
    const cards = [...root.querySelectorAll('li')];
    const before = new Map(cards.map(card => [card, card.getBoundingClientRect()]));
    change();
    if (still) return;
    for (const card of cards) {
      const [a, b] = [before.get(card), card.getBoundingClientRect()];
      if (Math.abs(a.x - b.x) + Math.abs(a.y - b.y) > 1) card.animate([{ transform: `translate(${a.x - b.x}px, ${a.y - b.y}px)` }, { transform: 'none' }], { duration: lively ? 340 : 160, easing: lively ? 'cubic-bezier(.3, 1.3, .4, 1)' : 'ease-out' });
    }
  };
  const done = (card, from) => {
    const column = card.closest('section');
    count();
    if (column === from.column && from.index === [...list(column).children].indexOf(card)) return;
    root.dispatchEvent(new CustomEvent('fms:move', { bubbles: true, detail: { card: card.dataset.value, to: column.dataset.value, index: [...list(column).children].indexOf(card) } }));
  };
  const place = card => ({ column: card.closest('section'), index: [...card.parentElement.children].indexOf(card), next: card.nextElementSibling });

  /* ---------- pointer ---------- */
  root.addEventListener('pointerdown', event => {
    const card = event.target.closest('li');
    if (!card || event.button) return;
    const start = { x: event.clientX, y: event.clientY };
    let ghost;
    let from;
    let tilt = 0;
    let lastX = start.x;
    let box;
    const lift = () => {
      from = place(card);
      box = card.getBoundingClientRect();
      ghost = Object.assign(document.createElement('div'), { className: 'fms-kanban-card', innerHTML: card.innerHTML, ariaHidden: 'true' });
      ghost.style.width = `${box.width}px`;
      root.append(ghost);
      if (ghost.showPopover) {
        ghost.popover = 'manual';
        ghost.showPopover(); // above everything, and free of clipping parents
      }
      card.classList.add('is-gap');
      root.setPointerCapture(event.pointerId);
      move(start);
    };
    const move = ({ x, y }) => {
      tilt = tilt * 0.8 + Math.max(-9, Math.min(9, (x - lastX) * 0.7)) * 0.2;
      lastX = x;
      ghost.style.transform = `translate(${box.x + x - start.x}px, ${box.y + y - start.y}px) rotate(${lively ? tilt : 0}deg)`;
      const middle = { x: box.x + x - start.x + box.width / 2, y: box.y + y - start.y + box.height / 2 };
      const column = columns.find(each => {
        const r = each.getBoundingClientRect();
        return middle.x >= r.left && middle.x <= r.right;
      });
      for (const each of columns) {
        each.classList.toggle('is-over', each === column && !full(column, card));
        each.classList.toggle('is-full', each === column && !!full(column, card));
      }
      if (!column || full(column, card)) return;
      const next = [...list(column).children].filter(other => other !== card).find(other => {
        const r = other.getBoundingClientRect();
        return middle.y < r.top + r.height / 2;
      });
      if (card.parentElement === list(column) && card.nextElementSibling === (next ?? null)) return;
      glide(() => list(column).insertBefore(card, next ?? null));
      count();
    };
    const over = async back => {
      clearTimeout(hold);
      for (const [type, handler] of handlers) root.removeEventListener(type, handler);
      if (!ghost) return;
      if (back) glide(() => list(from.column).insertBefore(card, from.next));
      for (const column of columns) column.classList.remove('is-over', 'is-full');
      const to = card.getBoundingClientRect();
      if (!still) await ghost.animate([{}, { transform: `translate(${to.x}px, ${to.y}px)` }], { duration: lively ? 300 : 130, easing: lively ? 'cubic-bezier(.3, 1.4, .5, 1)' : 'ease-out' }).finished.catch(() => {});
      ghost.remove();
      card.classList.remove('is-gap');
      if (!back) done(card, from);
      else count();
    };
    // A finger must rest for a moment, so scrolling still works.
    const touch = event.pointerType !== 'mouse';
    const hold = touch ? setTimeout(lift, 260) : 0;
    const handlers = Object.entries({
      pointermove(e) {
        const far = Math.hypot(e.clientX - start.x, e.clientY - start.y);
        if (!ghost && touch && far > 8) return over();
        if (!ghost && !touch && far > 5) lift();
        if (ghost) move({ x: e.clientX, y: e.clientY });
      },
      pointerup: () => over(),
      pointercancel: () => over(true),
      touchmove: e => ghost && e.preventDefault(),
    });
    for (const [type, handler] of handlers) root.addEventListener(type, handler, { passive: false });
  });
  root.addEventListener('contextmenu', event => event.pointerType === 'touch' && event.preventDefault());

  /* ---------- keyboard ---------- */
  let held = null;
  const drop = back => {
    const { card, from } = held;
    held = null;
    card.classList.remove('is-held');
    if (back) glide(() => list(from.column).insertBefore(card, from.next));
    say.textContent = back ? words.back : words.drop;
    if (back) count();
    else done(card, from);
    card.focus();
  };
  root.addEventListener('keydown', event => {
    const card = event.target.closest('li');
    if (!card) return;
    const here = () => words.at(title(card.closest('section')), [...card.parentElement.children].indexOf(card) + 1, card.parentElement.children.length);
    if (event.key === ' ' || event.key === 'Enter') {
      event.preventDefault();
      if (held) return drop();
      held = { card, from: place(card) };
      card.classList.add('is-held');
      say.textContent = `${words.lift} ${here()} ${words.help}`;
      return;
    }
    if (!held) return;
    if (event.key === 'Escape') {
      event.stopPropagation();
      return drop(true);
    }
    const step = { ArrowUp: [0, -1], ArrowDown: [0, 1], ArrowLeft: [-1, 0], ArrowRight: [1, 0] }[event.key];
    if (!step) return;
    event.preventDefault();
    const at = columns.indexOf(card.closest('section'));
    const column = columns[at + step[0]];
    if (!column) return;
    if (full(column, card)) return (say.textContent = words.full(title(column)));
    const others = [...list(column).children].filter(other => other !== card);
    const index = step[0] ? Math.min([...card.parentElement.children].indexOf(card), others.length) : Math.max(0, Math.min(others.length, [...card.parentElement.children].indexOf(card) + step[1]));
    glide(() => list(column).insertBefore(card, others[index] ?? null));
    card.focus();
    card.scrollIntoView({ block: 'nearest', inline: 'nearest' });
    count();
    say.textContent = here();
  });
  root.addEventListener('focusout', event => held && !event.relatedTarget?.closest?.('.fms-kanban') && setTimeout(() => held && root.getRootNode().activeElement !== held.card && drop()));
  count();
}
