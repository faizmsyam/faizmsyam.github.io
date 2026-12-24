for (const root of document.querySelectorAll('.fms-dash')) {
  const english = (root.closest('[lang]')?.lang || 'id').startsWith('en');
  const tongue = english ? 'en' : 'id';
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  /* Sample numbers. Send your own with a fms:data event: the same three keys, or only the one that changed. */
  let data = {
    hari: {
      omzet: [1284000, 12], pesanan: [42, 6], nota: [30571, 4], proses: [8, -11],
      labels: ['07.00', '09.00', '11.00', '13.00', '15.00', '17.00'],
      now: [42, 88, 61, 74, 196, 312, 248, 97, 52, 40, 48, 26],
      before: [38, 70, 66, 80, 150, 262, 230, 110, 60, 44, 36, 30],
      times: ['07.00', '08.00', '09.00', '10.00', '11.00', '12.00', '13.00', '14.00', '15.00', '16.00', '17.00', '18.00'],
      top: [['Kartu nama', 17], ['Stiker label', 11], ['Brosur lipat', 9], ['Amplop', 8]],
    },
    minggu: {
      omzet: [9640000, 7], pesanan: [318, 5], nota: [30314, 2], proses: [9, 3],
      labels: ['Sen', 'Rab', 'Jum', 'Min'],
      now: [1180, 1024, 1296, 1284, 1610, 1870, 1376],
      before: [1090, 1130, 1160, 1210, 1420, 1690, 1310],
      times: ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'],
      top: [['Kartu nama', 121], ['Amplop', 104], ['Stiker label', 73], ['Kaos polos', 41]],
    },
    bulan: {
      omzet: [38920000, -3], pesanan: [1297, -1], nota: [30007, -2], proses: [9, -5],
      labels: ['Minggu 1', 'Minggu 2', 'Minggu 3', 'Minggu 4'],
      now: [9310, 10240, 9730, 9640],
      before: [10020, 9980, 10110, 10030],
      times: ['Minggu 1', 'Minggu 2', 'Minggu 3', 'Minggu 4'],
      top: [['Kartu nama', 486], ['Amplop', 431], ['Brosur lipat', 298], ['Stiker label', 277]],
    },
  };
  const number = value => Math.round(value).toLocaleString(tongue);
  const money = value => `${english ? 'IDR' : 'Rp'}\u00a0${number(value)}`;
  const write = { omzet: money, pesanan: number, nota: money, proses: value => `${number(value)} ${english ? 'min' : 'menit'}` };
  const against = english ? { hari: 'yesterday', minggu: 'last week', bulan: 'last month' } : { hari: 'kemarin', minggu: 'minggu lalu', bulan: 'bulan lalu' };
  root.querySelector('header p').textContent = new Date().toLocaleDateString(tongue, { weekday: 'long', day: 'numeric', month: 'long' });

  const figure = root.querySelector('figure');
  figure.innerHTML = '<svg viewBox="0 0 100 100" preserveAspectRatio="none" role="img"><path class="is-area"/><path class="is-before"/><path/></svg><i></i><output></output>';
  const [svg, line, tip] = figure.children;
  const [area, old, curve] = svg.children;
  const steps = 132;
  /* Many points between the numbers: a smooth curve that never rises above or dips below them. */
  const spread = list => {
    const rise = list.slice(1).map((v, i) => v - list[i]);
    const lean = list.map((_, i) => {
      const [a, b] = [rise[i - 1] ?? rise[i], rise[i] ?? rise[i - 1]];
      return a * b > 0 ? (2 * a * b) / (a + b) : 0;
    });
    return Array.from({ length: steps + 1 }, (_, n) => {
      const at = (n / steps) * (list.length - 1);
      const i = Math.min(list.length - 2, Math.floor(at));
      const t = at - i;
      const [t2, t3] = [t * t, t * t * t];
      return (2 * t3 - 3 * t2 + 1) * list[i] + (t3 - 2 * t2 + t) * lean[i] + (3 * t2 - 2 * t3) * list[i + 1] + (t3 - t2) * lean[i + 1];
    });
  };
  const draw = (path, list, top, close) => path.setAttribute('d', `${list.map((v, i) => `${i ? 'L' : 'M'}${((i / steps) * 100).toFixed(2)} ${(97 - (v / top) * 88).toFixed(2)}`).join('')}${close ? 'V100H0Z' : ''}`);

  let range = '';
  let shown = null;
  let frame = 0;
  const show = next => {
    range = next;
    const d = data[next];
    for (const cell of root.querySelectorAll('.fms-dash-figures li')) {
      const [, change] = d[cell.dataset.key];
      const small = cell.querySelector('small');
      const up = change > 0;
      const good = cell.dataset.good === 'down' ? !up : up;
      small.textContent = english ? `${up ? 'Up' : 'Down'} ${Math.abs(change)}% on ${against[next]}` : `${up ? 'Naik' : 'Turun'} ${Math.abs(change)}% dari ${against[next]}`;
      small.className = good ? 'is-good' : 'is-bad';
    }
    const most = Math.max(...d.top.map(([, n]) => n));
    const list = root.querySelector('ol');
    d.top.forEach(([name, n], i) => {
      const row = list.children[i] ?? list.appendChild(document.createElement('li'));
      row.replaceChildren(name, Object.assign(document.createElement('b'), { textContent: number(n) }));
      row.style.setProperty('--share', n / most);
    });
    while (list.children.length > d.top.length) list.lastChild.remove();
    for (const label of figure.querySelectorAll('span')) label.remove();
    d.labels.forEach((text, i) => {
      const label = Object.assign(document.createElement('span'), { textContent: text });
      const at = d.times.findIndex(time => time.startsWith(text));
      const share = (at < 0 ? i / (d.labels.length - 1) : at / (d.times.length - 1)) * 100;
      label.style.left = `${share}%`;
      label.style.translate = `${-share}%`; // the first starts at the edge, the last ends at it
      tip.before(label);
    });
    const peak = d.now.indexOf(Math.max(...d.now));
    svg.setAttribute('aria-label', english ? `Busiest: ${d.times[peak]}, ${money(d.now[peak] * 1000)}` : `Paling ramai: ${d.times[peak]}, ${money(d.now[peak] * 1000)}`);

    /* Numbers count on and both curves bend together. */
    const top = Math.max(...d.now, ...d.before);
    const goal = { now: spread(d.now.map(v => v / top)), before: spread(d.before.map(v => v / top)), ...Object.fromEntries(Object.keys(write).map(key => [key, d[key][0]])) };
    const from = shown ?? { ...goal, now: goal.now.map(() => 0), before: goal.before };
    const start = performance.now();
    cancelAnimationFrame(frame);
    const tick = time => {
      const t = calm.matches ? 1 : Math.min(1, Math.max(0, (time - start) / 520));
      const ease = 1 - (1 - t) ** 3;
      const mix = (a, b) => a + (b - a) * ease;
      shown = { now: goal.now.map((v, i) => mix(from.now[i], v)), before: goal.before.map((v, i) => mix(from.before[i], v)) };
      for (const key in write) {
        shown[key] = mix(from[key], goal[key]);
        root.querySelector(`[data-key="${key}"] b`).textContent = write[key](shown[key]);
      }
      draw(curve, shown.now, 1);
      draw(area, shown.now, 1, true);
      draw(old, shown.before, 1);
      if (t < 1) frame = requestAnimationFrame(tick);
    };
    tick(start);
    root.dispatchEvent(new CustomEvent('fms:range', { bubbles: true, detail: next }));
  };

  figure.addEventListener('pointermove', event => {
    const d = data[range];
    const box = svg.getBoundingClientRect();
    const i = Math.round(Math.min(1, Math.max(0, (event.clientX - box.left) / box.width)) * (d.now.length - 1));
    const x = (i / (d.now.length - 1)) * box.width;
    tip.textContent = `${d.times[i]}, ${money(d.now[i] * 1000)}`;
    line.style.transform = `translateX(${x}px)`;
    line.style.setProperty('--dot', `${((97 - (d.now[i] / Math.max(...d.now, ...d.before)) * 88) / 100) * box.height}px`);
    tip.style.transform = `translateX(${Math.min(box.width - tip.offsetWidth, Math.max(0, x - tip.offsetWidth / 2))}px)`;
    figure.classList.add('is-on');
  });
  figure.addEventListener('pointerleave', () => figure.classList.remove('is-on'));
  root.addEventListener('change', event => event.target.matches('header input') && show(event.target.value));
  root.addEventListener('fms:data', ({ detail }) => {
    data = { ...data, ...detail };
    show(range);
  });
  show(root.querySelector('header input:checked').value);
}
