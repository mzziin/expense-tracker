const scope = self.registration.scope;
const cacheName = 'expense-tracker:' + scope;
const shell = [
  'index.html', 'flutter_bootstrap.js', 'main.dart.js', 'manifest.json', 'favicon.png',
  'drift_worker.dart.js', 'sqlite3.wasm',
  'canvaskit/canvaskit.js', 'canvaskit/canvaskit.wasm',
  'assets/AssetManifest.bin.json', 'assets/FontManifest.json',
  'assets/assets/fonts/Quicksand.ttf', 'assets/assets/fonts/Inter.ttf', 'assets/fonts/MaterialIcons-Regular.otf',
  'assets/fonts/fallback/Roboto-Regular.ttf',
  'assets/shaders/ink_sparkle.frag', 'assets/shaders/stretch_effect.frag',
];

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    await cache.addAll(shell.map((path) => new Request(new URL(path, scope), {
      cache: 'reload',
    })));
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil(self.clients.claim());
});

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET' || !event.request.url.startsWith(scope)) return;
  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    const key = event.request.mode === 'navigate'
      ? new URL('index.html', scope).href
      : event.request;
    try {
      const response = await fetch(event.request);
      if (response.ok && response.status === 200) await cache.put(key, response.clone());
      return response;
    } catch (error) {
      const fallback = await cache.match(key);
      if (fallback) return fallback;
      throw error;
    }
  })());
});
