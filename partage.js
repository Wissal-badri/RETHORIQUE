// Envoi des PDF avec la feuille de partage de l'iPhone (WhatsApp, Mail, Fichiers…).
// Safari n'ouvre cette feuille que juste après un toucher. Si la création du
// PDF a pris trop de temps, on affiche donc un bouton à toucher.
// Renvoie 'partage', 'annule' ou 'indisponible' (l'app télécharge alors le PDF).
window.rhetoriquePartagerPdf = async function (octets, nom) {
  const mobile = navigator.maxTouchPoints > 1 && matchMedia('(pointer: coarse)').matches;
  const donnees = { files: [new File([octets], nom, { type: 'application/pdf' })] };
  if (!mobile || !navigator.canShare || !navigator.canShare(donnees)) return 'indisponible';

  const tenter = async () => {
    try {
      await navigator.share(donnees);
      return 'partage';
    } catch (e) {
      if (e && e.name === 'AbortError') return 'annule';
      if (e && e.name === 'NotAllowedError') return 'toucher';
      return 'indisponible';
    }
  };

  const direct = await tenter();
  if (direct !== 'toucher') return direct;

  return new Promise((fin) => {
    const fond = document.createElement('div');
    fond.id = 'partage-pdf';
    fond.setAttribute('role', 'dialog');
    fond.setAttribute('aria-modal', 'true');
    fond.setAttribute('aria-label', 'Votre PDF est prêt');
    fond.style.cssText = 'position:fixed;inset:0;z-index:2147483647;display:flex;align-items:center;justify-content:center;padding:24px;background:rgba(20,40,75,.55);font-family:Georgia,"Times New Roman",serif';
    const carte = document.createElement('div');
    carte.style.cssText = 'width:100%;max-width:320px;padding:24px;border-radius:16px;background:#FDFBF7;color:#14284B;text-align:center;box-sizing:border-box';
    const titre = document.createElement('p');
    titre.textContent = 'Votre PDF est prêt';
    titre.style.cssText = 'margin:0 0 20px;font-size:20px;font-weight:bold';
    const bouton = (texte, style) => {
      const b = document.createElement('button');
      b.type = 'button';
      b.textContent = texte;
      b.style.cssText = 'display:block;width:100%;min-height:48px;border-radius:24px;font:17px Georgia,serif;' + style;
      return b;
    };
    const ouvrir = bouton('Envoyer ou enregistrer', 'border:0;background:#14284B;color:#FAF7F0');
    const fermer = bouton('Fermer', 'border:0;margin-top:8px;background:transparent;color:#14284B');
    const finir = (r) => { fond.remove(); fin(r); };
    ouvrir.onclick = async () => {
      const r = await tenter();
      finir(r === 'toucher' ? 'indisponible' : r);
    };
    fermer.onclick = () => finir('annule');
    carte.append(titre, ouvrir, fermer);
    fond.append(carte);
    document.body.append(fond);
    ouvrir.focus();
  });
};
