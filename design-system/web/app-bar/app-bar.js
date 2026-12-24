for (const screen of document.querySelectorAll('.fms-screen')) {
  const update = () => screen.style.setProperty('--p', Math.min(1, screen.scrollTop / 68));
  screen.addEventListener('scroll', update, { passive: true });
  update();
}
