const still = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const box of document.querySelectorAll('.fms-count')) {
  const output = box.querySelector('output');
  const [less, more] = box.querySelectorAll('button');
  const min = +box.dataset.min;
  const max = +box.dataset.max;
  let value = +output.textContent;
  let timer;
  // 1 moves like Global, 0 keeps only the short changes that Corporate uses.
  const lively = () => +getComputedStyle(box).getPropertyValue('--motion') > 0;
  // data-name sends the value along with a normal form.
  const field = Object.assign(document.createElement('input'), { type: 'hidden', name: box.dataset.name ?? '', value });
  if (field.name) box.append(field);
  const limits = () => {
    less.setAttribute('aria-disabled', value === min);
    more.setAttribute('aria-disabled', value === max);
  };
  limits();

  const step = dir => {
    const next = Math.min(max, Math.max(min, value + dir));
    if (next === value) {
      box.classList.remove('is-stuck');
      void box.offsetWidth;
      box.classList.add('is-stuck');
      return clearTimeout(timer);
    }
    value = next;
    const old = output.lastElementChild;
    const digit = Object.assign(document.createElement('b'), { textContent: value });
    output.append(digit);
    const timing = { duration: lively() ? 260 : 130, easing: 'cubic-bezier(.2, .8, .3, 1)', fill: 'both' };
    if (still) old.remove();
    else {
      digit.animate([{ transform: `translateY(${dir * 100}%)` }, { transform: 'none' }], timing);
      old.animate([{ transform: 'none' }, { transform: `translateY(${dir * -100}%)` }], timing).onfinish = () => old.remove();
    }
    field.value = value;
    limits();
    box.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value }));
  };

  for (const button of [less, more]) {
    const dir = +button.dataset.step;
    // Hold to repeat, a little faster every time.
    let held = false;
    const repeat = wait => {
      timer = setTimeout(() => {
        held = true;
        step(dir);
        repeat(Math.max(60, wait * 0.85));
      }, wait);
    };
    button.addEventListener('pointerdown', () => {
      held = false;
      repeat(420);
    });
    for (const type of ['pointerup', 'pointerleave', 'pointercancel']) button.addEventListener(type, () => clearTimeout(timer));
    button.addEventListener('click', () => held || step(dir));
  }
}
