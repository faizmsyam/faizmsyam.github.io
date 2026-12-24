const money = new Intl.NumberFormat('id-ID');
const steady = matchMedia('(prefers-reduced-motion: reduce)').matches;

for (const stat of document.querySelectorAll('.fms-stat')) {
  const values = stat.dataset.values.split(',').map(Number); // thousands of rupiah
  const labels = stat.dataset.labels.split(',');
  const title = stat.querySelector('h3');
  const value = stat.querySelector('.fms-stat-value');
  const chart = stat.querySelector('.fms-stat-line');
  const dot = chart.querySelector('circle');
  const total = values.reduce((sum, n) => sum + n, 0);
  const name = title.textContent;
  let points = [];

  const write = n => (value.textContent = `Rp ${money.format(Math.round(n) * 1000)}`);
  const point = i => (dot.style.transform = `translate(${points[i][0]}px, ${points[i][1]}px)`);
  const draw = () => {
    const w = chart.clientWidth;
    const low = Math.min(...values) * 0.8;
    const high = Math.max(...values);
    points = values.map((n, i) => [(i / (values.length - 1)) * (w - 40) + 20, 84 - ((n - low) / (high - low)) * 68]);
    const line = points.map((p, i) => {
      if (!i) return `M${p}`;
      const mid = (points[i - 1][0] + p[0]) / 2;
      return `C${mid} ${points[i - 1][1]} ${mid} ${p[1]} ${p}`;
    }).join('');
    chart.querySelector('.fms-stat-stroke').setAttribute('d', line);
    chart.querySelector('.fms-stat-area').setAttribute('d', `${line}L${w} ${points.at(-1)[1]}V100H0V${points[0][1]}L${points[0]}`);
    point(values.length - 1);
  };

  // Point at the line to read one day; leave to see the total again.
  stat.addEventListener('pointermove', event => {
    const x = event.clientX - chart.getBoundingClientRect().left;
    const i = points.reduce((best, p, n) => (Math.abs(p[0] - x) < Math.abs(points[best][0] - x) ? n : best), 0);
    point(i);
    write(values[i]);
    title.textContent = labels[i];
  });
  stat.addEventListener('pointerleave', () => {
    point(values.length - 1);
    write(total);
    title.textContent = name;
  });

  if (steady || !+getComputedStyle(stat).getPropertyValue('--motion')) write(total);
  else {
    const start = performance.now();
    const tick = now => {
      const t = Math.min(1, (now - start) / 1100);
      if (title.textContent === name) write(total * (1 - (1 - t) ** 4));
      if (t < 1) requestAnimationFrame(tick);
    };
    requestAnimationFrame(tick);
  }
  new ResizeObserver(draw).observe(chart);
}
