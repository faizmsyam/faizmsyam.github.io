'use strict';

/**
 * Every document on the site, drawn with canvas.
 *
 * One drawing serves three places: the sheets on the desk (as a WebGL texture), the folders (as a
 * plain canvas) and the game (with random names and numbers). Coordinates are in the document's
 * own units; the caller sets the scale.
 */
const Papers = (() => {
  const INK = '#15161c';
  const PEN = '#2340b4';
  const STAMP = '#4b2aa6';
  const ROSE = '#a01c4b';

  const SIZE = {
    invitation: [360, 504],
    letter: [360, 504],
    form: [360, 504],
    receipt: [252, 504],
    notebook: [560, 350],
    flyer: [330, 440],
    result: [252, 290],
  };

  const FONTS = [
    '700 20px Bonum',
    '400 12px Bonum',
    'italic 700 40px Bonum',
    '400 12px Gantari',
    '700 12px Gantari',
    '400 20px "Nanum Pen"',
    '400 12px "Share Tech Mono"',
  ];

  const MONTHS = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
  const DAYS = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
  const ROMAN = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII'];

  const rupiah = (amount) => amount.toLocaleString('id-ID').replace(/,/g, '.');
  const longDate = (date) => `${DAYS[date.getDay()]}, ${date.getDate()} ${MONTHS[date.getMonth()]} ${date.getFullYear()}`;
  const two = (number) => String(number).padStart(2, '0');

  /** First Saturday at least six weeks away: the invitation never expires. */
  function weddingDay(today = new Date()) {
    const day = new Date(today.getFullYear(), today.getMonth(), today.getDate() + 42, 10);
    day.setDate(day.getDate() + ((6 - day.getDay() + 7) % 7));
    return day;
  }

  // ---------------------------------------------------------------- helpers

  function text(g, content, x, y, font, color = INK, align = 'left') {
    g.font = font;
    g.fillStyle = color;
    g.textAlign = align;
    g.textBaseline = 'alphabetic';
    g.fillText(content, x, y);
  }

  function line(g, x1, y1, x2, y2, width = 1, color = INK) {
    g.lineWidth = width;
    g.strokeStyle = color;
    g.beginPath();
    g.moveTo(x1, y1);
    g.lineTo(x2, y2);
    g.stroke();
  }

  function wrap(g, content, x, y, width, leading, font, color) {
    g.font = font;
    let row = '';
    for (const word of content.split(' ')) {
      const next = row ? `${row} ${word}` : word;
      if (g.measureText(next).width > width && row) {
        text(g, row, x, y, font, color);
        row = word;
        y += leading;
      } else {
        row = next;
      }
    }
    text(g, row, x, y, font, color);
    return y + leading;
  }

  function handwriting(g, content, x, y, size, color = PEN, tilt = -0.012) {
    g.save();
    g.translate(x, y);
    g.rotate(tilt);
    text(g, content, 0, 0, `400 ${size}px "Nanum Pen"`, color);
    g.restore();
  }

  function check(g, x, y, size = 12, color = PEN) {
    g.save();
    g.translate(x, y);
    g.strokeStyle = color;
    g.lineWidth = 1.7;
    g.lineCap = g.lineJoin = 'round';
    g.beginPath();
    g.moveTo(0, size * 0.5);
    g.quadraticCurveTo(size * 0.25, size * 0.7, size * 0.36, size);
    g.quadraticCurveTo(size * 0.6, size * 0.2, size * 1.25, -size * 0.35);
    g.stroke();
    g.restore();
  }

  function stock(g, width, height, color, seed) {
    g.fillStyle = color;
    g.fillRect(0, 0, width, height);
    const random = seeded(seed);
    g.lineWidth = 0.35;
    for (let i = 0; i < 90; i++) {
      const x = random() * width;
      const y = random() * height;
      const a = random() * Math.PI;
      const l = 2 + random() * 5;
      g.strokeStyle = random() > 0.5 ? 'rgb(90 100 130 / .10)' : 'rgb(255 255 255 / .5)';
      g.beginPath();
      g.moveTo(x, y);
      g.lineTo(x + Math.cos(a) * l, y + Math.sin(a) * l);
      g.stroke();
    }
  }

  function paw(g, x, y, r, color) {
    g.fillStyle = color;
    g.beginPath();
    g.moveTo(x, y - r * 0.12);
    g.bezierCurveTo(x + r * 0.55, y - r * 0.12, x + r * 0.95, y + r * 0.52, x + r * 0.62, y + r * 0.8);
    g.bezierCurveTo(x + r * 0.4, y + r * 0.98, x + r * 0.22, y + r * 0.76, x, y + r * 0.76);
    g.bezierCurveTo(x - r * 0.22, y + r * 0.76, x - r * 0.4, y + r * 0.98, x - r * 0.62, y + r * 0.8);
    g.bezierCurveTo(x - r * 0.95, y + r * 0.52, x - r * 0.55, y - r * 0.12, x, y - r * 0.12);
    g.fill();
    for (const [dx, dy, tilt] of [[-0.82, -0.08, -0.5], [-0.32, -0.62, -0.18], [0.32, -0.62, 0.18], [0.82, -0.08, 0.5]]) {
      g.beginPath();
      g.ellipse(x + dx * r, y + dy * r, r * 0.21, r * 0.31, tilt, 0, 7);
      g.fill();
    }
  }

  function around(g, content, radius, from, font, color, inward = false) {
    g.font = font;
    g.fillStyle = color;
    g.textAlign = 'center';
    g.textBaseline = 'middle';
    const gap = 0.034; // radians between letters
    const total = [...content].reduce((sum, letter) => sum + g.measureText(letter).width / radius + gap, 0);
    let angle = from - (inward ? -1 : 1) * (total / 2);
    for (const letter of content) {
      const share = g.measureText(letter).width / radius + gap;
      angle += ((inward ? -1 : 1) * share) / 2;
      g.save();
      g.rotate(angle);
      g.translate(0, inward ? radius : -radius);
      g.fillText(letter, 0, 0);
      g.restore();
      angle += ((inward ? -1 : 1) * share) / 2;
    }
  }

  let stampCache = null;
  /** Rubber stamp with uneven ink. Drawn once, then reused. */
  function stampImage() {
    if (stampCache) return stampCache;
    const size = 320;
    const canvas = document.createElement('canvas');
    canvas.width = canvas.height = size;
    const g = canvas.getContext('2d');
    g.translate(size / 2, size / 2);
    g.scale(3.3, 3.3);
    g.strokeStyle = STAMP;
    for (const [r, w] of [[44, 2.3], [40.4, 0.9], [26.5, 1.2]]) {
      g.lineWidth = w;
      g.beginPath();
      g.arc(0, 0, r, 0, 7);
      g.stroke();
    }
    around(g, 'KANTOR KUCING', 33.4, 0, '700 9.6px Gantari', STAMP);
    around(g, 'KOMPLEK MELATI', 33.4, 0, '700 9.2px Gantari', STAMP, true);
    paw(g, -33.4, 0.4, 3, STAMP);
    paw(g, 33.4, 0.4, 3, STAMP);
    paw(g, 0, -1, 15, STAMP);
    g.setTransform(1, 0, 0, 1, 0, 0);
    g.globalCompositeOperation = 'destination-out';
    const random = seeded(77);
    for (let i = 0; i < 1500; i++) {
      const x = random() * size;
      const y = random() * size;
      g.fillStyle = `rgb(0 0 0 / ${0.15 + random() * 0.5})`;
      g.beginPath();
      g.arc(x, y, 0.4 + random() ** 3 * 2.6, 0, 7);
      g.fill();
    }
    const fade = g.createLinearGradient(size * 0.15, size * 0.1, size * 0.9, size);
    fade.addColorStop(0, 'rgb(0 0 0 / .42)');
    fade.addColorStop(0.45, 'rgb(0 0 0 / .05)');
    fade.addColorStop(1, 'rgb(0 0 0 / .22)');
    g.fillStyle = fade;
    g.fillRect(0, 0, size, size);
    stampCache = canvas;
    return canvas;
  }

  function stamp(g, x, y, radius, tilt, strength = 1) {
    g.save();
    g.globalCompositeOperation = 'multiply';
    g.globalAlpha = 0.92 * strength;
    g.translate(x, y);
    g.rotate(tilt);
    g.drawImage(stampImage(), -radius, -radius, radius * 2, radius * 2);
    g.restore();
  }

  // ---------------------------------------------------------------- invitation

  function sprig(g, x, y, angle, size, flip) {
    g.save();
    g.translate(x, y);
    g.rotate(angle);
    g.scale(size, size * flip);
    g.strokeStyle = ROSE;
    g.fillStyle = ROSE;
    g.lineWidth = 0.9 / size;
    g.lineCap = 'round';
    g.beginPath();
    g.moveTo(0, 0);
    g.quadraticCurveTo(24, -14, 56, -8);
    g.stroke();
    for (const [lx, ly, a, s] of [[14, -7, -1.15, 1], [22, -10, 0.5, 0.95], [31, -11.5, -0.95, 0.85], [40, -11, 0.45, 0.75], [48, -9.5, -0.7, 0.62], [57, -8, 0.05, 0.6]]) {
      g.save();
      g.translate(lx, ly);
      g.rotate(a);
      g.beginPath();
      g.moveTo(0, 0);
      g.quadraticCurveTo(7 * s, -5.5 * s, 15 * s, 0);
      g.quadraticCurveTo(7 * s, 4.5 * s, 0, 0);
      g.fill();
      g.restore();
    }
    g.restore();
  }

  function flower(g, x, y, r, turn = 0) {
    g.save();
    g.translate(x, y);
    g.rotate(turn);
    for (let i = 0; i < 5; i++) {
      g.rotate((Math.PI * 2) / 5);
      g.beginPath();
      g.moveTo(0, 0);
      g.bezierCurveTo(-r * 0.75, -r * 0.45, -r * 0.5, -r * 1.12, 0, -r * 0.94);
      g.bezierCurveTo(r * 0.5, -r * 1.12, r * 0.75, -r * 0.45, 0, 0);
      g.fillStyle = '#fff8f7';
      g.fill();
      g.lineWidth = 0.9;
      g.strokeStyle = ROSE;
      g.stroke();
      line(g, 0, -r * 0.28, 0, -r * 0.55, 0.7, ROSE);
    }
    g.fillStyle = ROSE;
    g.beginPath();
    g.arc(0, 0, r * 0.17, 0, 7);
    g.fill();
    g.restore();
  }

  /** Two cats seen from behind, tails meeting in a heart. */
  function couple(g, x, y, scale) {
    g.save();
    g.translate(x, y);
    g.scale(scale, scale);
    const body = new Path2D(
      'M-20 0C-27-12-24-34-12-44C-17-49-18-57-16-63L-17-77C-17-79-15-80-13.6-78.6L-6.6-71.4C-2.4-72.8 2.4-72.8 6.6-71.4L13.6-78.6C15-80 17-79 17-77L16-63C18-57 17-49 12-44C24-34 27-12 20 0Z',
    );
    g.lineJoin = 'round';
    for (const side of [-1, 1]) {
      g.save();
      g.translate(side * 45, 0);
      if (side < 0) {
        g.fillStyle = ROSE;
        g.fill(body);
      } else {
        g.lineWidth = 1.7;
        g.strokeStyle = ROSE;
        g.stroke(body);
        g.lineWidth = 1.1;
        for (const dy of [-58, -30, -22, -14]) {
          const w = dy < -50 ? 5 : 10;
          g.beginPath();
          g.moveTo(-w, dy);
          g.quadraticCurveTo(0, dy + 3.5, w, dy);
          g.stroke();
        }
      }
      g.restore();
      g.lineCap = 'round';
      const tail = new Path2D(side < 0 ? 'M-36-4C-20 1-8-4 0-14C-22-26-26-46-13-52C-6-55-1-50 0-44' : 'M36-4C20 1 8-4 0-14C22-26 26-46 13-52C6-55 1-50 0-44');
      g.lineWidth = 6.4;
      g.strokeStyle = ROSE;
      g.stroke(tail);
      if (side > 0) {
        g.lineWidth = 3.4;
        g.strokeStyle = '#fff8f7';
        g.stroke(tail);
      }
    }
    line(g, -84, 1.2, 84, 1.2, 1.2, ROSE);
    g.restore();
  }

  function invitation(g, { first = 'Mochi', second = 'Kopi', date = weddingDay(), hour = '10.00', place = 'Halaman belakang, Tangerang', reply = '' } = {}) {
    const [w, h] = SIZE.invitation;
    stock(g, w, h, '#fff8f7', 5);
    for (const [inset, width] of [[18, 1.5], [24, 0.6]]) {
      g.lineWidth = width;
      g.strokeStyle = ROSE;
      g.beginPath();
      g.moveTo(inset, h - inset);
      g.lineTo(inset, 172);
      g.bezierCurveTo(inset, 70, 92, inset + 16, w / 2, inset);
      g.bezierCurveTo(w - 92, inset + 16, w - inset, 70, w - inset, 172);
      g.lineTo(w - inset, h - inset);
      g.closePath();
      g.stroke();
    }
    couple(g, w / 2, 160, 1.04);
    text(g, 'Undangan pernikahan', w / 2, 196, 'italic 700 13.5px Bonum', ROSE, 'center');
    text(g, first, w / 2, 250, `italic 700 ${first.length > 7 ? 42 : 52}px Bonum`, ROSE, 'center');
    text(g, '&', w / 2, 279, 'italic 700 24px Bonum', ROSE, 'center');
    text(g, second, w / 2, 324, `italic 700 ${second.length > 7 ? 42 : 52}px Bonum`, ROSE, 'center');
    text(g, longDate(date), w / 2, 362, '700 13px Bonum', INK, 'center');
    text(g, `pukul ${hour} sampai ikan habis`, w / 2, 380, '400 12px Bonum', INK, 'center');
    text(g, place, w / 2, 397, '400 12px Bonum', INK, 'center');

    sprig(g, 62, 462, -0.35, 0.78, 1);
    sprig(g, w - 62, 462, Math.PI + 0.35, 0.78, -1);
    sprig(g, 40, 446, -1.2, 0.78, 1);
    sprig(g, w - 40, 446, Math.PI + 1.2, 0.78, -1);
    flower(g, 45, 462, 16, 0.2);
    flower(g, w - 45, 462, 16, -0.2);

    for (const [x, label, value] of [[108, 'Hadir', 'hadir'], [188, 'Berhalangan', 'berhalangan']]) {
      g.lineWidth = 1;
      g.strokeStyle = ROSE;
      g.strokeRect(x, 422, 12, 12);
      text(g, label, x + 18, 432.4, '400 11.5px Bonum', INK);
      if (reply === value) check(g, x + 1, 420, 13);
    }
  }

  // ---------------------------------------------------------------- letter

  function letter(g, {
    from = 'Mochi',
    to = 'Kepala Dapur',
    subject = 'Permohonan tambahan ikan',
    body = 'Sehubungan dengan mangkuk yang kosong sejak pukul 05.00, bersama ini kami mengajukan permohonan tambahan ikan sebanyak 1 (satu) ekor.',
    title = 'Kepala Urusan Perut',
    number = 27,
    date = new Date(),
    stamped = 0,
  } = {}) {
    const [w, h] = SIZE.letter;
    stock(g, w, h, '#fdfdff', 11);
    g.lineWidth = 1.4;
    g.strokeStyle = INK;
    g.beginPath();
    g.arc(58, 52, 19, 0, 7);
    g.stroke();
    paw(g, 58, 51, 10.5, INK);
    text(g, 'KANTOR KUCING', 203, 43, '700 15.5px Bonum', INK, 'center');
    text(g, 'KOMPLEK MELATI', 203, 59, '700 13px Bonum', INK, 'center');
    text(g, 'Jalan Sofa Nomor 9, Ruang Tengah', 203, 73, '400 9px Bonum', INK, 'center');
    line(g, 34, 84, w - 34, 84, 2.4);
    line(g, 34, 87.6, w - 34, 87.6, 0.7);

    text(g, 'NOTA DINAS', w / 2, 112, '700 14px Bonum', INK, 'center');
    line(g, w / 2 - 47, 115.4, w / 2 + 47, 115.4, 1);
    text(g, `Nomor: ${two(number)}/MEONG/${ROMAN[date.getMonth()]}/${date.getFullYear()}`, w / 2, 129, '400 10px Bonum', INK, 'center');

    [['Kepada', to], ['Dari', from], ['Perihal', subject]].forEach(([label, value], i) => {
      const y = 158 + i * 18;
      text(g, label, 36, y, '400 11.5px Bonum');
      text(g, ':', 92, y, '400 11.5px Bonum');
      text(g, value, 102, y, i === 2 ? '700 11.5px Bonum' : '400 11.5px Bonum');
    });
    line(g, 34, 206, w - 34, 206, 0.7);

    let y = wrap(g, body, 36, 230, w - 72, 17.5, '400 11.5px Bonum');
    y = wrap(g, 'Demikian disampaikan. Atas perhatian dan kerja samanya, kami ucapkan meong.', 36, y + 8, w - 72, 17.5, '400 11.5px Bonum');

    const left = 202;
    text(g, `${title},`, left, 394, '400 11.5px Bonum');
    g.save();
    g.translate(left + 4, 432);
    g.rotate(-0.08);
    text(g, from, 0, 0, '400 40px "Nanum Pen"', PEN);
    g.strokeStyle = PEN;
    g.lineWidth = 1.2;
    g.lineCap = 'round';
    g.beginPath();
    g.moveTo(-6, 8);
    g.bezierCurveTo(30, 3, 62, 2, 92, -4);
    g.bezierCurveTo(70, 6, 52, 8, 40, 14);
    g.stroke();
    g.restore();
    text(g, from, left, 464, '700 11.5px Bonum');
    if (stamped) stamp(g, 176, 424, 50, -0.24, stamped);
  }

  // ---------------------------------------------------------------- family form

  function boxes(g, content, x, y, count, size = 15.6) {
    for (let i = 0; i < count; i++) {
      g.lineWidth = 0.7;
      g.strokeStyle = '#4a5163';
      g.strokeRect(x + i * size, y, size, 18.5);
      const letter = content[i];
      if (letter && letter !== ' ') text(g, letter, x + (i + 0.5) * size, y + 15.4, '400 20px "Nanum Pen"', PEN, 'center');
    }
  }

  function form(g, {
    name = 'MOCHI',
    place = 'TANGERANG',
    born = '05082021',
    family = [['Mochi', 'Kepala keluarga'], ['Kopi', 'Istri'], ['Klepon', 'Anak']],
    coat = 0,
    queue = 27,
    done = 0,
  } = {}) {
    const [w, h] = SIZE.form;
    stock(g, w, h, '#fcfdff', 19);
    text(g, 'Formulir M-1', 28, 38, '400 9.5px Gantari', '#4a5163');
    text(g, 'Kartu Keluarga', 28, 62, '700 20px Gantari');
    text(g, 'untuk warga berkaki empat', 28, 78, '400 11px Gantari');

    g.fillStyle = '#fff';
    g.fillRect(252, 24, 82, 104);
    g.save();
    g.beginPath();
    g.rect(255, 27, 76, 98);
    g.clip();
    g.fillStyle = '#c8232c';
    g.fillRect(255, 27, 76, 98);
    Mochi.portrait(g, 293, 86, 1.72);
    g.restore();
    g.lineWidth = 0.6;
    g.strokeStyle = 'rgb(20 25 40 / .35)';
    g.strokeRect(252, 24, 82, 104);

    const label = (content, y) => text(g, content, 28, y, '400 9.5px Gantari', '#333a4a');
    label('Nama lengkap', 102);
    boxes(g, name.toUpperCase(), 28, 107, 13);
    label('Tempat lahir', 145);
    boxes(g, place.toUpperCase(), 28, 150, 13);
    label('Tanggal lahir', 145 + 43);
    boxes(g, born.slice(0, 2), 28, 193, 2);
    boxes(g, born.slice(2, 4), 66, 193, 2);
    boxes(g, born.slice(4), 104, 193, 4);

    label('Warna bulu', 231);
    ['Oranye belang', 'Hitam', 'Tuksedo'].forEach((option, i) => {
      const x = [28, 128, 190][i];
      g.lineWidth = 0.8;
      g.strokeStyle = '#4a5163';
      g.beginPath();
      g.arc(x + 5, 241, 5, 0, 7);
      g.stroke();
      text(g, option, x + 15, 244.4, '400 10.5px Gantari');
      if (i === coat) check(g, x + 1, 235, 10);
    });

    label('Susunan keluarga', 270);
    const top = 276;
    const row = 21;
    g.lineWidth = 0.7;
    g.strokeStyle = '#4a5163';
    g.fillStyle = '#e8edf5';
    g.fillRect(28, top, w - 56, 17);
    text(g, 'No', 35, top + 12, '700 9px Gantari');
    text(g, 'Nama', 62, top + 12, '700 9px Gantari');
    text(g, 'Hubungan', 182, top + 12, '700 9px Gantari');
    for (let i = 0; i <= 4; i++) line(g, 28, top + (i ? 17 + (i - 1) * row : 0), w - 28, top + (i ? 17 + (i - 1) * row : 0), 0.7, '#4a5163');
    for (const x of [28, 55, 175, w - 28]) line(g, x, top, x, top + 17 + 3 * row, 0.7, '#4a5163');
    family.slice(0, 3).forEach(([who, relation], i) => {
      const y = top + 17 + i * row + 16;
      handwriting(g, String(i + 1), 37, y, 19);
      handwriting(g, who, 63, y, 20);
      handwriting(g, relation, 184, y, 19);
    });

    label('Diisi petugas', 379);
    ['Diajukan', 'Diverifikasi', 'Selesai'].forEach((step, i) => {
      const x = 28 + i * 74;
      g.lineWidth = 0.7;
      g.strokeStyle = '#4a5163';
      g.strokeRect(x, 385, 74, 48);
      text(g, step, x + 37, 396, '400 8.5px Gantari', '#333a4a', 'center');
      if (i < done) {
        handwriting(g, ['Mc', 'Kp', 'Ok'][i], x + 22, 422, 27, i === 1 ? '#b3202a' : PEN, -0.14);
        g.strokeStyle = i === 1 ? '#b3202a' : PEN;
        g.lineWidth = 1.1;
        g.beginPath();
        g.moveTo(x + 14, 427);
        g.quadraticCurveTo(x + 40, 420, x + 62, 414);
        g.stroke();
      }
    });
    text(g, 'Cakaran di luar kotak tidak dihitung.', 28, 456, '400 9px Gantari', '#4a5163');

    g.save();
    g.translate(292, 424);
    g.rotate(0.09);
    g.shadowColor = 'rgb(20 30 60 / .35)';
    g.shadowBlur = 6;
    g.shadowOffsetY = 2;
    g.fillStyle = '#ffe9a6';
    g.fillRect(-36, -44, 72, 86);
    g.shadowColor = 'transparent';
    text(g, 'Nomor antrean', 0, -28, '400 8.5px Gantari', INK, 'center');
    text(g, String(queue).padStart(3, '0'), 0, 8, '700 31px Bonum', INK, 'center');
    text(g, 'Loket 3', 0, 26, '700 10px Gantari', INK, 'center');
    line(g, -8, -38, 8, -39.5, 1.6, '#7d879c');
    g.restore();
  }

  // ---------------------------------------------------------------- receipt

  const GOODS = [
    ['Ikan tuna', 12000],
    ['Susu kotak', 6500],
    ['Bola benang', 5000],
    ['Kardus bekas', 0],
    ['Tikus mainan', 9000],
    ['Biskuit salmon', 14500],
    ['Pasir wangi', 28000],
    ['Tiang garuk', 85000],
  ];

  function receipt(g, {
    shop = 'WARUNG MOCHI',
    items = [['Ikan tuna', 2, 12000], ['Susu kotak', 1, 6500], ['Bola benang', 3, 5000], ['Kardus bekas', 1, 0]],
    date = new Date(),
    cashier = 'Kopi',
    seed = 3,
  } = {}) {
    const [w, h] = SIZE.receipt;
    const thermal = '#2c2f3c';
    const mono = (size) => `400 ${size}px "Share Tech Mono"`;
    stock(g, w, h, '#f9fafc', 23);
    const dashes = (y) => {
      g.setLineDash([3.4, 2.6]);
      line(g, 18, y, w - 18, y, 0.9, thermal);
      g.setLineDash([]);
    };
    text(g, shop, w / 2, 42, mono(21), thermal, 'center');
    text(g, 'Jalan Sofa Nomor 9, Tangerang', w / 2, 58, mono(10.5), thermal, 'center');
    dashes(70);
    text(g, `${two(date.getDate())}-${two(date.getMonth() + 1)}-${date.getFullYear()} ${two(date.getHours())}:${two(date.getMinutes())}`, 18, 86, mono(11), thermal);
    text(g, `Kasir ${cashier}`, w - 18, 86, mono(11), thermal, 'right');
    dashes(95);

    let y = 114;
    let total = 0;
    for (const [name, count, price] of items) {
      text(g, name, 18, y, mono(13), thermal);
      text(g, `${count} x ${rupiah(price)}`, 18, y + 14, mono(11), thermal);
      text(g, price ? rupiah(count * price) : 'gratis', w - 18, y + 14, mono(13), thermal, 'right');
      total += count * price;
      y += 34;
    }
    y -= 8;
    dashes(y);
    text(g, 'TOTAL', 18, y + 24, mono(20), thermal);
    text(g, rupiah(total), w - 18, y + 24, mono(20), thermal, 'right');
    const paid = Math.ceil((total + 1) / 50000) * 50000;
    text(g, 'Tunai', 18, y + 42, mono(12), thermal);
    text(g, rupiah(paid), w - 18, y + 42, mono(12), thermal, 'right');
    text(g, 'Kembali', 18, y + 57, mono(12), thermal);
    text(g, rupiah(paid - total), w - 18, y + 57, mono(12), thermal, 'right');
    dashes(y + 68);
    y += 86;
    if (y < h - 74) {
      text(g, 'Barang yang sudah dicakar', w / 2, y, mono(11), thermal, 'center');
      text(g, 'tidak dapat ditukar.', w / 2, y + 14, mono(11), thermal, 'center');
      const random = seeded(seed * 31);
      let x = 46;
      g.fillStyle = thermal;
      while (x < w - 48) {
        const bar = 1 + Math.floor(random() * 3);
        g.fillRect(x, y + 25, bar, 34);
        x += bar + 1 + Math.floor(random() * 3);
      }
    }
    tear(g, w, h);
  }

  /** Torn edge from the printer's cutter. */
  function tear(g, w, h) {
    g.globalCompositeOperation = 'destination-out';
    g.beginPath();
    g.moveTo(0, h);
    for (let x = 0; x <= w; x += 7) g.lineTo(x, h - (Math.round(x / 7) % 2 ? 5.5 : 0));
    g.lineTo(w, h);
    g.closePath();
    g.fill();
    g.globalCompositeOperation = 'source-over';
  }

  /** Printed at the end of a game. */
  function result(g, { rows = [], score = 0, best = 0, record = false, date = new Date() } = {}) {
    const [w, h] = SIZE.result;
    const thermal = '#2c2f3c';
    const mono = (size) => `400 ${size}px "Share Tech Mono"`;
    stock(g, w, h, '#f9fafc', 23);
    const dashes = (y) => {
      g.setLineDash([3.4, 2.6]);
      line(g, 18, y, w - 18, y, 0.9, thermal);
      g.setLineDash([]);
    };
    text(g, 'LOKET MOCHI', w / 2, 40, mono(22), thermal, 'center');
    text(g, `Loket tutup pukul ${two(date.getHours())}:${two(date.getMinutes())}`, w / 2, 57, mono(11.5), thermal, 'center');
    dashes(69);
    rows.forEach(([label, count], i) => {
      text(g, label, 18, 91 + i * 20, mono(14), thermal);
      text(g, String(count), w - 18, 91 + i * 20, mono(14), thermal, 'right');
    });
    const y = 84 + rows.length * 20;
    dashes(y);
    text(g, 'SKOR', 18, y + 30, mono(24), thermal);
    text(g, String(score), w - 18, y + 30, mono(24), thermal, 'right');
    text(g, record ? 'Rekor baru!' : `Rekor ${best}`, w - 18, y + 49, mono(13), thermal, 'right');
    dashes(y + 61);
    text(g, 'Terima kasih sudah lembur.', w / 2, y + 80, mono(12), thermal, 'center');
    tear(g, w, h);
  }

  // ---------------------------------------------------------------- notebook

  const SCENE = {
    far: 'm0 580 78-38 43 9 67-73 32 14 68-85 18 13 52-66 28 22 53-65 31 42 24-8 38 43 21-15 58 58 28-17 53 45 39-61 27 11 59-77 22 8 40-48 34 29 27-16 61 79 25-14 44 67 40-18 36 39 62-52 23 16 64-45 41 35 47-18 60 59 42-28 43 29 48-19 63 46',
    peak: 'm280 571 65-69 38 4 57-73 27 15 43-60 19 10 37-46 27 13 46-82 23 17 49-68 27 43 19-9 51 65 24-20 43 63 29-12 46 59 37-29 55 50 31-18 52 62 45-34 33 26 37-10 74 57 71-6 69 38',
    shade: ['m711 232-18 84-23 40 8 22-38 69-27 97 69-90 19-63 36-48-14-44 15-24Z', 'm757 266 11 66 37 42 17 65 56 46 26 65-4-76-39-50-16-48-13-65-24 20Z', 'm929 424-34 63-7 57 41-43 26-21 16-30Z', 'm510 388-29 81-51 45-22 51 62-42 45-53 14-72Z'],
    ridge: 'm658 337-21 48-14 10-18 41m97-112-16 45-23 32-10 35m82-118 15 36 27 23 12 33m24-20 14 36 32 38m-317 2-18 31-23 22',
    foot: 'M0 577 47 568 77 577 115 556 151 562 190 540 214 550 248 519 282 528 310 505 338 514 361 490 391 501 418 488 452 508 483 501 526 540 553 532 591 562 616 557 656 585 702 576 752 599 792 589 832 609 873 591 905 598 935 571 961 576 1002 544 1030 554 1051 529 1089 541 1124 514 1161 524 1196 501 1229 519 1261 502 1292 525 1332 513 1362 544 1398 531 1430 559 1468 550 1501 572 1531 561 1600 579',
    shore: 'M0 656c112-22 158-2 223-1s132-12 222 10l67 17-119 9-55 23-116 5L0 789M1600 637c-125-6-165 18-223 24s-105-6-154 9l-79 26 86 4 49 27 116 21 205 61',
    water: 'M440 659h655m-594 7h247m106 0h197m-512 12h409m-495 10h189m98 1h205m-601 10h99m88 16h168m227-10h145m-687 43h174m128-12h140m114 26h195m-730 20h254m138 17h226',
    cabin: 'M0 19 32 8l28 15v26L0 44ZM-7 20l35-30 38 29-9 4L29 0 2 24ZM9 26h8v10H9Zm15-2h8v11h-8Zm19 4h9v19h-9ZM46-4v-9h6V5',
    bank: 'M0 868C80 858 150 872 240 864S380 852 470 860 620 875 720 866 860 853 960 860 1110 874 1210 866 1360 855 1460 862 1560 871 1600 866',
    fir: 'm0 4-5 14 3-2-9 17 5-2-13 17 9-3-5 10-10 6 13-1-6 13-15 9 9-1-4 7 15-5-8 13-17 8 6 2-10 10 18-5-7 11-14 10 9-1-11 12 23-7-7 10-19 12 13-3-12 12 25-9-9 13-17 9 21-4 12-10 8 11 23 4-16-10 7 1-14-13 20 8-6-10 13 3-17-12-4-10 17 6-8-13 8 2-19-18 11 3-8-12 12 3-19-18 7 1-15-20 10 3-12-17 6 1-10-15 5 1-7-16 3 1Z',
  };

  /** The Pos Jaga landscape in ballpoint, line for line where the real wallpaper has it. */
  function notebook(g, {
    clock = '12:30',
    title = ['Tarik napas.', 'Lanjut satu lagi.'],
    tasks = [['Jaga danau', true], ['Kirim revisi desain', false], ['Kasih makan Mochi', false]],
  } = {}) {
    const [w, h] = SIZE.notebook;
    stock(g, w, h, '#fcfdff', 29);
    for (let y = 26; y < h; y += 14.2) line(g, 0, y, w, y, 0.55, 'rgb(76 140 214 / .42)');
    line(g, 20, 0, 20, h, 0.8, 'rgb(226 74 92 / .6)');

    g.save();
    g.scale(0.35, 0.35);
    g.lineCap = g.lineJoin = 'round';
    const random = seeded(41);
    const pen = (path, width, alpha, passes = 2) => {
      const shape = typeof path === 'string' ? new Path2D(path) : path;
      for (let i = 0; i < passes; i++) {
        g.save();
        g.translate((random() - 0.5) * 4, (random() - 0.5) * 4);
        g.rotate((random() - 0.5) * 0.003);
        g.lineWidth = width / 0.35;
        g.strokeStyle = `rgb(35 64 180 / ${alpha})`;
        g.stroke(shape);
        g.restore();
      }
    };
    pen(SCENE.far, 0.8, 0.45);
    for (const patch of SCENE.shade) {
      g.save();
      g.clip(new Path2D(patch));
      g.lineWidth = 2;
      g.strokeStyle = 'rgb(35 64 180 / .5)';
      g.beginPath();
      for (let x = 300; x < 1200; x += 9) {
        g.moveTo(x + random() * 3, 200);
        g.lineTo(x - 170 + random() * 6, 620);
      }
      g.stroke();
      g.restore();
    }
    pen(SCENE.peak, 1.1, 0.8);
    pen(SCENE.ridge, 0.7, 0.6, 1);
    pen(SCENE.foot, 0.8, 0.55);
    pen(SCENE.shore, 0.9, 0.7);
    pen(SCENE.water, 0.6, 0.45, 1);
    pen(SCENE.bank, 1, 0.75);
    g.save();
    g.translate(307, 634);
    pen(SCENE.cabin, 0.8, 0.85, 1);
    g.restore();
    for (const [x, y, s] of [[24, 332, 2.2], [112, 407, 1.7], [185, 488, 1.18], [244, 550, 0.82], [1433, 456, 1.52], [1513, 341, 2.26]]) {
      g.save();
      g.translate(x, y);
      g.scale(s, s);
      g.lineWidth = 2.4 / s;
      g.strokeStyle = 'rgb(35 64 180 / .75)';
      g.stroke(new Path2D(SCENE.fir));
      g.restore();
    }
    g.restore();

    handwriting(g, clock, 29, 99, 84, PEN, -0.02);
    title.forEach((row, i) => handwriting(g, row, 29, 148 + i * 21, 26));
    handwriting(g, 'Hari ini', 391, 44, 30);
    line(g, 390, 52, 522, 50, 1.1, PEN);
    tasks.forEach(([task, done], i) => {
      const y = 126 + i * 27;
      g.lineWidth = 1;
      g.strokeStyle = PEN;
      g.strokeRect(391, y - 8.5, 8.4, 8.4);
      if (done) check(g, 392, y - 10, 9);
      handwriting(g, task, 405, y + 1, 20);
      if (done) line(g, 404, y - 5, 408 + task.length * 6.2, y - 6.5, 1, PEN);
    });
    handwriting(g, 'Mochi', 176, 316, 17);
    handwriting(g, 'Kopi', 362, 316, 17);
    for (const [x, mirror] of [[192, 1], [370, -1]]) {
      g.save();
      g.translate(x, 302);
      g.scale(0.36 * mirror, 0.36);
      g.lineWidth = 2.6;
      g.lineJoin = g.lineCap = 'round';
      g.strokeStyle = PEN;
      g.stroke(new Path2D('M10-52C18-46 20-30 17-12C16-6 16-3 14 0H-18C-30 0-34-8-32-18C-30-32-18-42-6-48ZM-32-4C-44-2-56-6-58-14M8-52C2-54 0-62 4-70L6-84L13-76C19-77 24-74 27-69L34-64C36-60 32-56 26-55C20-52 14-51 8-52M20-67v3M9-14V-1'));
      g.restore();
    }
  }

  // ---------------------------------------------------------------- flyer (game only)

  const FLYERS = [
    { head: 'SEDOT WC', lines: ['24 jam siap datang', 'Murah, cepat, tuntas'], color: '#ffd93d' },
    { head: 'BADUT', lines: ['Ulang tahun, sunatan,', 'dan rapat tertutup'], color: '#ff9fc4' },
    { head: 'PINJAMAN', lines: ['Cair 5 menit', 'Bunga mawar'], color: '#8ee09a' },
    { head: 'LES GITAR', lines: ['Dijamin bisa', 'kunci C'], color: '#8fd0ff' },
  ];

  function flyer(g, { head = 'SEDOT WC', lines = ['24 jam siap datang', 'Murah, cepat, tuntas'], color = '#ffd93d' } = {}) {
    const [w, h] = SIZE.flyer;
    stock(g, w, h, color, 31);
    g.lineWidth = 5;
    g.strokeStyle = INK;
    g.strokeRect(16, 16, w - 32, h - 32);
    let size = 90;
    do {
      size -= 2;
      g.font = `900 ${size}px Gantari`;
    } while (g.measureText(head).width > w - 60);
    text(g, head, w / 2, 130, `900 ${size}px Gantari`, INK, 'center');
    lines.forEach((row, i) => text(g, row, w / 2, 186 + i * 28, '700 21px Gantari', INK, 'center'));
    g.fillStyle = INK;
    g.fillRect(16, 252, w - 32, 62);
    text(g, '08xx-MEONG', w / 2, 294, '900 34px Gantari', color, 'center');
    text(g, 'Tempel di tiang mana saja', w / 2, 352, '700 15px Gantari', INK, 'center');
    for (let x = 34; x < w - 30; x += 33) {
      line(g, x, 378, x, h - 18, 1, INK);
      g.save();
      g.translate(x + 21, h - 24);
      g.rotate(-Math.PI / 2);
      if (x + 33 < w - 16) text(g, '08xx', 0, 0, '700 13px Gantari');
      g.restore();
    }
  }

  // ---------------------------------------------------------------- public

  const DRAW = { invitation, letter, form, receipt, result, notebook, flyer };

  /** Draws into an existing canvas, sized to the document at the given scale. */
  function print(name, canvas, data, scale = 2) {
    const [width, height] = SIZE[name];
    canvas.width = Math.round(width * scale);
    canvas.height = Math.round(height * scale);
    const g = canvas.getContext('2d');
    g.setTransform(canvas.width / width, 0, 0, canvas.height / height, 0, 0);
    DRAW[name](g, data);
    return canvas;
  }

  const image = (name, data, scale) => print(name, document.createElement('canvas'), data, scale);

  /** Canvas text falls back silently, so every face has to be ready before the first print. */
  const ready = () => Promise.all(FONTS.map((font) => document.fonts.load(font))).catch(() => {});

  return { SIZE, GOODS, FLYERS, print, image, ready, rupiah, longDate, weddingDay, two };
})();
