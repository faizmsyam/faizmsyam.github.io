for (const root of document.querySelectorAll('.fms-chat')) {
  const list = root.querySelector('ol');
  const form = root.querySelector('form');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const box = Object.assign(document.createElement('div'), { className: 'fms-chat-log', role: 'log', tabIndex: 0, ariaLabel: root.querySelector('header b').textContent });
  list.replaceWith(box);
  box.append(list);

  const who = item => ('mine' in item.dataset ? '' : item.dataset.name);
  /* Messages from one person stand together: name on the first, time on the last. */
  const group = () => {
    const items = [...list.children];
    items.forEach((item, i) => {
      item.classList.toggle('is-first', !items[i - 1] || who(items[i - 1]) !== who(item));
      item.classList.toggle('is-last', !items[i + 1] || who(items[i + 1]) !== who(item));
    });
  };
  const add = ({ text, name, mine, time }) => {
    const near = box.scrollHeight - box.scrollTop - box.clientHeight < 80;
    const item = Object.assign(document.createElement('li'), { className: 'is-new' });
    if (mine) item.dataset.mine = '';
    else item.dataset.name = name;
    const now = new Intl.DateTimeFormat(english ? 'en' : 'id', { hour: '2-digit', minute: '2-digit', hour12: false }).format(new Date());
    item.append(Object.assign(document.createElement('p'), { textContent: text }), Object.assign(document.createElement('time'), { textContent: time ?? now }));
    list.append(item);
    group();
    // Someone reading older messages is not pulled down.
    if (near || mine) box.scrollTo({ top: box.scrollHeight, behavior: matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth' });
  };
  const typing = name => {
    list.querySelector('.is-typing')?.remove();
    if (!name) return group();
    const item = Object.assign(document.createElement('li'), { className: 'is-typing is-new', innerHTML: '<p><i></i><i></i><i></i></p>', ariaLabel: `${name} ${english ? 'is typing' : 'sedang mengetik'}` });
    item.dataset.name = name;
    list.append(item);
    group();
    box.scrollTop = box.scrollHeight;
  };

  form.addEventListener('submit', event => {
    event.preventDefault();
    const input = form.querySelector('input');
    const text = input.value.trim();
    input.focus();
    if (!text) return;
    input.value = '';
    add({ text, mine: true });
    root.dispatchEvent(new CustomEvent('fms:send', { bubbles: true, detail: text }));
  });
  /* From your server: dispatch fms:message { text, name, time } or fms:typing with a name. */
  root.addEventListener('fms:message', event => {
    typing();
    add(event.detail);
  });
  root.addEventListener('fms:typing', event => typing(event.detail));

  if ('demo' in root.dataset)
    root.addEventListener('fms:send', () => {
      setTimeout(() => typing('Sinta'), 700);
      setTimeout(() => {
        typing();
        add({ text: english ? 'Got it, thank you.' : 'Oke, terima kasih.', name: 'Sinta' });
      }, 2300);
    });
  group();
  box.scrollTop = box.scrollHeight;
}
