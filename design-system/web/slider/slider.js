for (const slider of document.querySelectorAll('.fms-slider')) {
  const input = slider.querySelector('input');
  const bubble = slider.querySelector('output');
  let last = +input.value;
  let rest;

  const update = () => {
    const value = +input.value;
    slider.style.setProperty('--p', (value - input.min) / (input.max - input.min));
    bubble.textContent = `${value.toLocaleString('id-ID')} ${slider.dataset.unit}`;
    input.setAttribute('aria-valuetext', bubble.textContent);
    // The bubble leans against the direction of travel, then swings back.
    const speed = Math.max(-1, Math.min(1, (last - value) / 3));
    slider.style.setProperty('--tilt', `${speed * 26}deg`);
    last = value;
    clearTimeout(rest);
    rest = setTimeout(() => slider.style.setProperty('--tilt', '0deg'), 70);
  };
  input.addEventListener('input', update);
  update();
}
