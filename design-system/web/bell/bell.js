for (const box of document.querySelectorAll('.fms-bell')) {
  const bell = box.querySelector('.fms-bell-main');
  const badge = box.querySelector('b');
  let unread = +badge.textContent;

  // box.notify(3) sets the unread count and rings when it went up.
  box.notify = next => {
    const more = next > unread;
    unread = next;
    if (unread) badge.textContent = unread > 99 ? '99+' : unread;
    box.classList.toggle('is-empty', !unread);
    bell.setAttribute('aria-label', unread ? `Notifikasi, ${unread} belum dibaca` : 'Notifikasi, semua sudah dibaca');
    if (!more) return;
    box.classList.remove('is-ringing');
    void box.offsetWidth;
    box.classList.add('is-ringing');
  };
  bell.addEventListener('click', () => box.notify(0));
  box.querySelector('.fms-bell-add')?.addEventListener('click', () => box.notify(unread + 1)); // demo button, optional
}
