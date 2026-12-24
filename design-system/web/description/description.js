for (const root of document.querySelectorAll('.fms-desc')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  for (const value of root.querySelectorAll('[data-copy]')) {
    const text = value.textContent.trim();
    const label = value.previousElementSibling.textContent;
    const button = Object.assign(document.createElement('button'), { type: 'button', ariaLabel: `${english ? 'Copy' : 'Salin'} ${label}`, innerHTML: '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="8.5" y="8.5" width="11.5" height="11.5" rx="2.5"/><path d="M15.5 5.5V5A1.5 1.5 0 0 0 14 3.5H5.5a2 2 0 0 0-2 2V14A1.5 1.5 0 0 0 5 15.5"/></svg><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5"/></svg>' });
    value.append(button);
    let calm;
    button.addEventListener('click', async () => {
      await navigator.clipboard.writeText(text);
      button.classList.add('is-copied');
      button.ariaLabel = english ? 'Copied' : 'Tersalin';
      clearTimeout(calm);
      calm = setTimeout(() => {
        button.classList.remove('is-copied');
        button.ariaLabel = `${english ? 'Copy' : 'Salin'} ${label}`;
      }, 1600);
    });
  }
}
