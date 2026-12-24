for (const root of document.querySelectorAll('.fms-photos')) {
  const thumbs = [...root.querySelectorAll('button')];
  const words = (root.closest('[lang]')?.lang || 'id').startsWith('en') ? ['Previous photo', 'Next photo', 'Close', 'Photo'] : ['Foto sebelumnya', 'Foto berikutnya', 'Tutup', 'Foto'];
  const icon = d => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${d}"/></svg>`;
  const dialog = Object.assign(document.createElement('dialog'), {
    innerHTML: `<figure><img alt=""></figure><nav><span></span><button type="button" data-close aria-label="${words[2]}">${icon('m6.5 6.5 11 11m0-11-11 11')}</button><button type="button" data-go="-1" aria-label="${words[0]}">${icon('m14.5 6-6 6 6 6')}</button><button type="button" data-go="1" aria-label="${words[1]}">${icon('m9.5 6 6 6-6 6')}</button><p aria-live="polite"></p></nav>`,
  });
  root.append(dialog);
  const [figure, nav] = dialog.children;
  const image = figure.firstElementChild;
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const lively = () => !calm.matches && +getComputedStyle(root).getPropertyValue('--motion') > 0;
  let at = 0;
  let view = { x: 0, y: 0, zoom: 1 };

  const move = (next = {}) => {
    view = { ...view, ...next };
    if (view.zoom <= 1.01) view.zoom = 1;
    // A zoomed photo never leaves the screen completely.
    const [w, h] = [image.offsetWidth * view.zoom, image.offsetHeight * view.zoom];
    if (view.zoom > 1) {
      const [mx, my] = [Math.max(0, (w - innerWidth) / 2 + 40), Math.max(0, (h - innerHeight) / 2 + 40)];
      view.x = Math.min(mx, Math.max(-mx, view.x));
      view.y = Math.min(my, Math.max(-my, view.y));
    }
    figure.classList.toggle('is-zoomed', view.zoom > 1);
    image.style.transform = `translate(${view.x}px, ${view.y}px) scale(${view.zoom})`;
    dialog.style.setProperty('--shade', view.zoom > 1 ? 1 : Math.max(0.2, 1 - Math.abs(view.y) / 420).toFixed(2));
  };
  const glide = next => {
    image.style.transition = calm.matches ? '' : 'transform .28s cubic-bezier(.3, 1.1, .4, 1)';
    move(next);
    setTimeout(() => (image.style.transition = ''), 300);
  };
  const paint = () => {
    const small = thumbs[at].querySelector('img');
    image.src = thumbs[at].dataset.full || small.currentSrc || small.src;
    image.alt = small.alt;
    nav.querySelector('span').textContent = `${at + 1} / ${thumbs.length}`;
    nav.querySelector('p').textContent = small.alt;
    dialog.setAttribute('aria-label', `${words[3]} ${at + 1} / ${thumbs.length}`);
    for (const button of nav.querySelectorAll('[data-go]')) button.hidden = thumbs.length < 2;
    move({ x: 0, y: 0, zoom: 1 });
  };

  /* The photo grows out of its thumbnail, crop included, and shrinks back into it. */
  const fly = (back, from = image.style.transform) => {
    const small = thumbs[at].getBoundingClientRect();
    image.style.transform = '';
    const big = image.getBoundingClientRect();
    const scale = Math.max(small.width / big.width, small.height / big.height);
    const [cutX, cutY] = [(big.width - small.width / scale) / 2, (big.height - small.height / scale) / 2];
    const there = {
      transform: `translate(${small.left + small.width / 2 - big.left - big.width / 2}px, ${small.top + small.height / 2 - big.top - big.height / 2}px) scale(${scale})`,
      clipPath: `inset(${cutY}px ${cutX}px round ${parseFloat(getComputedStyle(thumbs[at]).borderRadius) / scale}px)`,
    };
    const here = { transform: from || 'none', clipPath: 'inset(0 round 6px)' };
    const soft = lively();
    return image.animate(back ? [here, there] : [there, here], { duration: calm.matches ? 1 : back ? 240 : soft ? 420 : 240, easing: back || !soft ? 'cubic-bezier(.4, 0, .2, 1)' : 'cubic-bezier(.3, 1.25, .4, 1)' }).finished.catch(() => {});
  };
  const open = i => {
    at = i;
    paint();
    dialog.showModal();
    const start = () => fly(false, 'none');
    if (image.complete) start();
    else image.addEventListener('load', start, { once: true });
  };
  const close = async () => {
    dialog.style.setProperty('--shade', 0);
    await fly(true);
    dialog.close();
    move({ x: 0, y: 0, zoom: 1 });
    thumbs[at].focus({ preventScroll: true });
  };
  const go = (step, from = 0) => {
    if (thumbs.length < 2) return glide({ x: 0 });
    const ghost = image.cloneNode();
    ghost.alt = '';
    figure.append(ghost);
    at = (at + step + thumbs.length) % thumbs.length;
    paint();
    const time = { duration: calm.matches ? 1 : 300, easing: 'cubic-bezier(.3, 1, .4, 1)' };
    ghost.animate([{ transform: `translateX(${from}px)` }, { transform: `translateX(${-step * innerWidth}px)`, opacity: 0.3 }], time).finished.finally(() => ghost.remove());
    image.animate([{ transform: `translateX(${step * innerWidth + from}px)` }, { transform: 'none' }], time);
  };
  const zoomTo = (zoom, cx = innerWidth / 2, cy = innerHeight / 2) => {
    const box = figure.getBoundingClientRect();
    const [px, py] = [cx - box.left - box.width / 2, cy - box.top - box.height / 2];
    const ratio = zoom / view.zoom;
    return zoom <= 1 ? { x: 0, y: 0, zoom: 1 } : { x: px - (px - view.x) * ratio, y: py - (py - view.y) * ratio, zoom };
  };

  /* One finger pans, swipes or pulls the photo away; two fingers zoom. */
  const fingers = new Map();
  let start = null;
  const begin = () => {
    const [a, b] = [...fingers.values()];
    start = a && { a: { ...a }, view: { ...view }, gap: b ? Math.hypot(a.x - b.x, a.y - b.y) : 0, way: '' };
  };
  figure.addEventListener('pointerdown', event => {
    if (event.button) return;
    figure.setPointerCapture(event.pointerId);
    fingers.set(event.pointerId, { x: event.clientX, y: event.clientY });
    begin();
  });
  figure.addEventListener('pointermove', event => {
    if (!fingers.has(event.pointerId) || !start) return;
    fingers.set(event.pointerId, { x: event.clientX, y: event.clientY });
    const [a, b] = [...fingers.values()];
    if (b) {
      if (start.gap) move(zoomTo(Math.min(5, Math.max(1, (start.view.zoom * Math.hypot(a.x - b.x, a.y - b.y)) / start.gap)), (a.x + b.x) / 2, (a.y + b.y) / 2));
      return;
    }
    const [dx, dy] = [a.x - start.a.x, a.y - start.a.y];
    if (start.view.zoom > 1) return move({ x: start.view.x + dx, y: start.view.y + dy });
    if (!start.way && Math.hypot(dx, dy) > 8) {
      start.way = Math.abs(dx) > Math.abs(dy) ? 'x' : 'y';
      dialog.classList.add('is-dragging');
    }
    if (start.way) move(start.way === 'x' ? { x: dx } : { y: dy });
  });
  const lift = event => {
    if (!fingers.delete(event.pointerId) || !start) return;
    const { way } = start;
    dialog.classList.remove('is-dragging');
    if (fingers.size) return begin();
    start = null;
    if (view.zoom > 1 || !way) return;
    if (way === 'y' && Math.abs(view.y) > 110) close();
    else if (way === 'x' && Math.abs(view.x) > Math.min(110, innerWidth / 5)) go(view.x < 0 ? 1 : -1, view.x);
    else glide({ x: 0, y: 0 });
  };
  figure.addEventListener('dragstart', event => event.preventDefault()); // a mouse would pick up the picture itself
  figure.addEventListener('pointerup', lift);
  figure.addEventListener('pointercancel', lift);
  figure.addEventListener('dblclick', event => glide(view.zoom > 1 ? zoomTo(1) : zoomTo(2.5, event.clientX, event.clientY)));
  figure.addEventListener('wheel', event => {
    event.preventDefault();
    move(zoomTo(Math.min(5, Math.max(1, view.zoom * Math.exp(-event.deltaY / 400))), event.clientX, event.clientY));
  }, { passive: false });

  thumbs.forEach((thumb, i) => thumb.addEventListener('click', () => open(i)));
  nav.addEventListener('click', event => {
    const button = event.target.closest('button');
    if (button?.dataset.go) go(+button.dataset.go);
    else if (button) close();
  });
  dialog.addEventListener('keydown', event => {
    if (event.key === 'ArrowRight') go(1);
    if (event.key === 'ArrowLeft') go(-1);
    if (event.key === '+' || event.key === '=') glide(zoomTo(Math.min(5, view.zoom * 1.6)));
    if (event.key === '-') glide(zoomTo(view.zoom / 1.6));
    if (event.key === '0') glide(zoomTo(1));
  });
  dialog.addEventListener('cancel', event => {
    event.preventDefault();
    close();
  });
}
