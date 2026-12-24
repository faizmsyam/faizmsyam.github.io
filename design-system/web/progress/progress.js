for (const box of document.querySelectorAll('.fms-progress')) {
  const ring = box.querySelector('[role="progressbar"]');
  const percent = box.querySelector('b span');
  const note = box.querySelector('p');
  const total = +ring.getAttribute('aria-valuemax');
  let demo;

  // box.update(12) moves the ring to 12 of the total.
  box.update = value => {
    const p = Math.min(1, value / total);
    box.style.setProperty('--p', p);
    box.classList.toggle('is-done', p === 1);
    ring.setAttribute('aria-valuenow', value);
    percent.textContent = Math.round(p * 100);
    note.textContent = p === 1 ? 'Semua selesai' : `${value} dari ${total}`;
  };
  const run = () => {
    clearInterval(demo);
    let value = 0;
    box.update(0);
    demo = setInterval(() => {
      box.update(++value);
      if (value >= total) clearInterval(demo);
    }, 190);
  };
  box.querySelector('button').addEventListener('click', run);
  run();
}
