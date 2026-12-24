/* A QR code from any text up to version 20, after ISO/IEC 18004. Returns rows of true and false. */
const fmsQr = (text, level = 'M') => {
  // Correction words per block, and number of blocks, for versions 1 to 20.
  const [extra, blocks] = { M: [[10, 16, 26, 18, 24, 16, 18, 22, 22, 26, 30, 22, 22, 24, 24, 28, 28, 26, 26, 26], [1, 1, 1, 2, 2, 4, 4, 4, 5, 5, 5, 8, 9, 9, 10, 10, 11, 13, 14, 16]], H: [[17, 28, 22, 16, 22, 28, 26, 26, 24, 28, 24, 28, 22, 24, 24, 30, 28, 28, 26, 28], [1, 1, 2, 4, 4, 4, 5, 6, 8, 8, 11, 11, 16, 16, 18, 16, 19, 21, 25, 25]] }[level];
  const bytes = [...new TextEncoder().encode(text)];
  const room = v => {
    const marks = v > 1 ? Math.floor(v / 7) + 2 : 0;
    return Math.floor(((16 * v + 128) * v + 64 - (marks ? (25 * marks - 10) * marks - 55 : 0) - (v > 6 ? 36 : 0)) / 8);
  };
  const data = v => room(v) - extra[v - 1] * blocks[v - 1];
  let version = 1;
  while (version <= 20 && bytes.length + (version < 10 ? 2 : 3) > data(version)) version++;
  if (version > 20) return null;

  /* Text to words: mode, length, bytes, then padding. */
  let bits = '';
  const add = (value, length) => (bits += value.toString(2).padStart(length, '0'));
  add(4, 4);
  add(bytes.length, version < 10 ? 8 : 16);
  for (const byte of bytes) add(byte, 8);
  bits += '0'.repeat(Math.min(4, data(version) * 8 - bits.length));
  bits += '0'.repeat(-bits.length & 7);
  const words = bits.match(/.{8}/g).map(b => parseInt(b, 2));
  for (let pad = 236; words.length < data(version); pad ^= 253) words.push(pad);

  /* Reed-Solomon over GF(256). */
  const [power, log] = [[], []];
  for (let i = 0, x = 1; i < 255; i++) {
    [power[i], log[x]] = [x, i];
    x = (x << 1) ^ (x > 127 ? 285 : 0);
  }
  const times = (a, b) => (a && b ? power[(log[a] + log[b]) % 255] : 0);
  const count = extra[version - 1];
  let factor = [1];
  for (let i = 0; i < count; i++) factor = [...factor, 0].map((v, j) => v ^ times(factor[j - 1] ?? 0, power[i]));
  const correct = part => {
    const rest = [...part, ...Array(count).fill(0)];
    part.forEach((_, i) => {
      const lead = rest[i];
      factor.forEach((v, j) => (rest[i + j] ^= times(v, lead)));
    });
    return rest.slice(part.length);
  };
  const total = blocks[version - 1];
  const short = total - (room(version) % total);
  const size = Math.floor(room(version) / total) - count;
  let from = 0;
  const parts = Array.from({ length: total }, (_, i) => words.slice(from, (from += size + (i >= short))));
  const checks = parts.map(correct);
  const stream = [];
  for (let i = 0; i <= size; i++) for (const part of parts) if (i in part) stream.push(part[i]);
  for (let i = 0; i < count; i++) for (const check of checks) stream.push(check[i]);

  /* The fixed marks: three eyes, timing lines, small eyes, format and version. */
  const n = version * 4 + 17;
  const grid = Array.from({ length: n }, () => Array(n).fill(false));
  const fixed = Array.from({ length: n }, () => Array(n).fill(false));
  const set = (x, y, on) => {
    if (x < 0 || y < 0 || x >= n || y >= n) return;
    grid[y][x] = !!on;
    fixed[y][x] = true;
  };
  for (let i = 0; i < n; i++) {
    set(6, i, i % 2 === 0);
    set(i, 6, i % 2 === 0);
  }
  for (const [cx, cy] of [[3, 3], [n - 4, 3], [3, n - 4]])
    for (let dy = -4; dy <= 4; dy++)
      for (let dx = -4; dx <= 4; dx++) {
        const far = Math.max(Math.abs(dx), Math.abs(dy));
        set(cx + dx, cy + dy, far !== 2 && far !== 4);
      }
  const eyes = [];
  if (version > 1) {
    const many = Math.floor(version / 7) + 2;
    const step = Math.ceil((version * 4 + 4) / (many * 2 - 2)) * 2;
    for (let at = n - 7; eyes.length < many - 1; at -= step) eyes.unshift(at);
    eyes.unshift(6);
  }
  for (const [i, x] of eyes.entries())
    for (const [j, y] of eyes.entries()) {
      if ((!i && !j) || (!i && j === eyes.length - 1) || (i === eyes.length - 1 && !j)) continue;
      for (let dy = -2; dy <= 2; dy++) for (let dx = -2; dx <= 2; dx++) set(x + dx, y + dy, Math.max(Math.abs(dx), Math.abs(dy)) !== 1);
    }
  const format = mask => {
    const value = ((level === 'H' ? 2 : 0) << 3) | mask;
    let rest = value;
    for (let i = 0; i < 10; i++) rest = (rest << 1) ^ ((rest >>> 9) * 0x537);
    const code = ((value << 10) | rest) ^ 0x5412;
    const bit = i => (code >>> i) & 1;
    for (let i = 0; i < 6; i++) set(8, i, bit(i));
    set(8, 7, bit(6));
    set(8, 8, bit(7));
    set(7, 8, bit(8));
    for (let i = 9; i < 15; i++) set(14 - i, 8, bit(i));
    for (let i = 0; i < 8; i++) set(n - 1 - i, 8, bit(i));
    for (let i = 8; i < 15; i++) set(8, n - 15 + i, bit(i));
    set(8, n - 8, 1);
  };
  format(0);
  if (version > 6) {
    let rest = version;
    for (let i = 0; i < 12; i++) rest = (rest << 1) ^ ((rest >>> 11) * 0x1f25);
    const code = (version << 12) | rest;
    for (let i = 0; i < 18; i++) {
      const [a, b] = [n - 11 + (i % 3), Math.floor(i / 3)];
      set(a, b, (code >>> i) & 1);
      set(b, a, (code >>> i) & 1);
    }
  }

  /* The words, snaking up and down in columns of two. */
  let i = 0;
  for (let right = n - 1; right > 0; right -= 2) {
    if (right === 6) right = 5;
    for (let line = 0; line < n; line++)
      for (const x of [right, right - 1]) {
        const y = ((right + 1) & 2) === 0 ? n - 1 - line : line;
        if (fixed[y][x]) continue;
        grid[y][x] = !!((stream[i >>> 3] >>> (7 - (i & 7))) & 1);
        i++;
      }
  }

  /* Eight masks; keep the one that looks least like a mark. */
  const masks = [(x, y) => (x + y) % 2, (x, y) => y % 2, x => x % 3, (x, y) => (x + y) % 3, (x, y) => (Math.floor(x / 3) + Math.floor(y / 2)) % 2, (x, y) => ((x * y) % 2) + ((x * y) % 3), (x, y) => (((x * y) % 2) + ((x * y) % 3)) % 2, (x, y) => (((x + y) % 2) + ((x * y) % 3)) % 2];
  const flip = mask => grid.forEach((row, y) => row.forEach((on, x) => !fixed[y][x] && (grid[y][x] = on !== !masks[mask](x, y))));
  const score = () => {
    let points = 0;
    const lines = [...grid, ...grid.map((_, x) => grid.map(row => row[x]))].map(row => row.map(Number).join(''));
    for (const line of lines) {
      for (const run of line.match(/0{5,}|1{5,}/g) ?? []) points += run.length - 2;
      for (let at = 0; at < n - 10; at++) if (/^(00001011101|10111010000)/.test(line.slice(at, at + 11))) points += 40;
    }
    for (let y = 1; y < n; y++) for (let x = 1; x < n; x++) if (grid[y][x] === grid[y - 1][x] && grid[y][x] === grid[y][x - 1] && grid[y][x] === grid[y - 1][x - 1]) points += 3;
    const dark = grid.flat().filter(Boolean).length / (n * n);
    return points + Math.floor(Math.abs(dark * 20 - 10)) * 10;
  };
  let best = [Infinity, 0];
  for (let mask = 0; mask < 8; mask++) {
    format(mask);
    flip(mask);
    const points = score();
    if (points < best[0]) best = [points, mask];
    flip(mask);
  }
  format(best[1]);
  flip(best[1]);
  return grid;
};

