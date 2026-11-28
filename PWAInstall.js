/* Clariva progressive-web-app installation helper. */
(() => {
  'use strict';

  const isStandalone = () =>
    window.matchMedia?.('(display-mode: standalone)').matches === true ||
    window.navigator.standalone === true;

  const isIOS = () =>
    /iphone|ipad|ipod/i.test(navigator.userAgent) ||
    (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);

  const isAndroid = () => /android/i.test(navigator.userAgent);

  if (isStandalone()) return;

  let deferredInstallPrompt = null;
  let installButton = null;
  let helpDialog = null;

  function instructions() {
    if (isIOS()) {
      return {
        title: 'Add Clariva to your Home Screen',
        steps: [
          'Open this page in Safari.',
          'Tap the Share button.',
          'Choose “Add to Home Screen”.',
          'If shown, turn on “Open as Web App”, then tap “Add”.'
        ],
        note: 'iPhone and iPad do not show the same automatic install prompt as Chrome on Android. Use Safari’s Share menu instead.'
      };
    }
    if (isAndroid()) {
      return {
        title: 'Install Clariva on this device',
        steps: [
          'Open your browser menu (usually ⋮).',
          'Choose “Install app” or “Add to Home screen”.',
          'Confirm the installation when your browser asks.'
        ],
        note: 'The exact wording depends on your browser and device.'
      };
    }
    return {
      title: 'Install Clariva',
      steps: [
        'Look for the install icon in your browser’s address bar.',
        'If it is not shown, open the browser menu.',
        'Choose “Install Clariva” or “Install app”, then confirm.'
      ],
      note: 'Installation options vary by browser. You can continue using Clariva in this browser if installation is unavailable.'
    };
  }

  function createHelpDialog() {
    if (helpDialog) return helpDialog;
    helpDialog = document.createElement('dialog');
    helpDialog.className = 'clariva-install-dialog';
    helpDialog.setAttribute('aria-labelledby', 'clariva-install-title');
    helpDialog.innerHTML = `
      <div class="clariva-install-dialog-inner">
        <button type="button" class="clariva-install-close" aria-label="Close installation instructions">×</button>
        <p class="clariva-install-kicker">Clariva app</p>
        <h2 id="clariva-install-title">Install Clariva</h2>
        <ol class="clariva-install-steps"></ol>
        <p class="clariva-install-note"></p>
        <button type="button" class="clariva-install-done">Got it</button>
      </div>`;
    helpDialog.querySelectorAll('.clariva-install-close,.clariva-install-done').forEach(button => {
      button.addEventListener('click', () => helpDialog.close());
    });
    document.body.appendChild(helpDialog);
    return helpDialog;
  }

  function showInstructions() {
    const details = instructions();
    const dialog = createHelpDialog();
    dialog.querySelector('#clariva-install-title').textContent = details.title;
    const list = dialog.querySelector('.clariva-install-steps');
    list.replaceChildren(...details.steps.map(step => {
      const item = document.createElement('li');
      item.textContent = step;
      return item;
    }));
    dialog.querySelector('.clariva-install-note').textContent = details.note;
    if (typeof dialog.showModal === 'function') dialog.showModal();
  }

  function createInstallButton() {
    if (installButton || !document.body) return;
    installButton = document.createElement('button');
    installButton.type = 'button';
    installButton.id = 'clariva-install-button';
    installButton.className = 'clariva-install-button';
    installButton.textContent = 'Install Clariva';
    installButton.setAttribute('aria-haspopup', 'dialog');
    installButton.addEventListener('click', async () => {
      if (!deferredInstallPrompt) {
        showInstructions();
        return;
      }
      const promptEvent = deferredInstallPrompt;
      deferredInstallPrompt = null;
      try {
        await promptEvent.prompt();
        const choice = await promptEvent.userChoice;
        if (choice?.outcome === 'accepted') {
          installButton.hidden = true;
        } else {
          showInstructions();
        }
      } catch (error) {
        console.warn('Clariva install prompt could not be opened:', error);
        showInstructions();
      }
    });
    document.body.appendChild(installButton);
  }

  function hideInstallButton() {
    if (installButton) installButton.hidden = true;
    if (helpDialog?.open) helpDialog.close();
  }

  window.addEventListener('beforeinstallprompt', event => {
    event.preventDefault();
    deferredInstallPrompt = event;
    createInstallButton();
  });

  window.addEventListener('appinstalled', hideInstallButton);

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', createInstallButton, { once: true });
  } else {
    createInstallButton();
  }
})();