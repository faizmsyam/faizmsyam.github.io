for (const root of document.querySelectorAll('.fms-nps')) {
  const field = root.querySelector('fieldset');
  const [note, send] = [root.querySelector(':scope > label'), root.querySelector('[type="submit"]')];
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const row = Object.assign(document.createElement('div'), { className: 'fms-nps-row' });
  const name = field.dataset.name ?? 'nilai';
  row.innerHTML = `<div class="fms-nps-face" aria-hidden="true"><svg viewBox="0 0 60 60"><circle cx="30" cy="30" r="28"/><g><circle cx="21" cy="25" r="3.6"/><circle cx="39" cy="25" r="3.6"/></g><path/></svg></div>${Array.from({ length: 11 }, (_, n) => `<label><input type="radio" name="${name}" value="${n}">${n}</label>`).join('')}`;
  field.querySelector('legend').after(row);
  const face = row.firstElementChild;
  const mouth = face.querySelector('path');
  if (note) note.hidden = true;
  send.hidden = true;

  /* From a frown to a grin: the ends of the mouth and its middle trade places. */
  let mood = 5;
  let frame = 0;
  const draw = () => {
    const t = mood / 10;
    mouth.setAttribute('d', `M${(20 - t * 3).toFixed(1)} ${(44 - t * 7).toFixed(1)}Q30 ${(32 + t * 23).toFixed(1)} ${(40 + t * 3).toFixed(1)} ${(44 - t * 7).toFixed(1)}`);
  };
  const feel = value => {
    face.style.transform = `translateX(${value * 100}%)`;
    face.style.setProperty('--turn', (value - 5) * 2);
    cancelAnimationFrame(frame);
    let before = performance.now();
    const ease = now => {
      // Counted in sixtieths of a second, so a 120 Hz screen moves at the same pace.
      mood += (value - mood) * (1 - 0.8 ** (Math.max(0, now - before) * 0.06));
      before = now;
      if (Math.abs(value - mood) < 0.03) mood = value;
      draw();
      if (mood !== value) frame = requestAnimationFrame(ease);
    };
    frame = requestAnimationFrame(ease);
  };
  const chosen = () => row.querySelector(':checked')?.value;
  const rest = () => feel(+(chosen() ?? 5));
  row.addEventListener('pointermove', event => {
    const hit = event.target.closest('label')?.querySelector('input');
    if (hit && event.pointerType === 'mouse') feel(+hit.value);
  });
  row.addEventListener('pointerleave', rest);
  row.addEventListener('change', () => {
    rest();
    send.hidden = false;
    if (!note) return;
    note.hidden = false;
    const ask = note.querySelector('span');
    const value = +chosen();
    ask.textContent = ask.dataset[value < 7 ? 'low' : value < 9 ? 'mid' : 'high'];
  });
  root.addEventListener('submit', event => {
    event.preventDefault();
    if (chosen() === undefined) return;
    const go = root.dispatchEvent(new CustomEvent('fms:submit', { bubbles: true, cancelable: true, detail: { value: +chosen(), note: note?.querySelector('textarea').value.trim() ?? '' } }));
    if (!go) return; // cancelled: the page shows its own thanks
    const thanks = Object.assign(document.createElement('strong'), { tabIndex: -1, textContent: root.dataset.thanks || (english ? 'Thank you. Your answer is in.' : 'Terima kasih. Jawabanmu sudah masuk.') });
    field.disabled = true;
    note?.remove();
    send.replaceWith(thanks);
    thanks.focus();
  });
  feel(5);
}
