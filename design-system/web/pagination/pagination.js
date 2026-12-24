for (const nav of document.querySelectorAll('.fms-pages')) {
  const total = +nav.dataset.total;
  let page = +nav.dataset.page;
  const arrow = dir => `<button type="button" data-to="${page + dir}" aria-label="Halaman ${dir < 0 ? 'sebelumnya' : 'berikutnya'}" ${page + dir < 1 || page + dir > total ? 'disabled' : ''}><svg viewBox="0 0 24 24" aria-hidden="true"><path d="${dir < 0 ? 'm15 6-6 6 6 6' : 'm9 6 6 6-6 6'}" /></svg></button>`;

  // Always five slots, so the bar never changes width while paging.
  const slots = () => {
    if (total <= 5) return Array.from({ length: total }, (_, i) => i + 1);
    if (page < 4) return [1, 2, 3, 0, total];
    if (page > total - 3) return [1, 0, total - 2, total - 1, total];
    return [1, 0, page, 0, total];
  };
  const draw = () => {
    nav.innerHTML = arrow(-1) + slots().map(n => (n ? `<button type="button" data-to="${n}" aria-label="Halaman ${n}" ${n === page ? 'aria-current="page"' : ''}>${n}</button>` : '<span aria-hidden="true">&hellip;</span>')).join('') + arrow(1);
    nav.style.setProperty('--i', slots().indexOf(page) + 1); // slot 0 is the back arrow
  };
  nav.addEventListener('click', event => {
    const to = +event.target.closest('[data-to]')?.dataset.to;
    if (!to || to === page) return;
    page = to;
    draw();
    nav.classList.add('is-ready');
    nav.querySelector('[aria-current]').focus({ preventScroll: true });
    nav.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: page }));
  });
  draw();
}
