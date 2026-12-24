const rupiah = new Intl.NumberFormat('id-ID');

for (const field of document.querySelectorAll('.fms-rupiah')) {
  const input = field.querySelector('input');
  const box = field.querySelector('.fms-rupiah-box');
  const MAX = 999999999;
  // data-name sends the plain number (50000) along with a normal form, not the dotted text.
  const hidden = Object.assign(document.createElement('input'), { type: 'hidden', name: field.dataset.name ?? '' });
  if (hidden.name) field.append(hidden);

  const read = () => +input.value.replace(/\D/g, '').slice(0, 9);
  const write = value => {
    // Keep the caret next to the same digit while the dots move around it.
    const tail = input.value.slice(input.selectionEnd ?? input.value.length).replace(/\D/g, '').length;
    input.value = value ? rupiah.format(value) : '';
    let caret = input.value.length;
    for (let seen = 0; caret > 0 && seen < tail; caret--) if (/\d/.test(input.value[caret - 1])) seen++;
    if (input.matches(':focus')) input.setSelectionRange(caret, caret);
    hidden.value = value || '';
    field.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value }));
  };
  const bump = () => {
    input.classList.remove('is-bumped');
    void input.offsetWidth;
    input.classList.add('is-bumped');
  };

  hidden.value = read() || '';
  input.addEventListener('input', () => write(read()));
  field.addEventListener('click', event => {
    const chip = event.target.closest('button');
    if (!chip) return;
    const { add, set } = chip.dataset;
    write(Math.min(MAX, add ? read() + +add : +set));
    bump();
    if (!add) return;
    const fly = Object.assign(document.createElement('span'), { className: 'fms-rupiah-fly', textContent: `+${rupiah.format(+add)}` });
    fly.setAttribute('aria-hidden', 'true');
    fly.addEventListener('animationend', () => fly.remove());
    box.append(fly);
  });
}
