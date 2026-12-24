const DAYS = { Sen: 'Senin', Sel: 'Selasa', Rab: 'Rabu', Kam: 'Kamis', Jum: 'Jumat', Sab: 'Sabtu', Min: 'Minggu' };

for (const chart of document.querySelectorAll('.fms-bars')) {
  const plot = chart.querySelector('.fms-bars-plot');
  const readout = chart.querySelector('b');
  const swap = chart.querySelector('figcaption button');
  const labels = plot.dataset.labels.split(',');
  const { prefix = '', unit = 'pesanan' } = plot.dataset; // for money: data-prefix="Rp " data-unit=""
  const write = n => prefix + n.toLocaleString('id-ID');
  const sets = { now: plot.dataset.now.split(',').map(Number), before: plot.dataset.before.split(',').map(Number) };
  const top = Math.max(...sets.now, ...sets.before) * 1.04; // same scale for both weeks
  let set = 'now';
  let picked = sets.now.indexOf(Math.max(...sets.now));

  plot.innerHTML = labels.map((day, i) => `<button type="button" style="--i: ${i}"><i></i><span>${day}</span></button>`).join('');
  const bars = [...plot.children];
  const draw = () => {
    bars.forEach((bar, i) => {
      bar.style.setProperty('--v', sets[set][i] / top);
      bar.setAttribute('aria-pressed', i === picked);
      bar.setAttribute('aria-label', `${labels[i]}, ${write(sets[set][i])} ${unit}`.trim());
    });
    readout.textContent = `${write(sets[set][picked])} di hari ${DAYS[labels[picked]]}`;
  };
  bars.forEach((bar, i) => {
    const pick = () => {
      picked = i;
      draw();
    };
    bar.addEventListener('click', pick);
    bar.addEventListener('pointerenter', event => event.pointerType === 'mouse' && pick());
  });
  swap.addEventListener('click', () => {
    set = set === 'now' ? 'before' : 'now';
    swap.setAttribute('aria-pressed', set === 'before');
    draw();
  });
  draw();
}
