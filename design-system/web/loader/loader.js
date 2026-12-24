// Five by five dots that spell F, M, S. One string per letter, row by row.
const LETTERS = ['11111 10000 11110 10000 10000', '10001 11011 10101 10001 10001', '01111 10000 01110 00001 11110'].map(rows => rows.replace(/ /g, ''));

for (const box of document.querySelectorAll('.fms-load-dots')) {
  for (let i = 0; i < 25; i++) {
    const dot = document.createElement('i');
    box.append(dot);
    const size = letter => ({ transform: `scale(${letter[i] === '1' ? 1 : 0.28})` });
    // Hold each letter, then travel to the next one.
    const frames = LETTERS.flatMap((letter, n) => [
      { ...size(letter), offset: n / 3 },
      { ...size(letter), offset: n / 3 + 0.2, easing: 'cubic-bezier(.5, 0, .2, 1)' },
    ]);
    dot.animate([...frames, { ...size(LETTERS[0]), offset: 1 }], { duration: 3300, iterations: Infinity, delay: ((i % 5) + Math.floor(i / 5)) * 24 });
  }
}
