const title = new Intl.DateTimeFormat('id-ID', { month: 'long', year: 'numeric' });
const spoken = new Intl.DateTimeFormat('id-ID', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
const slow = !matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const picker of document.querySelectorAll('.fms-date')) {
  const heading = picker.querySelector('h3');
  const view = picker.querySelector('.fms-date-view');
  const today = new Date();
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(picker).getPropertyValue('--motion') > 0;
  const iso = date => [date.getFullYear(), date.getMonth() + 1, date.getDate()].map(n => String(n).padStart(2, '0')).join('-');
  let selected = today.toDateString();
  // data-name sends the date as 2026-12-24 along with a normal form.
  const field = Object.assign(document.createElement('input'), { type: 'hidden', name: picker.dataset.name ?? '', value: iso(today) });
  if (field.name) picker.append(field);
  let month = new Date(today.getFullYear(), today.getMonth(), 1);

  const build = () => {
    const grid = Object.assign(document.createElement('div'), { className: 'fms-date-grid' });
    const days = new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate();
    for (let d = 1; d <= days; d++) {
      const date = new Date(month.getFullYear(), month.getMonth(), d);
      const day = Object.assign(document.createElement('button'), { type: 'button', textContent: d });
      day.dataset.date = date.toDateString();
      day.setAttribute('aria-label', spoken.format(date));
      day.setAttribute('aria-pressed', day.dataset.date === selected);
      if (day.dataset.date === today.toDateString()) day.classList.add('is-today');
      if (d === 1) day.style.gridColumnStart = ((date.getDay() + 6) % 7) + 1; // weeks start on Monday
      grid.append(day);
    }
    heading.textContent = title.format(month);
    return grid;
  };
  const move = dir => {
    month = new Date(month.getFullYear(), month.getMonth() + dir, 1);
    const old = view.lastElementChild;
    const next = build();
    view.append(next);
    if (!slow) return old.remove();
    const timing = { duration: lively() ? 340 : 160, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    next.animate([{ transform: `translateX(${dir * 100}%)` }, { transform: 'none' }], timing);
    old.animate([{ transform: 'none' }, { transform: `translateX(${dir * -100}%)`, opacity: 0 }], timing).onfinish = () => old.remove();
  };

  picker.addEventListener('click', event => {
    const button = event.target.closest('button');
    if (button?.dataset.move) return move(+button.dataset.move);
    if (!button?.dataset.date) return;
    selected = button.dataset.date;
    field.value = iso(new Date(selected));
    for (const day of view.querySelectorAll('button')) day.setAttribute('aria-pressed', day === button);
    picker.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: new Date(selected) }));
  });
  view.addEventListener('keydown', event => {
    const step = { ArrowRight: 1, ArrowLeft: -1, ArrowDown: 7, ArrowUp: -7 }[event.key];
    if (!step) return;
    event.preventDefault();
    const days = [...view.lastElementChild.children];
    days[days.indexOf(event.target) + step]?.focus();
  });
  view.append(build());
}
