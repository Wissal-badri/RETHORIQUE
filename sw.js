// Mode hors ligne de la version web.
// - Dictionnaire : gardé sur l'appareil au fur et à mesure des recherches.
//   Changer DICO si les fichiers de assets/dico/ sont régénérés.
// - Le reste : version en ligne d'abord, copie locale si le réseau manque.
const APP = 'rhetorique-app-v1';
const DICO = 'rhetorique-dico-v1';
const DELAI_RESEAU_MS = 4000;

const DE_BASE = [
  './', 'flutter_bootstrap.js', 'main.dart.js', 'manifest.json',
  'icons/apple-touch-icon.png', 'partage.js', 'voix.js',
  'assets/assets/data/1ac.json', 'assets/assets/data/2ac.json',
  'assets/assets/data/3ac.json', 'assets/assets/data/tronc_commun.json',
  'assets/assets/data/1bac.json', 'assets/assets/data/2bac.json',
  'assets/assets/data/verbes_fr.json',
  'assets/assets/fonts/Tinos-Regular.ttf', 'assets/assets/fonts/Tinos-Bold.ttf',
  'assets/assets/fonts/Tinos-Italic.ttf', 'assets/assets/fonts/Tinos-BoldItalic.ttf',
  'assets/assets/fonts/PinyonScript-Regular.ttf',
];

const estDico = (url) => url.includes('/assets/dico/');

async function ajouter(url) {
  const cache = await caches.open(estDico(url) ? DICO : APP);
  if (await cache.match(url)) return;
  const rep = await fetch(url);
  if (rep.ok) await cache.put(url, rep);
}

self.addEventListener('install', (e) => {
  self.skipWaiting();
  // Un fichier manquant ne doit pas empêcher l'installation.
  e.waitUntil(Promise.allSettled(
    DE_BASE.map((u) => ajouter(new URL(u, self.registration.scope).href))));
});

self.addEventListener('activate', (e) => {
  e.waitUntil((async () => {
    for (const nom of await caches.keys()) {
      if (nom.startsWith('rhetorique-') && nom !== APP && nom !== DICO) await caches.delete(nom);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('message', (e) => {
  if (!e.data || e.data.type !== 'garder') return;
  const urls = e.data.urls.filter((u) =>
    u.startsWith(self.registration.scope) || u.startsWith('https://fonts.gstatic.com/'));
  e.waitUntil(Promise.allSettled(urls.map(ajouter)));
});

async function localDAbord(req, nom) {
  const cache = await caches.open(nom);
  const local = await cache.match(req.url);
  if (local) return local;
  const rep = await fetch(req);
  if (rep.ok) await cache.put(req.url, rep.clone());
  return rep;
}

async function reseauDAbord(req, evenement) {
  const cache = await caches.open(APP);
  const cle = req.mode === 'navigate' ? self.registration.scope : req.url;
  const reseau = fetch(req).then(async (rep) => {
    if (rep.ok) await cache.put(cle, rep.clone());
    return rep;
  });
  evenement.waitUntil(reseau.catch(() => {}));
  const local = await cache.match(cle);
  if (!local) return reseau;
  const delai = new Promise((ok) => setTimeout(() => ok(local), DELAI_RESEAU_MS));
  return Promise.race([reseau.catch(() => local), delai]);
}

self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return;
  // Polices d'ornements (❦…) que Flutter prend chez Google : gardées aussi.
  if (req.url.startsWith('https://fonts.gstatic.com/')) return e.respondWith(localDAbord(req, APP));
  if (!req.url.startsWith(self.registration.scope)) return;
  e.respondWith(estDico(req.url) ? localDAbord(req, DICO) : reseauDAbord(req, e));
});
