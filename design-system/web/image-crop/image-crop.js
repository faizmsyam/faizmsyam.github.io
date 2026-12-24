for (const root of document.querySelectorAll('.fms-crop')) {
  const frame = root.querySelector('.fms-crop-frame');
  const image = root.querySelector('img');
  const zoom = root.querySelector('input[type="range"]');
  const file = root.querySelector('input[type="file"]');
  const ratio = +root.dataset.ratio || 1;
  const size = +root.dataset.size || 512; // width of the result in pixels
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const hole = Object.assign(document.createElement('div'), { className: 'fms-crop-hole' });
  frame.append(hole);
  Object.assign(frame, { tabIndex: 0, role: 'group', ariaLabel: english ? 'Photo. Arrow keys move it, plus and minus zoom.' : 'Foto. Panah menggesernya, plus dan minus memperbesar.' });
  let cut = { x: 0, y: 0, w: 1, h: 1 }; // the hole, in frame pixels
  let at = { x: 0, y: 0 }; // top left of the picture, in frame pixels
  let base = 1; // scale at which the picture just covers the hole
  let late;

  const scale = () => base * zoom.value;
  const paint = () => {
    const [w, h] = [image.naturalWidth * scale(), image.naturalHeight * scale()];
    // The picture always covers the hole.
    at.x = Math.min(cut.x, Math.max(cut.x + cut.w - w, at.x));
    at.y = Math.min(cut.y, Math.max(cut.y + cut.h - h, at.y));
    image.style.transform = `translate(${at.x}px, ${at.y}px) scale(${scale()})`;
    clearTimeout(late);
    late = setTimeout(tell, 250);
  };
  /* Zooms around a point, so what is under it stays there. */
  const resize = (value, x = cut.x + cut.w / 2, y = cut.y + cut.h / 2) => {
    const before = scale();
    zoom.value = value;
    const k = scale() / before;
    at = { x: x - (x - at.x) * k, y: y - (y - at.y) * k };
    paint();
  };
  const fit = () => {
    if (!image.naturalWidth) return;
    // One unit is one pixel of the photo, also for a picture that states no size.
    image.style.width = `${image.naturalWidth}px`;
    image.style.height = `${image.naturalHeight}px`;
    const [w, h] = [frame.clientWidth, frame.clientHeight];
    const cw = Math.min(w - 32, (h - 32) * ratio);
    cut = { x: (w - cw) / 2, y: (h - cw / ratio) / 2, w: cw, h: cw / ratio };
    hole.style.cssText = `left: ${cut.x}px; top: ${cut.y}px; width: ${cut.w}px; height: ${cut.h}px`;
    base = Math.max(cut.w / image.naturalWidth, cut.h / image.naturalHeight);
    // Start with the whole frame covered; zooming out stops at the hole.
    zoom.value = zoom.dataset.last = Math.max(w / image.naturalWidth, h / image.naturalHeight) / base;
    at = { x: (w - image.naturalWidth * scale()) / 2, y: (h - image.naturalHeight * scale()) / 2 };
    paint();
  };
  const result = () => {
    const canvas = Object.assign(document.createElement('canvas'), { width: size, height: Math.round(size / ratio) });
    const k = 1 / scale();
    canvas.getContext('2d').drawImage(image, (cut.x - at.x) * k, (cut.y - at.y) * k, cut.w * k, cut.h * k, 0, 0, canvas.width, canvas.height);
    return new Promise(done => canvas.toBlob(done, 'image/jpeg', 0.9));
  };
  let changed = false;
  async function tell() {
    const blob = await result().catch(() => null); // pictures from another site cannot be read back
    if (!blob) return;
    if (changed) {
      // The cut picture replaces the chosen file, so a normal form sends it.
      const box = new DataTransfer();
      box.items.add(new File([blob], 'foto.jpg', { type: 'image/jpeg' }));
      file.files = box.files;
    }
    root.dispatchEvent(new CustomEvent('fms:crop', { bubbles: true, detail: { blob } }));
  }

  zoom.addEventListener('input', () => {
    const next = zoom.value;
    zoom.value = zoom.dataset.last ?? 1;
    resize(next);
    zoom.dataset.last = next;
  });
  file.addEventListener('change', () => {
    const picked = file.files[0];
    if (!picked?.type.startsWith('image/')) return;
    const url = URL.createObjectURL(picked);
    image.addEventListener('load', () => URL.revokeObjectURL(url), { once: true });
    changed = true;
    image.src = url;
  });
  const touches = new Map();
  frame.addEventListener('pointerdown', event => {
    frame.setPointerCapture(event.pointerId);
    touches.set(event.pointerId, event);
    root.classList.add('is-held');
  });
  frame.addEventListener('pointermove', event => {
    const old = touches.get(event.pointerId);
    if (!old) return;
    const other = [...touches.values()].find(touch => touch.pointerId !== event.pointerId);
    if (other) {
      // Two fingers pinch.
      const reach = touch => Math.hypot(touch.clientX - other.clientX, touch.clientY - other.clientY);
      const box = frame.getBoundingClientRect();
      resize(zoom.value * (reach(event) / reach(old)), (event.clientX + other.clientX) / 2 - box.left, (event.clientY + other.clientY) / 2 - box.top);
      zoom.dataset.last = zoom.value;
    } else {
      at.x += event.clientX - old.clientX;
      at.y += event.clientY - old.clientY;
      paint();
    }
    touches.set(event.pointerId, event);
  });
  for (const type of ['pointerup', 'pointercancel'])
    frame.addEventListener(type, event => {
      touches.delete(event.pointerId);
      root.classList.toggle('is-held', touches.size > 0);
    });
  frame.addEventListener('wheel', event => {
    event.preventDefault();
    const box = frame.getBoundingClientRect();
    resize(zoom.value * Math.exp(-event.deltaY / 400), event.clientX - box.left, event.clientY - box.top);
    zoom.dataset.last = zoom.value;
  }, { passive: false });
  frame.addEventListener('keydown', event => {
    const move = { ArrowLeft: [12, 0], ArrowRight: [-12, 0], ArrowUp: [0, 12], ArrowDown: [0, -12] }[event.key];
    const grow = { '+': 1.1, '=': 1.1, '-': 1 / 1.1 }[event.key];
    if (!move && !grow) return;
    event.preventDefault();
    if (grow) {
      resize(zoom.value * grow);
      zoom.dataset.last = zoom.value;
    } else {
      at.x += move[0];
      at.y += move[1];
      paint();
    }
  });
  image.addEventListener('load', fit);
  new ResizeObserver(fit).observe(frame);
}
