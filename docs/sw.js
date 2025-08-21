/* Vibestr Service Worker */
// Cache versioning
// - Bump CACHE whenever shipped assets change (app.js/styles/index.html/icons).
// - This forces clients to fetch the latest files and keeps update semantics simple.
// - The app header build tag parses this value to display the current build.
const CACHE = 'vibestr-v22'; // BUILD NUMBER TO INCREMENT FOR CACHE-BUSTING
const ASSETS = [
  './',
  './index.html',
  './styles.css',
  './app.js',
  './manifest.webmanifest',
  './icons/icon.svg',
  './icons/icon-192.png',
  './icons/icon-512.png',
  './icons/icon-1024.png',
  './icons/apple-touch-icon.png'
];

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    await cache.addAll(ASSETS);
    self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    // Optionally clean old caches in future versions
    const keys = await caches.keys();
    await Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  const sameOrigin = url.origin === self.location.origin;

  if (req.mode === 'navigate') {
    // SPA-style navigate fallback: if network fails OR returns non-OK (e.g., 404), serve index.html
    event.respondWith((async () => {
      const indexUrl = new URL('index.html', self.registration.scope).toString();
      try {
        const res = await fetch(req);
        if (!res || !res.ok) {
          const cached = await caches.match(indexUrl);
          return cached || fetch(indexUrl);
        }
        return res;
      } catch {
        const cached = await caches.match(indexUrl);
        return cached || fetch(indexUrl);
      }
    })());
    return;
  }

  if (sameOrigin) {
    // Cache-first for same-origin assets
    event.respondWith((async () => {
      const cached = await caches.match(req);
      if (cached) return cached;
      try {
        const res = await fetch(req);
        const cache = await caches.open(CACHE);
        cache.put(req, res.clone());
        return res;
      } catch (err) {
        return cached || Response.error();
      }
    })());
  }
  // Let cross-origin (e.g., nostr-tools, relays via WS) pass-through
});
