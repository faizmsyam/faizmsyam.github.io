for (const root of document.querySelectorAll('.fms-result')) {
  const gear = (cx, cy, r, n) => `<g data-gear="${n}">${Array.from({ length: 8 }, (_, i) => `<path class="is-thin" d="M${cx} ${cy - r}v-9" transform="rotate(${i * 45} ${cx} ${cy})"/>`).join('')}<circle cx="${cx}" cy="${cy}" r="${r}"/><circle class="is-fill" cx="${cx}" cy="${cy}" r="${r - 17}"/></g>`;
  const ART = {
    404: '<path d="M62 14 22 78h62M66 52v54"/><ellipse class="is-white" cx="150" cy="60" rx="38" ry="46"/><g data-eye><circle class="is-fill" cx="150" cy="60" r="21"/><circle class="is-ink" cx="150" cy="60" r="9.5"/></g><ellipse data-lid class="is-ink" cx="150" cy="60" rx="38" ry="46"/><path d="m256 14-40 64h62M260 52v54"/>',
    500: `<path d="M84 14H36l-4 42c8-7 18-8 26-8 16 0 28 12 28 28s-13 30-30 30c-12 0-22-5-28-14"/>${gear(150, 60, 35, 1)}${gear(244, 60, 35, 2)}`,
    offline: '<g data-plug="1"><path d="M8 60h44"/><path class="is-white" d="M52 32h30a28 28 0 0 1 0 56H52z"/><path d="M110 46h16M110 74h16"/></g><g data-plug="2"><path d="M292 60h-44"/><path class="is-white" d="M248 32h-36a28 28 0 0 0 0 56h36z"/></g><path data-spark class="is-thin is-tone" d="M150 6v14M150 100v14M120 14l7 11M180 14l-7 11"/>',
    sukses: '<circle data-disc class="is-fill" cx="150" cy="60" r="52"/><circle data-draw="1" pathLength="1" cx="150" cy="60" r="52"/><path data-draw="2" pathLength="1" d="m127 62 16 16 31-33"/>',
  };
  const kind = ART[root.dataset.kind] ? root.dataset.kind : '404';
  root.insertAdjacentHTML('afterbegin', `<svg class="fms-result-art" viewBox="0 0 300 120" aria-hidden="true">${ART[kind]}</svg>`);
  const art = root.firstElementChild;

  if (kind === '404') {
    addEventListener('pointermove', event => {
      if (!art.isConnected || !+getComputedStyle(root).getPropertyValue('--motion')) return;
      const box = art.getBoundingClientRect();
      const [x, y] = [event.clientX - box.left - box.width / 2, event.clientY - box.top - box.height / 2];
      const far = Math.min(1, Math.hypot(x, y) / 160) / (Math.hypot(x, y) || 1);
      art.querySelector('[data-eye]').style.cssText = `--ex: ${x * far * 13}px; --ey: ${y * far * 19}px`;
    });
    art.addEventListener('click', () => art.classList.add('is-blink'));
    art.addEventListener('animationend', () => art.classList.remove('is-blink'));
  }
  if (kind === 'offline') {
    const check = () => {
      root.classList.toggle('is-online', navigator.onLine);
      if (navigator.onLine) root.dispatchEvent(new CustomEvent('fms:online', { bubbles: true }));
    };
    addEventListener('online', check);
    addEventListener('offline', check);
  }
}
