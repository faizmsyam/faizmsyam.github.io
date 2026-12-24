for (const form of document.querySelectorAll('.fms-wizard')) {
  const steps = [...form.querySelectorAll('fieldset')];
  const english = (form.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? { back: 'Back', next: 'Continue', send: 'Save', sent: 'Saved', left: 'Fill this in first.' } : { back: 'Kembali', next: 'Lanjut', send: 'Simpan', sent: 'Tersimpan', left: 'Isi bagian ini dulu.' };
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const trail = make('ol', {}, ...steps.map(step => make('li', {}, make('button', { type: 'button', textContent: step.querySelector('legend').textContent }))));
  const view = make('div', { className: 'fms-wizard-view' });
  const back = make('button', { type: 'button', textContent: words.back });
  const next = make('button', { type: 'submit' });
  form.append(trail, view, make('nav', {}, back, next));
  view.append(...steps);
  let at = 0;
  let reached = 0; // how far the trail may jump

  const inputs = step => [...step.querySelectorAll('input, select, textarea')];
  const check = field => {
    const bad = !field.validity.valid;
    field.setAttribute('aria-invalid', bad);
    field.parentElement.querySelector('small')?.remove();
    if (bad) field.after(make('small', { textContent: field.dataset.error || words.left, role: 'alert' }));
    return !bad;
  };
  const review = step => {
    step.querySelector('dl')?.remove();
    step.append(make('dl', {}, ...steps.filter(other => other !== step).flatMap(inputs).map(field => make('div', {}, make('dt', { textContent: form.querySelector(`label[for="${field.id}"]`)?.textContent ?? field.name }), make('dd', { textContent: field.value || '\u2013' })))));
  };
  const show = (to, first) => {
    const dir = Math.sign(to - at);
    const from = view.offsetHeight;
    if ('review' in steps[to].dataset) review(steps[to]);
    steps.forEach((step, i) => (step.hidden = i !== to));
    at = to;
    reached = Math.max(reached, to);
    [...trail.children].forEach((li, i) => {
      const button = li.firstElementChild;
      button.style.setProperty('--done', i < at ? 1 : i === at ? 0.5 : 0);
      button.disabled = i > reached;
      if (i === at) button.setAttribute('aria-current', 'step');
      else button.removeAttribute('aria-current');
    });
    back.hidden = !at;
    next.textContent = at === steps.length - 1 ? words.send : words.next;
    if (first) return;
    if (!still) {
      const far = +getComputedStyle(form).getPropertyValue('--motion') > 0 ? 60 : 16;
      view.style.height = `${from}px`;
      void view.offsetHeight;
      view.style.height = `${steps[at].offsetHeight}px`;
      view.addEventListener('transitionend', () => (view.style.height = ''), { once: true });
      steps[at].animate([{ transform: `translateX(${dir * far}px)`, opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 320, easing: 'cubic-bezier(.2, .8, .3, 1)' });
    }
    (inputs(steps[at])[0] ?? next).focus({ preventScroll: true });
  };

  form.addEventListener('submit', event => {
    event.preventDefault();
    const wrong = inputs(steps[at]).filter(field => !check(field));
    if (wrong.length) return wrong[0].focus();
    if (at < steps.length - 1) return show(at + 1);
    form.classList.add('is-sent');
    next.textContent = words.sent;
    form.dispatchEvent(new CustomEvent('fms:send', { bubbles: true, detail: { data: new FormData(form), reset: () => form.classList.remove('is-sent') } }));
  });
  form.addEventListener('input', event => event.target.getAttribute('aria-invalid') === 'true' && check(event.target));
  back.addEventListener('click', () => show(at - 1));
  trail.addEventListener('click', event => {
    const i = [...trail.children].indexOf(event.target.closest('li'));
    if (i >= 0 && i !== at) show(i);
  });
  show(0, true);
}
