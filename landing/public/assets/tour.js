(() => {
  const image = document.querySelector('#tour-image');
  const title = document.querySelector('#tour-title');
  const description = document.querySelector('#tour-description');
  const items = Array.from(document.querySelectorAll('[data-tour-item]'));

  if (!image || !title || !description || items.length === 0) return;

  items.forEach((item) => {
    item.addEventListener('click', (event) => {
      items.forEach((candidate) => candidate.setAttribute('aria-pressed', 'false'));
      item.setAttribute('aria-pressed', 'true');
      image.src = item.dataset.src;
      image.alt = item.dataset.alt;
      title.textContent = item.dataset.title;
      description.textContent = item.dataset.description;
      if (event.detail > 0) {
        image.closest('figure').scrollIntoView({ block: 'nearest', behavior: 'instant' });
      }
    });
  });
})();
