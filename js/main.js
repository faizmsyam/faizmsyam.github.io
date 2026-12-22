'use strict';

(async () => {
  Lamp.start();
  Contact.start();
  // Documents are drawn as canvas text, so they wait for the fonts, but never for long.
  await Promise.race([Papers.ready(), new Promise((resolve) => { setTimeout(resolve, 2500); })]);
  Folders.start();
  Hero.start();
  Game.start();
  document.documentElement.classList.add('ready');
})();
