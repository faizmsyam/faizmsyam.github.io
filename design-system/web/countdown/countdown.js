for (const clock of document.querySelectorAll('.fms-flip')) {
  const end = Date.now() + clock.dataset.seconds * 1000;
  const half = (side, text, flap) => Object.assign(document.createElement('i'), { className: `fms-flip-${side}${flap ? ' is-flap' : ''}`, textContent: text });

  const show = (panel, text) => {
    const old = panel.dataset.value;
    if (old === text) return;
    panel.dataset.value = text;
    if (old === undefined) return panel.replaceChildren(half('top', text), half('low', text));
    const flap = half('low', text, true);
    panel.replaceChildren(half('top', text), half('low', old), half('top', old, true), flap);
    flap.addEventListener('animationend', () => panel.replaceChildren(half('top', text), half('low', text)));
  };
  const tick = () => {
    const left = Math.max(0, Math.round((end - Date.now()) / 1000));
    const parts = { h: Math.floor(left / 3600), m: Math.floor(left / 60) % 60, s: left % 60 };
    for (const [unit, value] of Object.entries(parts)) show(clock.querySelector(`[data-unit="${unit}"] p`), String(value).padStart(2, '0'));
    if (left) return;
    clearInterval(timer);
    clock.classList.add('is-over');
    clock.dispatchEvent(new CustomEvent('fms:end', { bubbles: true }));
  };
  const timer = setInterval(() => (clock.isConnected ? tick() : clearInterval(timer)), 1000);
  tick();
}
