for (const root of document.querySelectorAll('.fms-feed')) {
  const list = root.querySelector('ol');
  const ICON = { ok: 'm5 12.5 4.5 4.5L19 7.5', note: 'M4.5 6.5A2 2 0 0 1 6.500 4.500h11a2 2 0 0 1 2 2v7.500a2 2 0 0 1-2 2H11l-4.500 3.500V16a2 2 0 0 1-2-2z', file: 'M12 19V6M6.500 11.500 12 6l5.500 5.500' };
  const dress = item => item.insertAdjacentHTML('afterbegin', `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${ICON[item.dataset.kind] ?? ICON.note}"/></svg>`);
  [...list.children].forEach(dress);
  const log = Object.assign(document.createElement('div'), { role: 'log' }); // new entries are read out, old ones are not
  list.replaceWith(log);
  log.append(list);

  /* Send new activity here: { who, text, quote, time, kind } */
  root.addEventListener('fms:add', event => {
    const { who, text, quote, time, kind = 'note' } = event.detail;
    const item = Object.assign(document.createElement('li'), { className: 'is-new' });
    const line = document.createElement('p');
    item.dataset.kind = kind;
    line.append(Object.assign(document.createElement('b'), { textContent: who }), ` ${text}`);
    item.append(line);
    if (quote) item.append(Object.assign(document.createElement('blockquote'), { textContent: quote }));
    item.append(Object.assign(document.createElement('time'), { textContent: time }));
    dress(item);
    list.prepend(item);
    item.style.setProperty('--h', item.offsetHeight);
  });
}
