/* Clariva seasonal and New Year flyer overlays — WAT launch schedule. */
(() => {
  'use strict';

  const NEW_YEAR_START = new Date('2027-01-01T00:00:00+01:00');
  const CAMPAIGN_END = new Date('2027-01-15T00:00:00+01:00');
  const CAMPAIGNS = {
    seasonal: {
      image: './Clariva-Seasonal-Greetings-2026.jpg',
      endExclusive: NEW_YEAR_START,
      sessionKey: 'clariva-seasonal-greeting-2026-seen',
      label: 'Season’s greetings from Clariva and Pro Idea',
      alt: 'Season’s Greetings. Happy New Year in advance. From Pro Idea.'
    },
    newYear: {
      image: './Clariva-New-Year-Greetings-2026.jpg',
      startAt: NEW_YEAR_START,
      endExclusive: CAMPAIGN_END,
      sessionKey: 'clariva-new-year-greeting-2027-seen',
      label: 'New Year greetings from Clariva and Pro Idea',
      alt: 'Happy New Year 2027 from Clariva and Pro Idea.'
    }
  };

  function showAfterLoader() {
    const now = Date.now();
    if (now >= CAMPAIGN_END.getTime()) return;

    // If a page is already open before midnight, switch to the New Year flyer at 00:00 WAT.
    if (now < NEW_YEAR_START.getTime()) {
      const delay = NEW_YEAR_START.getTime() - now;
      if (!window.__clarivaNewYearTimer) {
        window.__clarivaNewYearTimer = window.setTimeout(() => {
          window.__clarivaNewYearTimer = null;
          showAfterLoader();
        }, delay);
      }
    }

    const campaign = now >= NEW_YEAR_START.getTime() ? CAMPAIGNS.newYear : CAMPAIGNS.seasonal;
    if (now >= campaign.endExclusive.getTime()) return;

    try {
      if (sessionStorage.getItem(campaign.sessionKey) === '1') return;
      sessionStorage.setItem(campaign.sessionKey, '1');
    } catch (_) {
      // Storage may be unavailable in private browsing; the timed overlay still works.
    }

    const overlay = document.createElement('section');
    overlay.className = 'clariva-seasonal-overlay';
    overlay.setAttribute('role', 'dialog');
    overlay.setAttribute('aria-modal', 'true');
    overlay.setAttribute('aria-label', campaign.label);

    const backdrop = document.createElement('div');
    backdrop.className = 'clariva-seasonal-backdrop';
    backdrop.setAttribute('aria-hidden', 'true');
    backdrop.style.backgroundImage = `url("${campaign.image}")`;

    const image = document.createElement('img');
    image.className = 'clariva-seasonal-flyer';
    image.src = campaign.image;
    image.alt = campaign.alt;
    image.draggable = false;

    const controls = document.createElement('div');
    controls.className = 'clariva-seasonal-controls';
    const skip = document.createElement('button');
    skip.type = 'button';
    skip.className = 'clariva-seasonal-skip';
    skip.textContent = 'Skip';
    skip.hidden = true;
    skip.setAttribute('aria-label', 'Skip greeting flyer');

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
    skipTimer = window.setTimeout(() => { skip.hidden = false; }, 5000);
    autoCloseTimer = window.setTimeout(close, 10000);

    overlay.addEventListener('keydown', event => {
      if (event.key === 'Escape' && !skip.hidden) close();
    });
  }

  window.ClarivaSeasonalGreeting = Object.freeze({ showAfterLoader });
})();
