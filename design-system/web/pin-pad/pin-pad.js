for (const root of document.querySelectorAll('.fms-pinpad')) {
  const length = +(root.dataset.length ?? 6);
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english
    ? { of: n => `${n} of ${length} digits`, wrong: 'Wrong PIN. Try again.', right: 'Correct', busy: 'Checking', back: 'Delete' }
    : { of: n => `${n} dari ${length} angka`, wrong: 'PIN salah. Coba lagi.', right: 'Benar', busy: 'Memeriksa', back: 'Hapus' };
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  root.insertAdjacentHTML('beforeend', `<div class="fms-pinpad-dots" aria-hidden="true">${Array.from({ length }, (_, n) => `<i style="--n: ${n}"></i>`).join('')}</div><small role="status"></small><div class="fms-pinpad-keys">${[1, 2, 3, 4, 5, 6, 7, 8, 9, 0].map(n => `<button type="button">${n}</button>`).join('')}<button type="button" data-back aria-label="${words.back}"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M8.5 5.5H20v13H8.5L3.5 12zM11.5 9.5l5 5m0-5-5 5"/></svg></button></div>`);
  const [dots, status, keys] = [...root.children].slice(-3);
  let value = '';
  let locked = false;

  const paint = () => {
    [...dots.children].forEach((dot, i) => dot.classList.toggle('is-on', i < value.length));
    status.textContent = value ? words.of(value.length) : '';
  };
  const reset = () => {
    value = '';
    locked = false;
    root.classList.remove('is-right', 'is-busy');
    paint();
  };
  const finish = async () => {
    locked = true;
    // Call until(promise) with true or false. Without it every full PIN counts as right.
    let answer = true;
    root.dispatchEvent(new CustomEvent('fms:pin', { bubbles: true, detail: { value, until: promise => (answer = promise), reset } }));
    if (answer !== true && answer !== false) {
      root.classList.add('is-busy');
      status.textContent = words.busy;
    }
    const right = await Promise.resolve(answer).catch(() => false);
    root.classList.remove('is-busy');
    root.classList.add(right ? 'is-right' : 'is-wrong');
    status.textContent = right ? words.right : words.wrong;
    if (right) return;
    setTimeout(() => {
      root.classList.remove('is-wrong');
      reset();
      root.classList.add('is-again');
      status.textContent = words.wrong; // stays until the next digit
    }, 650);
  };
  const press = (digit, key) => {
    if (locked || value.length >= length) return;
    root.classList.remove('is-again');
    value += digit;
    const dot = dots.children[value.length - 1];
    const done = value.length === length;
    if (done) locked = true;
    const land = () => {
      paint();
      if (done) finish();
    };
    const lively = !calm.matches && +getComputedStyle(root).getPropertyValue('--motion') > 0;
    if (!lively || !key) return land();
    const [home, from, to] = [root, key, dot].map(e => e.getBoundingClientRect());
    const fly = Object.assign(document.createElement('span'), { className: 'fms-pinpad-fly' });
    root.append(fly);
    const at = box => `translate(${box.left + box.width / 2 - home.left - 9}px, ${box.top + box.height / 2 - home.top - 9}px)`;
    fly.animate([{ transform: `${at(from)} scale(.6)` }, { transform: `${at(to)} scale(1)` }], { duration: 170, easing: 'cubic-bezier(.3, .1, .4, 1)' }).finished.finally(() => {
      fly.remove();
      land();
    });
  };
  const back = () => {
    if (locked) return;
    value = value.slice(0, -1);
    paint();
  };

  keys.addEventListener('click', event => {
    const key = event.target.closest('button');
    if (!key) return;
    if ('back' in key.dataset) back();
    else press(key.textContent, key);
  });
  // A real keyboard works too, once anything in the pad has focus.
  root.tabIndex = -1;
  root.addEventListener('keydown', event => {
    if (/^\d$/.test(event.key)) {
      const key = keys.children[(+event.key + 9) % 10];
      key.classList.add('is-down');
      setTimeout(() => key.classList.remove('is-down'), 110);
      press(event.key, key);
    }
    if (event.key === 'Backspace') back();
  });
}
