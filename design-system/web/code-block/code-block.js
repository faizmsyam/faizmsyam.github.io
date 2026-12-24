for (const root of document.querySelectorAll('.fms-code')) {
  const code = root.querySelector('code');
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const words = english ? ['Copy', 'Copied'] : ['Salin', 'Tersalin'];
  const lines = code.textContent.replace(/\n$/, '').split('\n');
  const signed = lines.some(line => /^[+-] /.test(line)); // a diff

  /* Three kinds are enough to read by: words of the language, text, and notes. */
  const RULES = /(\/\/.*|#(?!\w{3,8}\b).*|\/\*.*?\*\/|<!--.*?-->)|('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*"|`[^`]*`)|\b(export|import|from|function|return|const|let|var|if|else|for|while|of|in|new|throw|class|extends|async|await|final|void|true|false|null|SELECT|FROM|WHERE|def|public|private|static)\b/g;
  const paint = line => {
    const row = document.createElement('span');
    let at = 0;
    for (const hit of line.matchAll(RULES)) {
      row.append(line.slice(at, hit.index), Object.assign(document.createElement(hit[1] ? 'i' : hit[2] ? 'u' : 'b'), { textContent: hit[0] }));
      at = hit.index + hit[0].length;
    }
    row.append(line.slice(at) || (at ? '' : ' '));
    if (signed && line.startsWith('+ ')) row.className = 'is-plus';
    if (signed && line.startsWith('- ')) row.className = 'is-minus';
    return row;
  };
  code.replaceChildren(...lines.map(paint));
  const pre = root.querySelector('pre');
  pre.setAttribute('role', 'region');
  pre.setAttribute('aria-label', root.querySelector('figcaption').textContent);

  const button = Object.assign(document.createElement('button'), { type: 'button', innerHTML: `<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="8.5" y="8.5" width="11.5" height="11.5" rx="2.5"/><path d="M15.5 5.5V5A1.5 1.5 0 0 0 14 3.5H5.5a2 2 0 0 0-2 2V14A1.5 1.5 0 0 0 5 15.5"/></svg><span>${words[0]}</span>` });
  button.lastChild.setAttribute('aria-live', 'polite');
  root.querySelector('figcaption').append(button);
  let calm;
  button.addEventListener('click', async () => {
    // A diff copies as the finished code: without removed lines and signs.
    await navigator.clipboard.writeText(lines.filter(line => !signed || !line.startsWith('- ')).map(line => (signed ? line.replace(/^\+ /, '  ') : line)).join('\n'));
    button.classList.add('is-copied');
    button.lastChild.textContent = words[1];
    clearTimeout(calm);
    calm = setTimeout(() => {
      button.classList.remove('is-copied');
      button.lastChild.textContent = words[0];
    }, 1600);
  });
}
