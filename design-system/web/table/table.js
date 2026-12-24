const quiet = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const table of document.querySelectorAll('.fms-table')) {
  const heads = [...table.querySelectorAll('th')];
  const body = table.querySelector('tbody');
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(table).getPropertyValue('--motion') > 0;

  const sort = column => {
    const head = heads[column];
    const down = head.getAttribute('aria-sort') === 'ascending';
    for (const th of heads) th.setAttribute('aria-sort', th === head ? (down ? 'descending' : 'ascending') : 'none');
    const key = row => row.cells[column].dataset.v ?? row.cells[column].textContent;
    const rows = [...body.rows];
    const before = new Map(rows.map(row => [row, row.offsetTop]));
    rows.sort((a, b) => key(a).localeCompare(key(b), 'id', { numeric: true }) * (down ? -1 : 1));
    body.append(...rows);
    if (quiet) return;
    // Slide every row from its old place to its new one.
    for (const row of rows) {
      const moved = before.get(row) - row.offsetTop;
      if (!moved) continue;
      row.style.zIndex = moved > 0 ? 1 : 0;
      row.animate([{ transform: `translateY(${moved}px)` }, { transform: 'none' }], { duration: lively() ? 420 : 180, easing: lively() ? 'cubic-bezier(.3, 1.2, .4, 1)' : 'ease-out' });
    }
  };
  heads.forEach((head, i) => head.querySelector('button').addEventListener('click', () => sort(i)));
}
