/* Clariva seasonal greeting overlay — active through 14 January 2027. */
(() => {
  'use strict';

  const CONFIG = {
    image: './Clariva-Seasonal-Greetings-2026.jpg',
    endExclusive: new Date('2027-01-15T00:00:00+01:00'),
    durationMs: 10000,
    skipAfterMs: 5000,
    sessionKey: 'clariva-seasonal-greeting-2026-seen'
  };

  function showAfterLoader() {
    if (Date.now() >= CONFIG.endExclusive.getTime()) return;
    try {
      if (sessionStorage.getItem(CONFIG.sessionKey) === '1') return;
      sessionStorage.setItem(CONFIG.sessionKey, '1');
    } catch (_) {
      // Storage may be unavailable in private browsing; the timed overlay still works.
    }

    const overlay = document.createElement('section');
    overlay.className = 'clariva-seasonal-overlay';
    overlay.setAttribute('role', 'dialog');
    overlay.setAttribute('aria-modal', 'true');
    overlay.setAttribute('aria-label', 'Season’s greetings from Clariva and Pro Idea');

    const backdrop = document.createElement('div');
    backdrop.className = 'clariva-seasonal-backdrop';
    backdrop.setAttribute('aria-hidden', 'true');
    backdrop.style.backgroundImage = `url("${CONFIG.image}")`;

    const image = document.createElement('img');
    image.className = 'clariva-seasonal-flyer';
    image.src = CONFIG.image;
    image.alt = 'Season’s Greetings. Happy New Year in advance. From Pro Idea.';
    image.draggable = false;

    const controls = document.createElement('div');
    controls.className = 'clariva-seasonal-controls';
    const skip = document.createElement('button');
    skip.type = 'button';
    skip.className = 'clariva-seasonal-skip';
    skip.textContent = 'Skip';
    skip.hidden = true;
    skip.setAttribute('aria-label', 'Skip seasonal greeting');

    controls.append(skip);
    overlay.append(backdrop, image, controls);
    document.body.append(overlay);
    document.documentElement.classList.add('clariva-seasonal-open');

    let closed = false;
    let autoCloseTimer;
    let skipTimer;

    const close = () => {
      if (closed) return;
      closed = true;
      window.clearTimeout(autoCloseTimer);
      window.clearTimeout(skipTimer);
      overlay.classList.add('is-closing');
      document.documentElement.classList.remove('clariva-seasonal-open');
      window.setTimeout(() => overlay.remove(), 350);
    };

    skip.addEventListener('click', close);
    skipTimer = window.setTimeout(() => { skip.hidden = false; }, CONFIG.skipAfterMs);
    autoCloseTimer = window.setTimeout(close, CONFIG.durationMs);

    // Keep the automatic display duration intact when users interact with the flyer.
    overlay.addEventListener('keydown', event => {
      if (event.key === 'Escape' && !skip.hidden) close();
    });
  }

  window.ClarivaSeasonalGreeting = Object.freeze({ showAfterLoader });
})();
