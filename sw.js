const CACHE = 'meche-demo-v41';
const ASSETS = ['./', 'index.html', 'logo.png', 'supabase.js', 'manifest.webmanifest', 'icon-192.png', 'icon-512.png', 'apple-touch-icon.png'];
self.addEventListener('install', e => { e.waitUntil(caches.open(CACHE).then(c => c.addAll(ASSETS))); self.skipWaiting(); });
self.addEventListener('activate', e => { e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k))))); self.clients.claim(); });
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET') return;
  // Solo archivos de la app. Los datos de Supabase siempre van directo a internet.
  if (new URL(e.request.url).origin !== self.location.origin) return;
  // Red primero (para recibir actualizaciones), caché si no hay internet
  e.respondWith(fetch(e.request).then(r => { const copy = r.clone(); if (r.ok) caches.open(CACHE).then(c => c.put(e.request, copy)); return r; }).catch(() => caches.match(e.request).then(m => m || caches.match('index.html'))));
});
// Al tocar un aviso de entregas se abre (o se enfoca) la app en ese día de la agenda
self.addEventListener('notificationclick', e => {
  e.notification.close();
  const dia = (e.notification.data || {}).dia || '';
  e.waitUntil(self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(cs => {
    const c = cs.find(x => x.url.startsWith(self.registration.scope));
    if (c) { c.postMessage({ dia }); return c.focus(); }
    return self.clients.openWindow('./' + (dia ? '?dia=' + dia : ''));
  }));
});
