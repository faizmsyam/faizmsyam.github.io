for (const voucher of document.querySelectorAll('.fms-voucher')) {
  const stub = voucher.querySelector('.fms-voucher-stub');
  const label = stub.querySelector('span');
  stub.addEventListener('click', () => {
    const used = voucher.classList.toggle('is-used');
    label.textContent = used ? 'Terpakai' : 'Pakai';
    stub.setAttribute('aria-pressed', used);
    voucher.dispatchEvent(new CustomEvent('fms:use', { bubbles: true, detail: used }));
  });
}
