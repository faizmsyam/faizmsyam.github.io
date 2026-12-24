/* Only the counter needs script: change data-count and the number updates, 99+ at most. */
for (const root of document.querySelectorAll('.fms-badge')) {
  const count = root.querySelector('[data-count]');
  if (!count) continue;
  const show = () => {
    const n = +count.dataset.count;
    count.textContent = n > 99 ? '99+' : n;
    count.hidden = !n;
    count.classList.remove('is-new');
    void count.offsetWidth;
    count.classList.add('is-new');
  };
  new MutationObserver(show).observe(count, { attributes: true, attributeFilter: ['data-count'] });
  // Demo: every press brings one more message.
  if ('add' in root.dataset) root.addEventListener('click', () => (count.dataset.count = +count.dataset.count + 1));
}
