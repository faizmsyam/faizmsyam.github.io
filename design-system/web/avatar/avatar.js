for (const root of document.querySelectorAll('.fms-face')) {
  const name = root.dataset.name ?? '';
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const status = { on: english ? 'online' : 'aktif', away: english ? 'away' : 'sedang pergi', off: english ? 'offline' : 'tidak aktif' }[root.dataset.status];
  const photo = root.querySelector('img');
  const letters = Object.assign(document.createElement('span'), { ariaHidden: 'true', textContent: name.split(/\s+/).slice(0, 2).map(word => word[0]).join('').toUpperCase() });

  // Initials wait behind the photo and show when it fails to load.
  root.prepend(letters);
  photo?.addEventListener('error', () => photo.remove());
  // Inside a link or button the name is already written next to it.
  if (root.closest('a, button')) root.ariaHidden = 'true';
  else {
    root.setAttribute('role', 'img');
    root.ariaLabel = [name, status].filter(Boolean).join(', ');
  }
  // The same name always gets the same colour.
  root.dataset.hue = [...name].reduce((sum, letter) => (sum * 31 + letter.codePointAt(0)) % 997, 7) % 4;
}
