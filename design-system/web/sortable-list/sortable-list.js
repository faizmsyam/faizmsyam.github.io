for (const root of document.querySelectorAll('.fms-sort')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { move: 'Move', held: (name, at, all) => `${name} picked up, position ${at} of ${all}. Use the arrow keys.`, now: (name, at, all) => `${name}, position ${at} of ${all}`, drop: 'dropped', back: 'moved back' }
    : { move: 'Pindahkan', held: (name, at, all) => `${name} diangkat, posisi ${at} dari ${all}. Pakai panah atas dan bawah.`, now: (name, at, all) => `${name}, posisi ${at} dari ${all}`, drop: 'diletakkan', back: 'dikembalikan' };
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const say = Object.assign(document.createElement('span'), { className: 'fms-sort-say' });
  say.setAttribute('role', 'status');
  root.after(say);
  const items = () => [...root.querySelectorAll('li')];
  const nameOf = item => item.firstChild.textContent.trim();

  const grip = `<svg viewBox="0 0 24 24" aria-hidden="true">${[6, 12, 18].map(y => `<circle cx="9" cy="${y}" r="1.8"/><circle cx="15" cy="${y}" r="1.8"/>`).join('')}</svg>`;
  const dress = item => {
    if (item.querySelector('button')) return;
    const handle = Object.assign(document.createElement('button'), { type: 'button', innerHTML: grip });
    handle.setAttribute('aria-label', `${words.move} ${nameOf(item)}`);
    item.append(handle);
  };
  items().forEach(dress);

  /* Run a change, then let every row glide from where it was. */
  const glide = (change, skip) => {
    const before = new Map(items().map(item => [item, item.getBoundingClientRect().top]));
    change();
    if (calm.matches) return;
    const style = getComputedStyle(root);
    const lively = +style.getPropertyValue('--motion') > 0;
    for (const item of items()) {
      const by = before.get(item) - item.getBoundingClientRect().top;
      if (by && item !== skip) item.animate([{ transform: `translateY(${by}px)` }, { transform: 'none' }], { duration: lively ? 380 : 160, easing: lively ? 'cubic-bezier(.34, 1.4, .64, 1)' : 'ease-out' });
    }
  };
  const report = () => root.dispatchEvent(new CustomEvent('fms:sort', { bubbles: true, detail: items().map(item => item.dataset.id ?? nameOf(item)) }));

  /* Pointer: the row follows the finger, the others step aside when their middle is passed. */
  let drag = null;
  root.addEventListener('pointerdown', event => {
    const item = event.target.closest('li');
    const handle = event.target.closest('button');
    if (!item || event.button || (event.pointerType !== 'mouse' && !handle)) return;
    drag = { item, id: event.pointerId, grab: event.clientY - item.getBoundingClientRect().top, start: items().indexOf(item), from: event.clientY, y: event.clientY };
  });
  const follow = now => {
    if (!drag?.live) return;
    const { item, y, grab } = drag;
    const k = Math.min(3, Math.max(0, now - (drag.then ?? now)) * 0.06); // sixtieths of a second since the last frame
    drag.then = now;
    item.style.transform = '';
    const row = item.getBoundingClientRect();
    const box = root.getBoundingClientRect();
    const top = Math.max(box.top - 14, Math.min(box.bottom - row.height + 14, y - grab));
    const middle = top + row.height / 2;
    const others = items().filter(other => other !== item);
    const next = others.find(other => middle < other.offsetTop + box.top + other.offsetHeight / 2);
    if ((next ?? null) !== (item.nextElementSibling ?? null)) glide(() => (next ? next.before(item) : root.append(item)), item);
    item.style.transform = `translateY(${top - item.getBoundingClientRect().top}px)`;
    // Near the edge of the screen the page scrolls along.
    const pull = y < 60 ? (y - 60) / 6 : y > innerHeight - 60 ? (y - innerHeight + 60) / 6 : 0;
    if (pull) scrollBy(0, pull * k);
    drag.frame = requestAnimationFrame(follow);
  };
  addEventListener('pointermove', event => {
    if (!drag || event.pointerId !== drag.id) return;
    drag.y = event.clientY;
    if (drag.live || Math.abs(event.clientY - drag.from) < 4) return;
    drag.live = true;
    drag.item.classList.add('is-held', 'is-dragged');
    follow(performance.now());
  });
  const drop = () => {
    if (!drag) return;
    const { item, live, frame, start } = drag;
    drag = null;
    cancelAnimationFrame(frame);
    if (!live) return;
    const from = item.getBoundingClientRect().top;
    item.style.transform = '';
    item.classList.remove('is-held', 'is-dragged');
    const by = from - item.getBoundingClientRect().top;
    if (!calm.matches) item.animate([{ transform: `translateY(${by}px)` }, { transform: 'none' }], { duration: 220, easing: 'ease-out' });
    if (items().indexOf(item) !== start) report();
  };
  addEventListener('pointerup', drop);
  addEventListener('pointercancel', drop);

  /* Keyboard: Space picks up, arrows move, Space drops, Escape puts it back. */
  let held = null;
  const place = () => [nameOf(held.item), items().indexOf(held.item) + 1, items().length];
  const release = word => {
    if (!held) return;
    held.item.classList.remove('is-held');
    say.textContent = `${words.now(...place())}, ${word}`;
    const moved = items().indexOf(held.item) !== held.start;
    held = null;
    if (moved) report();
  };
  root.addEventListener('keydown', event => {
    const item = event.target.closest('button')?.closest('li');
    if (!item) return;
    if (event.key === ' ' || event.key === 'Enter') {
      event.preventDefault();
      if (held) return release(words.drop);
      held = { item, start: items().indexOf(item) };
      item.classList.add('is-held');
      say.textContent = words.held(...place());
    } else if (held && (event.key === 'ArrowUp' || event.key === 'ArrowDown')) {
      event.preventDefault();
      const beside = event.key === 'ArrowUp' ? item.previousElementSibling : item.nextElementSibling;
      if (!beside) return;
      glide(() => (event.key === 'ArrowUp' ? beside.before(item) : beside.after(item)));
      event.target.focus();
      say.textContent = words.now(...place());
    } else if (held && event.key === 'Escape') {
      event.stopPropagation();
      const rest = items().filter(other => other !== item);
      glide(() => (rest[held.start] ? rest[held.start].before(item) : root.append(item)));
      event.target.focus();
      release(words.back);
    }
  });
  root.addEventListener('focusout', event => held && event.relatedTarget && !held.item.contains(event.relatedTarget) && release(words.drop));
  new MutationObserver(() => items().forEach(dress)).observe(root, { childList: true });
}
