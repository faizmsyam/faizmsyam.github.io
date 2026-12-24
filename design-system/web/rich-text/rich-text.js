for (const root of document.querySelectorAll('.fms-editor')) {
  const value = root.querySelector('textarea');
  const label = root.querySelector('label');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const names = english ? ['Bold', 'Italic', 'Heading', 'Bulleted list', 'Numbered list', 'Quote', 'Link', 'Undo', 'Redo', 'Apply'] : ['Tebal', 'Miring', 'Judul', 'Daftar titik', 'Daftar angka', 'Kutipan', 'Tautan', 'Urungkan', 'Ulangi', 'Terapkan'];
  const TOOLS = [
    ['bold', 'M7 5h6a3.5 3.5 0 0 1 0 7H7zM7 12h7a3.5 3.5 0 0 1 0 7H7z', 'b'],
    ['italic', 'M10 5h7M7 19h7M14 5l-4 14', 'i'],
    ['heading', 'M6 5v14M18 5v14M6 12h12'],
    null,
    ['insertUnorderedList', 'M9.5 6H20M9.5 12H20M9.5 18H20M4.5 6h.01M4.5 12h.01M4.5 18h.01'],
    ['insertOrderedList', 'M10 6h10M10 12h10M10 18h10M4 4.5l1.5-.7V9M4 14.6c.4-1.4 2.6-1.2 2.6.2 0 1-2.6 2-2.6 3.4h2.7'],
    ['quote', 'M10 7H5.5v5H10zM10 12c0 3-1.5 4.5-4 5M19 7h-4.5v5H19zM19 12c0 3-1.5 4.5-4 5'],
    ['link', 'M10 14a4 4 0 0 0 5.7 0l2.8-2.8a4 4 0 0 0-5.7-5.7l-1.3 1.3M14 10a4 4 0 0 0-5.7 0l-2.8 2.8a4 4 0 0 0 5.7 5.7l1.3-1.3'],
    null,
    ['undo', 'M8 5 4 9l4 4M4 9h10a5.5 5.5 0 0 1 0 11h-3'],
    ['redo', 'm16 5 4 4-4 4M20 9H10a5.5 5.5 0 0 0 0 11h3'],
  ];
  // Only these tags survive; everything else is unwrapped.
  const ALLOWED = 'P,BR,STRONG,EM,H3,UL,OL,LI,BLOCKQUOTE,A'.split(',');
  const RENAME = { B: 'strong', I: 'em', DIV: 'p', H1: 'h3', H2: 'h3', H4: 'h3' };

  const clean = html => {
    const page = new DOMParser().parseFromString(html, 'text/html').body;
    for (const bad of page.querySelectorAll('script, style, meta, link, iframe, object')) bad.remove();
    for (let el of [...page.querySelectorAll('*')].reverse()) {
      if (RENAME[el.tagName]) {
        const fresh = page.ownerDocument.createElement(RENAME[el.tagName]);
        fresh.append(...el.childNodes);
        if (el.getAttribute('href')) fresh.setAttribute('href', el.getAttribute('href'));
        el.replaceWith(fresh);
        el = fresh;
      }
      const href = el.tagName === 'A' && /^(https?:|mailto:|tel:|\/|#)/i.test(el.getAttribute('href') ?? '') ? el.getAttribute('href') : null;
      for (const { name } of [...el.attributes]) el.removeAttribute(name);
      if (href) el.setAttribute('href', href);
      if (!ALLOWED.includes(el.tagName) || (el.tagName === 'A' && !href)) el.replaceWith(...el.childNodes);
    }
    return page.innerHTML.trim();
  };

  const make = (tag, props, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const page = make('div', { className: 'fms-editor-page', contentEditable: true, role: 'textbox', ariaMultiLine: true, innerHTML: clean(value.value) });
  page.dataset.placeholder = value.placeholder;
  const bar = make('div', { className: 'fms-editor-bar', role: 'toolbar', ariaLabel: label?.textContent });
  let n = 0;
  for (const tool of TOOLS) {
    if (!tool) {
      bar.append(document.createElement('i'));
      continue;
    }
    const button = make('button', { type: 'button', ariaLabel: names[n], title: names[n], tabIndex: n++ ? -1 : 0, innerHTML: `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${tool[1]}"/></svg>` });
    button.dataset.tool = tool[0];
    bar.append(button);
  }
  const address = make('input', { type: 'url', placeholder: 'https://', ariaLabel: names[6] });
  const link = make('div', { className: 'fms-editor-link', hidden: true }, address, make('button', { type: 'button', textContent: names[9] }));
  const box = make('div', { className: 'fms-editor-box' }, bar, link, page);
  value.hidden = true;
  value.after(box);
  if (label) {
    label.id ||= `${value.id}-label`;
    label.removeAttribute('for');
    label.addEventListener('click', () => page.focus());
    page.setAttribute('aria-labelledby', label.id);
  }

  const doc = root.ownerDocument;
  const select = () => root.getRootNode().getSelection?.() ?? doc.getSelection();
  const around = tag => {
    let node = select()?.anchorNode;
    while (node && node !== page) {
      if (node.nodeName === tag) return node;
      node = node.parentNode;
    }
    return null;
  };
  const state = { bold: () => doc.queryCommandState('bold'), italic: () => doc.queryCommandState('italic'), heading: () => !!around('H3'), insertUnorderedList: () => !!around('UL'), insertOrderedList: () => !!around('OL'), quote: () => !!around('BLOCKQUOTE'), link: () => !!around('A') };
  const paint = () => {
    for (const button of bar.querySelectorAll('button')) if (state[button.dataset.tool]) button.setAttribute('aria-pressed', state[button.dataset.tool]());
  };
  const save = () => {
    if (!page.textContent.trim() && !page.querySelector('li')) page.replaceChildren();
    value.value = clean(page.innerHTML);
    paint();
    root.dispatchEvent(new CustomEvent('fms:change', { bubbles: true, detail: value.value }));
  };
  let spot = null; // the selection to come back to after typing a link
  const run = name => {
    page.focus();
    // execCommand is deprecated on paper, but every browser still ships it and it keeps undo working.
    if (name === 'heading') doc.execCommand('formatBlock', false, around('H3') ? 'p' : 'h3');
    else if (name === 'quote') doc.execCommand('formatBlock', false, around('BLOCKQUOTE') ? 'p' : 'blockquote');
    else if (name === 'link') {
      const now = around('A');
      if (now) {
        const range = doc.createRange();
        range.selectNodeContents(now);
        select().removeAllRanges();
        select().addRange(range);
        doc.execCommand('unlink');
      } else {
        spot = select().rangeCount ? select().getRangeAt(0).cloneRange() : null;
        link.hidden = false;
        return address.focus();
      }
    } else {
      doc.execCommand(name);
      if (select().isCollapsed) return paint(); // nothing changed yet, the next letters will
    }
    save();
  };
  const apply = () => {
    const text = address.value.trim();
    link.hidden = true;
    address.value = '';
    page.focus();
    if (spot) {
      select().removeAllRanges();
      select().addRange(spot);
    }
    if (!text) return;
    const href = /^(https?:|mailto:|tel:)/i.test(text) ? text : `https://${text}`;
    if (select().isCollapsed) doc.execCommand('insertText', false, text);
    if (select().isCollapsed) select().modify?.('extend', 'backward', 'word');
    doc.execCommand('createLink', false, href);
    save();
  };

  bar.addEventListener('pointerdown', event => event.preventDefault()); // the selection stays in the text
  bar.addEventListener('click', event => {
    const name = event.target.closest('button')?.dataset.tool;
    if (name) run(name);
  });
  bar.addEventListener('keydown', event => {
    const step = { ArrowRight: 1, ArrowLeft: -1 }[event.key];
    if (!step) return;
    event.preventDefault();
    const buttons = [...bar.querySelectorAll('button')];
    const next = buttons[(buttons.indexOf(event.target) + step + buttons.length) % buttons.length];
    for (const button of buttons) button.tabIndex = button === next ? 0 : -1;
    next.focus();
  });
  link.lastElementChild.addEventListener('click', apply);
  address.addEventListener('keydown', event => {
    if (event.key === 'Enter') {
      event.preventDefault();
      apply();
    }
    if (event.key === 'Escape') {
      event.stopPropagation();
      address.value = '';
      apply();
    }
  });
  page.addEventListener('input', save);
  const keys = { b: 'bold', i: 'italic', k: 'link' };
  page.addEventListener('keydown', event => {
    const name = (event.ctrlKey || event.metaKey) && !event.altKey && keys[event.key.toLowerCase()];
    if (!name) return;
    event.preventDefault();
    run(name);
  });
  page.addEventListener('paste', event => {
    event.preventDefault();
    const html = event.clipboardData.getData('text/html');
    if (html) doc.execCommand('insertHTML', false, clean(html));
    else doc.execCommand('insertText', false, event.clipboardData.getData('text'));
  });
  for (const type of ['keyup', 'pointerup', 'focus']) page.addEventListener(type, paint);
  doc.execCommand('defaultParagraphSeparator', false, 'p');
  value.value = clean(value.value);
}
