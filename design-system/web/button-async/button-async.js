const wait = ms => new Promise(done => setTimeout(done, ms));

for (const button of document.querySelectorAll('.fms-async')) {
  const label = button.querySelector('.fms-async-label');
  const idle = label.textContent;
  let turn = 0;

  button.addEventListener('click', async () => {
    // After a failure the next press counts right away. Only a running or finished job ignores it.
    if (['busy', 'done'].includes(button.dataset.state)) return;
    const mine = ++turn;
    // Demo job. Real one: button.addEventListener('fms:run', e => e.detail.until(fetch(...)))
    let job = wait(1400);
    button.dispatchEvent(new CustomEvent('fms:run', { bubbles: true, detail: { until: promise => (job = promise) } }));
    button.dataset.state = 'busy';
    label.textContent = idle;
    button.setAttribute('aria-busy', 'true');
    try {
      await job;
      button.dataset.state = 'done';
      label.textContent = button.dataset.done;
    } catch {
      button.dataset.state = 'failed';
      label.textContent = button.dataset.failed;
    }
    button.removeAttribute('aria-busy');
    await wait(1800);
    if (mine !== turn) return;
    delete button.dataset.state;
    label.textContent = idle;
  });
}
