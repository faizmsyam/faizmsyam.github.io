for (const search of document.querySelectorAll('.fms-search')) {
  const [opener, closer] = search.querySelectorAll('button');
  const input = search.querySelector('input');
  const items = [...search.querySelectorAll('li')].map(el => ({ el, text: el.textContent }));
  const none = Object.assign(document.createElement('p'), { className: 'fms-search-none', hidden: true });
  search.append(none);
  let active = -1;

  const shown = () => items.filter(item => !item.el.hidden);
  const mark = index => {
    active = index;
    shown().forEach((item, i) => item.el.setAttribute('aria-selected', i === index));
  };
  const filter = () => {
    const query = input.value.trim().toLowerCase();
    let n = 0;
    for (const { el, text } of items) {
      const at = text.toLowerCase().indexOf(query);
      el.hidden = at < 0;
      if (at < 0) continue;
      el.style.setProperty('--n', n++);
      const line = document.createElement('span');
      const hit = Object.assign(document.createElement('mark'), { textContent: text.slice(at, at + query.length) });
      line.append(text.slice(0, at), ...(query ? [hit] : []), text.slice(at + query.length));
      el.replaceChildren(line);
    }
    none.hidden = n > 0;
    none.textContent = `Tidak ada "${input.value}". Coba kata lain.`;
    mark(-1);
  };
  const toggle = open => {
    search.classList.toggle('is-open', open);
    for (const el of [opener, input]) el.setAttribute('aria-expanded', open);
    input.tabIndex = closer.tabIndex = open ? 0 : -1;
    if (open) {
      filter();
      input.focus();
    } else {
      input.value = '';
      none.hidden = true;
      opener.focus();
    }
  };
  const pick = text => {
    input.value = text;
    filter();
    search.dispatchEvent(new CustomEvent('fms:pick', { bubbles: true, detail: text }));
  };

  opener.addEventListener('click', () => toggle(true));
  input.addEventListener('focus', () => search.classList.contains('is-open') || toggle(true)); // the clean style shows the field right away
  closer.addEventListener('click', () => toggle(false));
  input.addEventListener('input', filter);
  input.addEventListener('keydown', event => {
    const list = shown();
    if (event.key === 'Escape') toggle(false);
    if (event.key === 'Enter' && list[active]) pick(list[active].text);
    const dir = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (!dir || !list.length) return;
    event.preventDefault();
    mark((active + dir + list.length) % list.length);
  });
  for (const { el, text } of items) el.addEventListener('click', () => pick(text));
}
