// Lecture à voix haute dans le navigateur (Safari sur iPhone compris).
// Une seule lecture à la fois : les événements d'une lecture arrêtée sont ignorés.
window.rhetoriqueVoix = (function () {
  const synthese = window.speechSynthesis;
  // Voix françaises naturelles d'Apple, à préférer aux voix fantaisie.
  const PREFEREES = ['audrey', 'aurelie', 'aurélie', 'marie', 'thomas', 'google français'];
  let enCours = null;

  function choisirVoix() {
    const fr = synthese.getVoices().filter((v) => /^fr/i.test(v.lang));
    const france = fr.filter((v) => /^fr[-_]FR/i.test(v.lang));
    const liste = france.length ? france : fr;
    for (const nom of PREFEREES) {
      const v = liste.find((x) => x.name.toLowerCase().includes(nom));
      if (v) return v;
    }
    return liste.find((v) => v.default) || liste[0] || null;
  }

  // Certains navigateurs ne chargent les voix qu'après une première demande.
  if (synthese) synthese.getVoices();

  return {
    disponible: () => !!synthese && 'SpeechSynthesisUtterance' in window,
    parler(texte, vitesse, fini, erreur) {
      enCours = null;
      synthese.cancel();
      const u = new SpeechSynthesisUtterance(texte);
      const voix = choisirVoix();
      if (voix) u.voice = voix;
      u.lang = voix ? voix.lang.replace('_', '-') : 'fr-FR';
      u.rate = vitesse;
      u.onend = () => { if (enCours === u) { enCours = null; fini(); } };
      u.onerror = (e) => { if (enCours === u) { enCours = null; erreur(String(e.error || 'erreur')); } };
      enCours = u;
      synthese.speak(u);
    },
    arreter() {
      enCours = null;
      if (synthese) synthese.cancel();
    },
  };
})();
