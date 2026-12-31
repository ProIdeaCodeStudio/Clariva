/* Clariva app-shell cache. Private resource PDFs are never cached by the service worker. */
const CACHE_NAME = 'clariva-app-shell-v70';
const APP_SHELL = [
  './index.html',
  './reset-password.html',
  './SharedDocument.html',
  './manifest.webmanifest',
  './clariva-pwa-icon.svg',
  './PWAInstall.css?v=20261128-1',
  './PWAInstall.js?v=20261128-1',
  './Undergraduates.html',
  './LearningHub.html',
  './LearningHub.css?v=20261216-1',
  './LearningHub.js?v=20261216-1',
  './AdminDashboard.html',
  './OwnerDashboard.html',
  './Stylesheet.css',
  './ClarivaAIWidget.css?v=20261218-1',
  './ClarivaAIWidget.js?v=20261218-1',
  './ProfileMenu.css?v=20261129-4',
  './script.js?v=20261225-1',
  './SharedDocument.js?v=20261215-1',
  './InformationHub.js?v=20261129-1',
  './notifications.js?v=20261127-1',
  './ProfileMenu.js?v=20261205-1',
  './StudentResources.js?v=20261215-1',
  './AdminDashboard.js?v=20261130-1',
  './OwnerDashboard.js?v=20261211-1',
  './GuidedTour.css?v=20261124-5',
  './GuidedTour.js?v=20261124-5',
  './connectivity.js?v=20261121-2',
  './ClarivaTpLetterMark.png',
  './Clariva-loader-mark.webp',
  './ClarivaSeasonalGreeting.css?v=20270101-1',
  './ClarivaSeasonalGreeting.js?v=20270101-1',
  './Clariva-Seasonal-Greetings-2026.jpg',
  './Clariva-New-Year-Greetings-2026.jpg',
  './ClarivaTpWordMark.png'
];

self.addEventListener('install', event => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE_NAME);
    await Promise.all(APP_SHELL.map(async path => {
      try {
        const request = new Request(new URL(path, self.registration.scope), { cache: 'reload' });
        const response = await fetch(request);
        if (response.ok) await cache.put(request, response);
      } catch (error) {
        console.warn('Clariva app-shell asset was not cached:', path, error);
      }
    }));
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter(key => key.startsWith('clariva-app-shell-') && key !== CACHE_NAME)
      .map(key => caches.delete(key)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);

  if (request.mode === 'navigate' && url.origin === self.location.origin) {
    event.respondWith((async () => {
      try {
        const response = await fetch(request);
        if (response && response.ok) {
          const cache = await caches.open(CACHE_NAME);
          await cache.put(request, response.clone());
        }
        return response;
      } catch (_) {
        const cache = await caches.open(CACHE_NAME);
        const fallbackPath = url.pathname.endsWith('/Undergraduates.html')
          ? './Undergraduates.html'
          : './index.html';
        return (await cache.match(request)) ||
          (await cache.match(new URL(fallbackPath, self.registration.scope))) ||
          Response.error();
      }
    })());
    return;
  }

  const cacheableAsset = ['script', 'style', 'image', 'font', 'worker'].includes(request.destination);
  if (!cacheableAsset) return;

  event.respondWith((async () => {
    const cache = await caches.open(CACHE_NAME);
    const cached = await cache.match(request);
    if (cached) return cached;
    try {
      const response = await fetch(request);
      if (response && (response.ok || response.type === 'opaque')) {
        await cache.put(request, response.clone());
      }
      return response;
    } catch (error) {
      return cached || Response.error();
    }
  })());
});

self.addEventListener('push', event => {
  let payload = {};
  try { payload = event.data ? event.data.json() : {}; }
  catch (_) { payload = { body: event.data ? event.data.text() : 'You have a new Clariva notification.' }; }

  if (payload.action === 'dismiss') {
    const tag = String(payload.tag || '');
    if (tag.startsWith('clariva-event-')) {
      event.waitUntil(self.registration.getNotifications({ tag }).then(items => items.forEach(item => item.close())));
    }
    return;
  }

  const title = String(payload.title || 'Clariva');
  const options = {
    body: String(payload.body || 'You have a new update.'),
    icon: new URL('./ClarivaTpLetterMark.png', self.registration.scope).href,
    badge: new URL('./ClarivaTpLetterMark.png', self.registration.scope).href,
    tag: String(payload.tag || 'clariva-update'),
    renotify: Boolean(payload.renotify),
    data: {
      url: payload.url || './',
      notificationId: payload.notificationId || null,
      markReadToken: payload.markReadToken || null
    },
    actions: payload.notificationId
      ? [{ action: 'mark-read', title: 'Mark as read' }]
      : []
  };
  event.waitUntil(self.registration.showNotification(title, options));
});

self.addEventListener('notificationclick', event => {
  event.notification.close();
  const notificationId = event.notification.data?.notificationId;
  if (event.action === 'mark-read') {
    const actionToken = event.notification.data?.markReadToken;
    if (!notificationId || !actionToken) return;
    // This action intentionally runs without opening or focusing any Clariva window.
    event.waitUntil(fetch('https://euadmjyyjtbbdyjgnoqg.supabase.co/functions/v1/clariva-push', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'apikey': 'sb_publishable_a3dhZzlwWPmFD9ixA6VuRg_MZC1X2Nj'
      },
      body: JSON.stringify({ action: 'mark_read_action', actionToken })
    }).then(response => {
      if (!response.ok) throw new Error('Background mark-read request failed.');
      return response.json();
    }).catch(error => {
      // No navigation fallback: the notification remains available in the inbox.
      console.warn('Clariva could not mark the notification read in the background:', error);
    }));
    return;
  }
  const target = new URL(event.notification.data?.url || './', self.registration.scope);
  if (target.origin !== self.location.origin) return;
  target.searchParams.set('openNotifications', '1');
  event.waitUntil((async () => {
    const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    for (const client of windows) {
      if (new URL(client.url).origin === self.location.origin) {
        if ('navigate' in client) await client.navigate(target.href);
        await client.focus();
        return;
      }
    }
    await self.clients.openWindow(target.href);
  })());
});
