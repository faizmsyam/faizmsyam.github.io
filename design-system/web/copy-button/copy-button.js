for (const box of document.querySelectorAll('.fms-copy')) {
  const button = box.querySelector('button');
  const label = button.querySelector('span');
  let timer;

  button.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(box.querySelector('code').textContent);
    } catch {
      return; // clipboard blocked: keep the idle state so nobody is misled
    }
    button.classList.add('is-done');
    label.textContent = label.dataset.done;
    clearTimeout(timer);
    timer = setTimeout(() => {
      button.classList.remove('is-done');
      label.textContent = label.dataset.idle;
    }, 1800);
  });
}
