for (const root of document.querySelectorAll('.fms-aside')) {
  const [side, content] = root.children;
  const button = root.querySelector('[data-hide]');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const hide = button?.textContent.trim();
  const show = button?.dataset.show || (english ? 'Show filters' : 'Tampilkan saringan');
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  new ResizeObserver(() => root.classList.toggle('is-tall', content.offsetTop > side.offsetTop + side.offsetHeight - 4)).observe(root);

  button?.setAttribute('aria-expanded', true);
  button?.addEventListener('click', () => {
    const alone = root.classList.toggle('is-alone');
    button.textContent = alone ? show : hide;
    button.setAttribute('aria-expanded', !alone);
    root.dispatchEvent(new CustomEvent('fms:side', { bubbles: true, detail: !alone }));
    // Below each other there is no edge to slide under, so the side only fades.
    if (!alone && root.classList.contains('is-tall') && !calm.matches) side.animate([{ opacity: 0 }, { opacity: 1 }], 250);
  });
}
