// Jugador — guarda la página en el celular para que abra sin señal.
// Sólo se ocupa de sus propios archivos: no toca el dashboard ni Supabase.
// También muestra los recordatorios (notificaciones) y, al tocarlos, abre la app.
var CACHE = 'club-npdgxmjdzuiquelmqpzd-jugador-j3';
var ARCHIVOS = ['jugador.html', 'jugador.webmanifest', 'jugador-192.png', 'jugador-512.png'];

self.addEventListener('install', function(e){
  e.waitUntil(caches.open(CACHE).then(function(c){ return c.addAll(ARCHIVOS); }).then(function(){ return self.skipWaiting(); }));
});
self.addEventListener('activate', function(e){
  e.waitUntil(caches.keys().then(function(ks){
    return Promise.all(ks.filter(function(k){ return k.indexOf('club-npdgxmjdzuiquelmqpzd-jugador-') === 0 && k !== CACHE; }).map(function(k){ return caches.delete(k); }));
  }).then(function(){ return self.clients.claim(); }));
});
self.addEventListener('fetch', function(e){
  var r = e.request;
  if(r.method !== 'GET') return;
  var u = new URL(r.url);
  if(u.origin !== location.origin) return;
  var nombre = u.pathname.split('/').pop() || '';
  if(ARCHIVOS.indexOf(nombre) < 0) return;
  // Primero la red (para recibir versiones nuevas); si no hay señal en 4 s, lo guardado
  e.respondWith(new Promise(function(ok){
    var listo = false;
    var t = setTimeout(function(){ caches.match(nombre, {ignoreSearch: true}).then(function(c){ if(c && !listo){ listo = true; ok(c); } }); }, 4000);
    fetch(r).then(function(res){
      if(res && res.ok){ var copia = res.clone(); caches.open(CACHE).then(function(c){ c.put(nombre, copia); }); }
      if(!listo){ listo = true; clearTimeout(t); ok(res); }
    }).catch(function(){
      caches.match(nombre, {ignoreSearch: true}).then(function(c){ if(!listo){ listo = true; clearTimeout(t); ok(c || Response.error()); } });
    });
  }));
});

// ── Recordatorios ──
self.addEventListener('push', function(e){
  var d = {};
  try{ d = e.data ? e.data.json() : {}; }catch(_){ d = {body: e.data ? e.data.text() : ''}; }
  if(!d || typeof d !== 'object') d = {};
  e.waitUntil(self.registration.showNotification(d.title || 'Recordatorio', {
    body: d.body || 'Tenés algo para responder.',
    icon: 'jugador-192.png', badge: 'jugador-192.png',
    tag: d.tag || 'club', renotify: true,
    data: {url: (typeof d.url === 'string' && /^jugador\.html(#(wellness|pse))?$/.test(d.url)) ? d.url : 'jugador.html'}
  }));
});
self.addEventListener('notificationclick', function(e){
  e.notification.close();
  var url = new URL((e.notification.data && e.notification.data.url) || 'jugador.html', self.registration.scope).href;
  var que = (url.split('#')[1] || '');
  e.waitUntil(self.clients.matchAll({type: 'window', includeUncontrolled: true}).then(function(cs){
    for(var i = 0; i < cs.length; i++){
      var c = cs[i];
      var p = '';
      try{ p = new URL(c.url).pathname; }catch(_){}
      if(p === new URL('jugador.html', self.registration.scope).pathname && 'focus' in c){
        if(que) c.postMessage({abrir: que});
        return c.focus();
      }
    }
    return self.clients.openWindow ? self.clients.openWindow(url) : null;
  }));
});
