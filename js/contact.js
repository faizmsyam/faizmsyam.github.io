'use strict';

/** The letter at the end: it leaves as a paper plane and opens in the visitor's mail app. */
const Contact = (() => {
  function letter() {
    const form = document.querySelector('.note');
    const sheet = form.querySelector('.note__sheet');
    const text = form.querySelector('textarea');
    const state = form.querySelector('.note__state');
    const button = form.querySelector('.button');
    let busy = false;

    form.addEventListener('submit', async (event) => {
      event.preventDefault();
      if (busy) return;
      const message = text.value.trim();
      if (!message) {
        state.textContent = 'Suratnya masih kosong. Tulis dulu satu dua kalimat.';
        text.focus();
        return;
      }
      const url = `mailto:faizmsyam@gmail.com?subject=${encodeURIComponent('Dari portofolio')}&body=${encodeURIComponent(message)}`;
      state.textContent = '';
      busy = true;
      button.disabled = true;
      if (!Motion.reduced) {
        const flight = Plane.fly(sheet, text);
        sheet.dataset.away = '';
        await flight;
      }
      location.href = url;
      state.textContent = 'Surat dibuka di aplikasi email Anda. Kalau tidak muncul, salin alamat emailnya.';
      delete sheet.dataset.away;
      if (!Motion.reduced) sheet.animate([{ opacity: 0, transform: 'translateY(26px)' }, { opacity: 1, transform: 'none' }], { duration: 420, easing: 'ease-out' });
      busy = false;
      button.disabled = false;
    });
    text.addEventListener('input', () => { state.textContent = ''; });
  }

  function copy() {
    const button = document.querySelector('.copy');
    const state = button.querySelector('.copy__state');
    let timer = 0;
    button.addEventListener('click', async () => {
      let done = true;
      try {
        await navigator.clipboard.writeText(button.dataset.copy);
      } catch {
        // Clipboard access can be refused: select the address so it can still be copied by hand.
        getSelection().selectAllChildren(button.querySelector('.copy__text'));
        done = false;
      }
      state.textContent = done ? 'Tersalin' : 'Tekan Ctrl+C';
      button.toggleAttribute('data-done', done);
      clearTimeout(timer);
      timer = setTimeout(() => {
        state.textContent = 'Salin';
        button.removeAttribute('data-done');
      }, 2200);
    });
  }

  /** Stand-in for a passport photo. Red background, as the counter demands. */
  function photo() {
    const canvas = document.querySelector('.cv__photo canvas');
    if (!canvas) return; // a real photo has taken his place
    const g = canvas.getContext('2d');
    g.fillStyle = '#c8232c';
    g.fillRect(0, 0, canvas.width, canvas.height);
    Mochi.portrait(g, 120, 196, 5.3);
  }

  return {
    start() {
      letter();
      copy();
      photo();
    },
  };
})();
