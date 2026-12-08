import '../models/dictionnaire.dart';

/// 10 dictées préparées couvrant les 5 niveaux du programme marocain
/// (1AC : 2, 2AC : 2, 3AC : 3, Tronc commun : 1, 1ère Bac : 2).
const List<Dictee> kDicteesPreparees = [
  // ── 1AC (2) ────────────────────────────────────────────────────────────────
  Dictee(
    id: 'dictee_1ac_01',
    titre: 'Un matin dans la médina',
    niveauCode: '1ac',
    niveauLibelle: '1ère année collège',
    difficulte: 1,
    texte:
        'Chaque matin, les ruelles étroites de la médina s’éveillent lentement sous un soleil doux. '
        'Les artisans ouvrent leurs petites boutiques en bois et saluent leurs voisins avec le sourire. '
        'Une odeur de pain chaud et de menthe fraîche flotte dans l’air clair. '
        'Les enfants marchent vite vers l’école, leurs cartables lourds sur le dos, prêts à commencer une nouvelle journée.',
    notions: [
      'présent de l’indicatif',
      'accord de l’adjectif',
      'pluriel des noms',
      'accord sujet-verbe',
    ],
    source: 'Texte pédagogique original',
  ),
  Dictee(
    id: 'dictee_1ac_02',
    titre: 'Le voyage en train',
    niveauCode: '1ac',
    niveauLibelle: '1ère année collège',
    difficulte: 1,
    texte:
        'Hier, Nadia et son frère ont pris le train pour aller voir leurs grands-parents à Marrakech. '
        'Par la fenêtre, ils ont observé de vastes champs verts et des collines dorées. '
        'Le voyage a duré trois heures, mais les deux enfants ne se sont jamais ennuyés. '
        'Ils ont lu des contes passionnants et partagé des oranges sucrées avant d’arriver à la gare.',
    notions: [
      'passé composé',
      'homophones a/à',
      'participe passé avec être',
      'accord de l’adjectif',
    ],
    source: 'Texte pédagogique original',
  ),

  // ── 2AC (2) ────────────────────────────────────────────────────────────────
  Dictee(
    id: 'dictee_2ac_01',
    titre: 'Le portrait du vieux libraire',
    niveauCode: '2ac',
    niveauLibelle: '2ème année collège',
    difficulte: 1,
    texte:
        'Au fond d’une petite rue calme, un vieux libraire rangeait patiemment des centaines de livres anciens. '
        'Ses lunettes rondes glissaient souvent sur son nez fin, et ses yeux bleus brillaient derrière les verres épais. '
        'Il parlait d’une voix douce qui rassurait immédiatement les jeunes lecteurs. '
        'Personne ne quittait sa boutique sans emporter un roman précieux et quelques conseils avisés.',
    notions: [
      'imparfait de l’indicatif',
      'adverbes en -ment',
      'homophones ses/ces',
      'accord dans le groupe nominal',
    ],
    source: 'Texte pédagogique original',
  ),
  Dictee(
    id: 'dictee_2ac_02',
    titre: 'Une rencontre surprenante',
    niveauCode: '2ac',
    niveauLibelle: '2ème année collège',
    difficulte: 2,
    texte:
        'La forêt était silencieuse lorsque le promeneur s’arrêta près d’un ruisseau limpide. '
        'Soudain, un bruit léger retentit derrière les buissons humides. '
        'L’homme retint son souffle et aperçut un jeune renard roux qui buvait tranquillement. '
        'L’animal leva la tête, observa l’inconnu quelques secondes, puis disparut sans hâte entre les grands chênes. '
        'Cette brève rencontre laissa au voyageur un souvenir inoubliable.',
    notions: [
      'imparfait / passé simple',
      'verbes au passé simple',
      'accord de l’adjectif',
      'orthographe lexicale',
    ],
    source: 'Texte pédagogique original',
  ),

  // ── 3AC (3) ────────────────────────────────────────────────────────────────
  Dictee(
    id: 'dictee_3ac_01',
    titre: 'L’énigme de la lettre disparue',
    niveauCode: '3ac',
    niveauLibelle: '3ème année collège',
    difficulte: 2,
    texte:
        'L’inspecteur examina attentivement le bureau que la secrétaire avait quitté la veille au soir. '
        'Les tiroirs étaient restés entrouverts, et plusieurs dossiers importants avaient été déplacés. '
        'Cependant, aucune trace d’effraction n’apparaissait sur les fenêtres fermées à clé. '
        'Il comprit aussitôt que le coupable connaissait parfaitement les lieux et qu’il avait agi avec une discrétion remarquable.',
    notions: [
      'plus-que-parfait',
      'participe passé',
      'imparfait / passé simple',
      'voix passive',
    ],
    source: 'Texte pédagogique (genre policier)',
  ),
  Dictee(
    id: 'dictee_3ac_02',
    titre: 'Lettre à un ami lointain',
    niveauCode: '3ac',
    niveauLibelle: '3ème année collège',
    difficulte: 2,
    texte:
        'Si tu revenais dans notre quartier aujourd’hui, tu serais surpris par les changements que nous avons vécus ces dernières années. '
        'La place où nous jouions chaque soir a été transformée en un jardin fleuri. '
        'Les arbres que nos parents avaient plantés offrent désormais une ombre généreuse. '
        'J’aimerais beaucoup que tu puisses visiter ces lieux renouvelés lors de tes prochaines vacances.',
    notions: [
      'conditionnel présent',
      'subjonctif présent',
      'participe passé avec avoir',
      'homophones ces/ses et ou/où',
    ],
    source: 'Texte pédagogique (genre épistolaire)',
  ),
  Dictee(
    id: 'dictee_3ac_03',
    titre: 'Les bienfaits de la lecture',
    niveauCode: '3ac',
    niveauLibelle: '3ème année collège',
    difficulte: 3,
    texte:
        'Bien que les écrans occupent une place grandissante dans notre quotidien, la lecture demeure un trésor irremplaçable. '
        'En effet, les ouvrages que nous avons lus nourrissent notre imagination et enrichissent durablement notre vocabulaire. '
        'De plus, prendre le temps de réfléchir face à une page imprimée développe la concentration et l’esprit critique. '
        'C’est pourquoi les bibliothèques méritent d’être fréquentées avec assiduité.',
    notions: [
      'subjonctif après bien que',
      'connecteurs logiques',
      'participe passé avec avoir',
      'homophones c’est/s’est',
    ],
    source: 'Texte argumentatif pédagogique',
  ),

  // ── TRONC COMMUN (1) ───────────────────────────────────────────────────────
  Dictee(
    id: 'dictee_tc_01',
    titre: 'Le réalisme dans la nouvelle',
    niveauCode: 'tc',
    niveauLibelle: 'Tronc commun',
    difficulte: 2,
    texte:
        'Dans la nouvelle réaliste, l’écrivain s’attache à peindre la société telle qu’elle existe, sans chercher à l’embellir. '
        'Les personnages, souvent issus de milieux modestes, évoluent dans des décors précis que l’auteur décrit avec une rigueur presque scientifique. '
        'Grâce à des détails vraisemblables et à une langue naturelle, le récit donne au lecteur l’illusion parfaite d’une tranche de vie authentique.',
    notions: [
      'accord de tel/telle',
      'participe passé',
      'pronoms relatifs',
      'orthographe lexicale',
    ],
    source: 'Texte pédagogique (étude du réalisme)',
  ),

  // ── 1ÈRE BAC (2) ───────────────────────────────────────────────────────────
  Dictee(
    id: 'dictee_1bac_01',
    titre: 'Souvenirs d’enfance à Fès',
    niveauCode: '1bac',
    niveauLibelle: '1ère année Bac',
    difficulte: 3,
    texte:
        'Dans le silence apaisant de la terrasse, l’enfant ouvrait secrètement sa boîte pleine d’objets hétéroclites. '
        'Ces modestes trésors, qu’il avait recueillis au fil des jours, s’animaient aussitôt sous le regard émerveillé de son imagination. '
        'Loin des querelles bruyantes de la maison, il échappait ainsi à la solitude qui pesait sur son cœur sensible et se forgeait un refuge lumineux.',
    notions: [
      'participe passé avec avoir',
      'imparfait descriptif',
      'homophones ces/ses',
      'vocabulaire littéraire',
    ],
    source: 'Inspiré de La Boîte à Merveilles',
  ),
  Dictee(
    id: 'dictee_1bac_02',
    titre: 'Face à la fatalité tragique',
    niveauCode: '1bac',
    niveauLibelle: '1ère année Bac',
    difficulte: 3,
    texte:
        'Lorsqu’elle s’avance seule devant le roi, la jeune héroïne sait déjà que son destin est scellé. '
        'Ni les menaces du pouvoir ni les supplications de sa sœur ne sauraient ébranler sa résolution farouche. '
        'Consciente de la mort qui l’attend, elle refuse pourtant les compromis médiocres qu’on lui propose. '
        'Son courage inflexible révèle toute la grandeur douloureuse de la tragédie.',
    notions: [
      'homophones ni/n’y et on/ont',
      'conditionnel présent',
      'accords complexes',
      'vocabulaire tragique',
    ],
    source: 'Inspiré d’Antigone',
  ),
];
