for (const root of document.querySelectorAll('.fms-shell')) {
  const frame = root.firstElementChild;
  const nav = frame.querySelector('nav');
  const main = frame.querySelector('main');
  const fold = frame.querySelector('[data-fold]');
  const patch = document.createElement('i');
  patch.className = 'is-still';
  nav.prepend(patch);

  const follow = () => {
    const link = nav.querySelector('[aria-current]');
    patch.hidden = !link;
    if (!link) return;
    patch.style.width = `${link.offsetWidth}px`;
    patch.style.height = `${link.offsetHeight}px`;
    patch.style.transform = `translate(${link.offsetLeft}px, ${link.offsetTop}px)`;
  };
  follow();
  // The menu changes shape with the width; the patch jumps along instead of flying across.
  new ResizeObserver(() => {
    patch.classList.add('is-still');
    follow();
    requestAnimationFrame(() => patch.classList.remove('is-still'));
  }).observe(nav);

  nav.addEventListener('click', event => {
    const link = event.target.closest('a');
    if (!link || link.hasAttribute('aria-current')) return;
    nav.querySelector('[aria-current]')?.removeAttribute('aria-current');
    link.setAttribute('aria-current', 'page');
    follow();
    // Cancel this event to load the page yourself, for example with fetch or a router.
    const go = root.dispatchEvent(new CustomEvent('fms:navigate', { bubbles: true, cancelable: true, detail: link.getAttribute('href') }));
    if (!go) event.preventDefault();
  });

  const key = root.dataset.key && `fms-shell-${root.dataset.key}`;
  const set = folded => {
    frame.classList.toggle('is-folded', folded);
    fold?.setAttribute('aria-expanded', !folded);
    // Folded links show only an icon, so their name moves to a tooltip.
    for (const link of nav.querySelectorAll('a')) folded ? (link.title = link.textContent.trim()) : link.removeAttribute('title');
  };
  try {
    set(key ? localStorage.getItem(key) === '1' : false);
  } catch {
    set(false); // storage can be blocked
  }
  fold?.addEventListener('click', () => {
    const folded = !frame.classList.contains('is-folded');
    set(folded);
    try {
      if (key) localStorage.setItem(key, folded ? '1' : '0');
    } catch {}
  });
  main.tabIndex = -1;
}
