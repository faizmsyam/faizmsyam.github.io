for (const root of document.querySelectorAll('.fms-tour')) {
  const steps = [...root.querySelectorAll('li[data-target]')];
  const starter = root.querySelector('[data-start]');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { back: 'Back', skip: 'Skip', next: 'Next', done: 'Done', of: (a, b) => `Step ${a} of ${b}` } : { back: 'Kembali', skip: 'Lewati', next: 'Lanjut', done: 'Selesai', of: (a, b) => `Langkah ${a} dari ${b}` };
  const dialog = document.createElement('dialog');
  dialog.innerHTML = `<div class="fms-tour-light"></div><div class="fms-tour-card"><b tabindex="-1"></b><p></p><footer>${steps.map(() => '<i></i>').join('')}<button type="button"></button><button type="button"></button></footer></div>`;
  root.append(dialog);
  const [light, card] = dialog.children;
  const [title, text, foot] = card.children;
  const [back, next] = foot.querySelectorAll('button');
  let at = 0;

  const target = () => document.querySelector(steps[at].dataset.target);
  const place = still => {
    const box = target().getBoundingClientRect();
    const pad = 6;
    for (const el of [light, card]) el.classList.toggle('is-still', !!still);
    light.style.cssText = `width: ${box.width + pad * 2}px; height: ${box.height + pad * 2}px; transform: translate(${box.left - pad}px, ${box.top - pad}px)`;
    const above = box.bottom + card.offsetHeight + 30 > innerHeight && box.top > card.offsetHeight + 30;
    const middle = box.left + box.width / 2;
    const left = Math.min(Math.max(12, middle - card.offsetWidth / 2), innerWidth - card.offsetWidth - 12);
    card.classList.toggle('is-above', above);
    card.style.transform = `translate(${left}px, ${above ? box.top - card.offsetHeight - 22 : box.bottom + 22}px)`;
    card.style.setProperty('--tip', `${Math.min(Math.max(24, middle - left), card.offsetWidth - 24)}px`);
  };
  const show = (to, still) => {
    at = to;
    target().scrollIntoView({ block: 'nearest' });
    title.textContent = steps[at].querySelector('b').textContent;
    text.textContent = steps[at].querySelector('p').textContent;
    dialog.setAttribute('aria-label', words.of(at + 1, steps.length));
    foot.querySelectorAll('i').forEach((dot, i) => dot.classList.toggle('is-now', i === at));
    back.textContent = at ? words.back : words.skip;
    next.textContent = at === steps.length - 1 ? words.done : words.next;
    place(still);
    title.focus();
  };
  const end = finished => {
    dialog.close();
    // Remember it, so the tour is offered once. Storage can be blocked; that is fine.
    try {
      if (root.dataset.key) localStorage.setItem(root.dataset.key, 'selesai');
    } catch {}
    root.dispatchEvent(new CustomEvent('fms:tour', { bubbles: true, detail: { finished, step: at + 1 } }));
  };
  const start = () => {
    dialog.showModal();
    show(0, true);
  };

  starter?.addEventListener('click', start);
  back.addEventListener('click', () => (at ? show(at - 1) : end(false)));
  next.addEventListener('click', () => (at < steps.length - 1 ? show(at + 1) : end(true)));
  dialog.addEventListener('cancel', event => {
    event.preventDefault();
    end(false);
  });
  dialog.addEventListener('keydown', event => {
    if (event.key === 'ArrowRight') next.click();
    if (event.key === 'ArrowLeft' && at) back.click();
  });
  addEventListener('resize', () => dialog.open && place(true));
  addEventListener('scroll', () => dialog.open && place(true), { capture: true, passive: true });
  let seen = false;
  try {
    seen = !!localStorage.getItem(root.dataset.key);
  } catch {}
  if (root.hasAttribute('data-auto') && !seen) start();
}
