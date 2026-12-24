for (const alert of document.querySelectorAll('.fms-alert')) {
  alert.querySelector('button').addEventListener('click', () => {
    alert.classList.add('is-gone');
    alert.addEventListener('transitionend', event => {
      if (event.propertyName !== 'height') return;
      alert.dispatchEvent(new CustomEvent('fms:dismiss', { bubbles: true }));
      alert.remove();
    });
  });
}