for (const root of document.querySelectorAll('.fms-qr')) {
  const [paper, input, button] = ['output', 'input', 'button'].map(tag => root.querySelector(tag));
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const round = +getComputedStyle(root).getPropertyValue('--motion') > 0;
  let cells = [];

  const draw = () => {
    const text = input?.value || root.dataset.text || '';
    const grid = text && fmsQr(text, root.dataset.level);
    root.classList.toggle('is-long', !!text && !grid);
    if (!grid) return;
    const n = grid.length;
    paper.setAttribute('role', 'img');
    paper.setAttribute('aria-label', english ? `QR code for ${text}` : `Kode QR untuk ${text}`);
    if (cells.length !== n * n) {
      // The three eyes are drawn whole; every other square is its own piece.
      const eye = (x, y) => (x < 7 && y < 7) || (x > n - 8 && y < 7) || (x < 7 && y > n - 8);
      const corner = (x, y) => (round ? `<path d="M${x + 2.2} ${y}h2.6a2.2 2.2 0 0 1 2.2 2.2v2.6a2.2 2.2 0 0 1-2.2 2.2h-2.6a2.2 2.2 0 0 1-2.2-2.2v-2.6a2.2 2.2 0 0 1 2.2-2.2zm.3 1a1.5 1.5 0 0 0-1.5 1.5v2a1.5 1.5 0 0 0 1.5 1.5h2a1.5 1.5 0 0 0 1.5-1.5v-2a1.5 1.5 0 0 0-1.5-1.5z" fill-rule="evenodd"/><path d="M${x + 3} ${y + 2}h1a1 1 0 0 1 1 1v1a1 1 0 0 1-1 1h-1a1 1 0 0 1-1-1v-1a1 1 0 0 1 1-1z"/>` : `<path d="M${x} ${y}h7v7h-7zm1 1v5h5v-5zm1 1h3v3h-3z" fill-rule="evenodd"/>`);
      const [side, rx] = round ? [0.94, 0.32] : [1.02, 0];
      const shift = (1 - side) / 2;
      paper.innerHTML = `<svg viewBox="0 0 ${n} ${n}" xmlns="http://www.w3.org/2000/svg">${corner(0, 0)}${corner(n - 7, 0)}${corner(0, n - 7)}${grid.flatMap((row, y) => row.map((_, x) => (eye(x, y) ? '' : `<rect class="is-off" x="${(x + shift).toFixed(2)}" y="${(y + shift).toFixed(2)}" width="${side}" height="${side}" rx="${rx}" style="--d: ${Math.round(Math.hypot(x - n / 2, y - n / 2))}"/>`))).join('')}</svg>`;
      const squares = [...paper.querySelectorAll('rect')];
      cells = grid.flatMap((row, y) => row.map((_, x) => (eye(x, y) ? null : squares.shift())));
      void paper.offsetWidth;
    }
    grid.flat().forEach((on, i) => cells[i]?.classList.toggle('is-off', !on));
  };
  input?.addEventListener('input', draw);
  button?.addEventListener('click', () => {
    const copy = paper.firstElementChild.cloneNode(true);
    for (const cell of copy.querySelectorAll('rect')) {
      if (cell.classList.contains('is-off')) cell.remove();
      else for (const name of ['class', 'style']) cell.removeAttribute(name);
    }
    const n = copy.viewBox.baseVal.width || Math.sqrt(cells.length);
    copy.setAttribute('viewBox', `-4 -4 ${n + 8} ${n + 8}`); // the quiet edge a scanner needs
    copy.insertAdjacentHTML('afterbegin', `<path fill="#fff" d="M-4-4h${n + 8}v${n + 8}h-${n + 8}z"/>`);
    copy.setAttribute('fill', '#1b1408');
    const link = document.createElement('a');
    link.href = URL.createObjectURL(new Blob([new XMLSerializer().serializeToString(copy)], { type: 'image/svg+xml' }));
    link.download = `${root.dataset.file || 'qr'}.svg`;
    link.click();
    setTimeout(() => URL.revokeObjectURL(link.href), 1000);
  });
  draw();
}
