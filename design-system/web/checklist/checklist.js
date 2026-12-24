for (const list of document.querySelectorAll('.fms-check')) {
  const boxes = [...list.querySelectorAll('input')];
  const output = list.querySelector('output');
  const update = () => {
    const done = boxes.filter(box => box.checked).length;
    list.style.setProperty('--p', done / boxes.length);
    output.textContent = done === boxes.length ? 'Selesai' : `${done} dari ${boxes.length}`;
  };
  list.addEventListener('change', update);
  update();
}
