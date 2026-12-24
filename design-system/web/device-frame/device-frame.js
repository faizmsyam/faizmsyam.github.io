for (const root of document.querySelectorAll('.fms-devices')) {
  const devices = [...root.querySelectorAll('.fms-device')].slice(0, 2);
  if (devices.length < 2) continue;
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const buttons = devices.map(device => {
    const button = Object.assign(document.createElement('button'), { type: 'button' });
    button.setAttribute('aria-label', `${english ? 'Bring to front' : 'Bawa ke depan'}: ${device.getAttribute('aria-label') ?? device.dataset.url ?? ''}`);
    return button;
  });

  /* The one behind is covered by a button; the one in front can be used. */
  const set = (front, moved) => {
    devices.forEach((device, i) => {
      const behind = i !== front;
      device.classList.toggle('is-front', !behind);
      device.classList.toggle('is-behind', behind);
      device.firstElementChild.inert = behind;
      if (behind) device.append(buttons[i]);
      else buttons[i].remove();
      if (!moved) return;
      device.style.setProperty('--away', i ? 1 : -1);
      device.classList.remove('is-swapping');
      void device.offsetWidth;
      device.classList.add('is-swapping');
    });
  };
  buttons.forEach((button, i) =>
    button.addEventListener('click', () => {
      set(i, true);
      buttons[1 - i].focus({ preventScroll: true });
    }),
  );
  set(1);
}
