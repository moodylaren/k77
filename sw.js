const C='k77-2fd366f565a3a2d3dcbb930dccbe1943811459bf';
self.addEventListener('install',()=>self.skipWaiting());
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==C).map(x=>caches.delete(x)))).then(()=>clients.claim())));
self.addEventListener('fetch',e=>{const r=e.request;if(r.method!=='GET'||new URL(r.url).origin!==location.origin||r.headers.has('range'))return;
 e.respondWith(caches.open(C).then(async c=>{if(r.mode==='navigate'){try{const n=await fetch(r);if(n.ok)c.put(r,n.clone());return n}catch(x){return(await c.match(r))||Response.error()}}
  const h=await c.match(r);if(h)return h;const n=await fetch(r);if(n.status===200)c.put(r,n.clone());return n}))});
