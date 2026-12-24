for (const root of document.querySelectorAll('.fms-consent')) {
  const key = root.dataset.key || 'fms-consent';
  const options = [...root.querySelectorAll('input')];
  const choices = root.querySelector('fieldset');
  const adjust = root.querySelector('[value="atur"]');
  const save = (root.closest('[lang]')?.lang || 'id').startsWith('en') ? 'Save my choice' : 'Simpan pilihan';
  root.insertAdjacentHTML('afterbegin', '<svg class="fms-consent-cookie" viewBox="0 0 80 80" aria-hidden="true"><circle cx="40" cy="40" r="36"/><path d="M30 28h.01M46 42h.01M28 50h.01M50 24h.01M44 60h.01"/><g><circle cx="73" cy="22" r="15"/><circle cx="60" cy="8" r="10"/></g><g><circle cx="76" cy="54" r="14"/><circle cx="64" cy="69" r="11"/></g></svg>');
  const bites = root.querySelectorAll('.fms-consent-cookie g');
  const chew = () => options.filter(option => !option.disabled).forEach((option, i) => bites[i]?.classList.toggle('is-off', !choices.hidden && !option.checked));

  const finish = () => {
    const detail = Object.fromEntries(options.map(option => [option.name, option.checked]));
    try {
      localStorage.setItem(key, JSON.stringify({ ...detail, at: new Date().toISOString() }));
    } catch {} // storage can be blocked; the answer still counts for this visit
    root.classList.add('is-gone');
    setTimeout(() => (root.hidden = true), 260);
    // Load analytics or ads only after this event, and only when its value is true.
    root.dispatchEvent(new CustomEvent('fms:consent', { bubbles: true, detail }));
  };
  root.addEventListener('click', event => {
    const { value } = event.target.closest('button') ?? {};
    if (value === 'semua' || value === 'tolak') {
      for (const option of options) if (!option.disabled) option.checked = value === 'semua';
      finish();
    }
    if (value === 'atur') {
      choices.hidden = false;
      adjust.value = 'simpan';
      adjust.textContent = save;
      options.find(option => !option.disabled)?.focus();
      chew();
    }
    if (value === 'simpan') finish();
  });
  root.addEventListener('change', chew);

  try {
    const saved = JSON.parse(localStorage.getItem(key));
    if (saved && root.dataset.show !== 'always') {
      root.hidden = true;
      root.dispatchEvent(new CustomEvent('fms:consent', { bubbles: true, detail: saved }));
    }
  } catch {}
}
