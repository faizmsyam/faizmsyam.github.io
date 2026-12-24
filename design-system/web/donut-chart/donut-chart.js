for (const root of document.querySelectorAll('.fms-donut')) {
  const NS = 'http://www.w3.org/2000/svg';
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const number = new Intl.NumberFormat(english ? 'en' : 'id');
  const percent = new Intl.NumberFormat(english ? 'en' : 'id', { style: 'percent', maximumFractionDigits: 0 });
  const list = root.querySelector('ul');
  const parts = [...list.children].map((li, i) => ({ li, name: li.textContent.trim(), value: +li.dataset.value, color: `var(--c${(i % 5) + 1})` }));
  const total = parts.reduce((sum, part) => sum + part.value, 0);
  const R = 42;
  const ROUND = 2 * Math.PI * R;
  const GAP = 1.6;

  const svg = root.ownerDocument.createElementNS(NS, 'svg');
  svg.setAttribute('viewBox', '0 0 100 100');
  svg.setAttribute('aria-hidden', 'true');
  const ring = Object.assign(document.createElement('div'), { className: 'fms-donut-ring' });
  const middle = Object.assign(document.createElement('div'), { innerHTML: '<b></b><span></span>' });
  const [big, small] = middle.children;
  ring.append(svg, middle);
  list.before(ring);

  let from = 0;
  for (const part of parts) {
    const share = part.value / total;
    const arc = root.ownerDocument.createElementNS(NS, 'circle');
    for (const [key, value] of Object.entries({ cx: 50, cy: 50, r: R, stroke: part.color, transform: 'rotate(-90 50 50)', 'stroke-dasharray': `${Math.max(0.5, share * ROUND - GAP)} ${ROUND}`, 'stroke-dashoffset': -from * ROUND - GAP / 2 })) arc.setAttribute(key, value);
    const button = Object.assign(document.createElement('button'), { type: 'button' });
    const dot = document.createElement('i');
    dot.style.background = part.color;
    button.append(dot, `${part.name} `, Object.assign(document.createElement('b'), { textContent: percent.format(share) }));
    button.setAttribute('aria-label', `${part.name} ${percent.format(share)}, ${number.format(part.value)} ${root.dataset.unit ?? ''}`);
    part.li.replaceChildren(button);
    svg.append(arc);
    Object.assign(part, { arc, button, share, from });
    from += share;
  }
  let kept = null;
  const read = part => {
    root.classList.toggle('is-reading', !!part);
    for (const other of parts) {
      other.arc.classList.toggle('is-on', other === part);
      other.button.classList.toggle('is-on', other === part);
    }
    big.textContent = part ? percent.format(part.share) : number.format(total);
    small.textContent = part ? part.name : root.dataset.unit ?? '';
  };
  for (const part of parts)
    for (const el of [part.arc, part.button]) {
      el.addEventListener('pointerenter', event => event.pointerType === 'mouse' && read(part));
      el.addEventListener('pointerleave', event => event.pointerType === 'mouse' && read(kept));
      // A tap keeps the slice until it is tapped again.
      el.addEventListener('click', () => {
        kept = kept === part ? null : part;
        read(kept);
      });
    }
  list.addEventListener('focusin', event => event.target.matches(':focus-visible') && read(parts.find(part => part.button === event.target)));
  list.addEventListener('focusout', () => read(kept));
  read(null);

  /* Slices sweep in one after another. */
  if (!matchMedia('(prefers-reduced-motion: reduce)').matches) {
    const time = +getComputedStyle(root).getPropertyValue('--motion') > 0 ? 900 : 350;
    for (const part of parts) part.arc.animate([{ strokeDasharray: `0 ${ROUND}` }, { strokeDasharray: part.arc.getAttribute('stroke-dasharray') }], { duration: time * Math.max(0.12, part.share), delay: time * part.from, fill: 'backwards', easing: 'ease-out' });
  }
  new ResizeObserver(() => root.classList.toggle('is-narrow', root.clientWidth < 350)).observe(root);
}
