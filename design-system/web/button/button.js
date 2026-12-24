for (const button of document.querySelectorAll('.fms-button')) {
  button.addEventListener('pointerdown', event => {
    const box = button.getBoundingClientRect();
    button.style.setProperty('--x', `${event.clientX - box.left}px`);
    button.style.setProperty('--y', `${event.clientY - box.top}px`);
    button.classList.remove('is-rippling');
    void button.offsetWidth; // restart the animation
    button.classList.add('is-rippling');
  });
}
