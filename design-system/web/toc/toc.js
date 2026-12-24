for (const root of document.querySelectorAll('.fms-toc')) {
  const nav = root.querySelector('nav');
  const links = [...nav.querySelectorAll('a')];
  const heads = links.map(link => root.querySelector(link.getAttribute('href')) ?? root.getRootNode().querySelector(link.getAttribute('href')));
  // Works for the page itself, or for one scrolling box around the text.
  const box = root.querySelector('article');
  const scrolls = box.scrollHeight > box.clientHeight + 2 && /auto|scroll/.test(getComputedStyle(box).overflowY);
  const top = () => (scrolls ? box.getBoundingClientRect().top : 0);
  let held = 0;

  const mark = i => {
    const link = links[i];
    if (link.getAttribute('aria-current')) return;
    for (const other of links) other.removeAttribute('aria-current');
    link.setAttribute('aria-current', 'location');
    nav.style.setProperty('--y', link.offsetTop);
    nav.style.setProperty('--h', link.offsetHeight);
    if (nav.scrollWidth > nav.clientWidth) nav.scrollTo({ left: link.offsetLeft - 20, behavior: 'smooth' });
  };
  const spy = () => {
    if (Date.now() < held) return;
    const end = scrolls ? box.scrollTop + box.clientHeight >= box.scrollHeight - 2 : innerHeight + scrollY >= root.ownerDocument.documentElement.scrollHeight - 2;
    const line = top() + 30;
    mark(end ? links.length - 1 : Math.max(0, heads.findLastIndex(head => head.getBoundingClientRect().top <= line)));
  };

  nav.addEventListener('click', event => {
    const i = links.indexOf(event.target.closest('a'));
    if (i < 0) return;
    event.preventDefault();
    held = Date.now() + 700; // the headings passed on the way do not light up
    mark(i);
    const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
    (scrolls ? box : root.ownerDocument.defaultView).scrollBy({ top: heads[i].getBoundingClientRect().top - top() - 4, behavior: still ? 'auto' : 'smooth' });
    heads[i].tabIndex = -1;
    heads[i].focus({ preventScroll: true });
  });
  (scrolls ? box : root.ownerDocument.defaultView).addEventListener('scroll', spy, { passive: true });
  new ResizeObserver(() => {
    root.classList.toggle('is-narrow', root.clientWidth < 420);
    const now = links.find(link => link.getAttribute('aria-current'));
    now?.removeAttribute('aria-current');
    if (now) mark(links.indexOf(now));
    else spy();
  }).observe(root);
}
