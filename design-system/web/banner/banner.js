for (const root of document.querySelectorAll('.fms-banner')) {
  const list = root.querySelector('ul');
  const items = [...list.children];
  const words = (root.closest('[lang]')?.lang || 'id').startsWith('en') ? ['Previous announcement', 'Next announcement', 'Close announcements'] : ['Pengumuman sebelumnya', 'Pengumuman berikutnya', 'Tutup pengumuman'];
  const icon = d => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${d}"/></svg>`;
  // Changing one word in data-key shows the banner again to everyone.
  const seen = {
    get: () => {
      try {
        return root.dataset.key && localStorage.getItem(`fms-banner-${root.dataset.key}`);
      } catch {
        return null; // storage can be blocked
      }
    },
    set: () => {
      try {
        if (root.dataset.key) localStorage.setItem(`fms-banner-${root.dataset.key}`, 'tutup');
      } catch {}
    },
  };
  if (seen.get()) {
    root.hidden = true;
    root.style.display = 'none';
    continue;
  }

  let at = 0;
  const show = to => {
    at = (to + items.length) % items.length;
    items.forEach((item, i) => {
      item.classList.toggle('is-on', i === at);
      item.classList.toggle('is-past', i < at);
      item.inert = i !== at;
    });
    const count = root.querySelector('div span');
    if (count) count.textContent = `${at + 1}/${items.length}`;
  };
  list.classList.add('is-ready');
  if (items.length > 1) {
    root.insertAdjacentHTML('afterbegin', `<div><button type="button" aria-label="${words[0]}">${icon('m14.5 6-6 6 6 6')}</button><span aria-hidden="true"></span><button type="button" aria-label="${words[1]}">${icon('m9.5 6 6 6-6 6')}</button></div>`);
    const [back, next] = root.querySelectorAll('div button');
    back.addEventListener('click', () => show(at - 1));
    next.addEventListener('click', () => show(at + 1));
    list.setAttribute('aria-live', 'polite');
  }
  if (root.dataset.close !== 'off') {
    root.insertAdjacentHTML('beforeend', `<button type="button" aria-label="${words[2]}">${icon('m6.5 6.5 11 11m0-11-11 11')}</button>`);
    root.lastElementChild.addEventListener('click', () => {
      root.style.height = `${root.offsetHeight}px`;
      void root.offsetHeight;
      root.classList.add('is-gone');
      seen.set();
      setTimeout(() => (root.hidden = true), 300);
      root.dispatchEvent(new CustomEvent('fms:close', { bubbles: true }));
    });
  }
  show(0);
}
