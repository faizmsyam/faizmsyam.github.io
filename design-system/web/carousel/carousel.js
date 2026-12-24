for (const box of document.querySelectorAll('.fms-slides')) {
  const track = box.querySelector('.fms-slides-track');
  const slides = [...track.children];
  const dots = box.querySelector('.fms-slides-nav div');
  const [back, next] = box.querySelectorAll('.fms-slides-nav button');
  dots.append(...slides.map(() => document.createElement('span')));

  const step = () => slides[1].offsetLeft - slides[0].offsetLeft;
  const update = () => {
    const at = track.scrollLeft / step();
    slides.forEach((slide, i) => {
      const away = Math.max(-1, Math.min(1, i - at));
      slide.style.setProperty('--s', away);
      dots.children[i].style.setProperty('--on', 1 - Math.abs(away));
    });
  };
  const go = dir => {
    const at = Math.round(track.scrollLeft / step());
    const smooth = !matchMedia('(prefers-reduced-motion: reduce)').matches;
    track.scrollTo({ left: ((at + dir + slides.length) % slides.length) * step(), behavior: smooth ? 'smooth' : 'auto' });
  };
  track.addEventListener('scroll', update, { passive: true });
  back.addEventListener('click', () => go(-1));
  next.addEventListener('click', () => go(1));
  update();
}
