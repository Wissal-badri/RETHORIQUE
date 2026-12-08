import '../models/dictionnaire.dart';

/// 28 figures de style couvrant les 7 familles du programme marocain (1AC à 1ère Bac).
const List<FigureStyle> kFiguresDeStyle = [
  // ── 1. ANALOGIE (5) ────────────────────────────────────────────────────────
  FigureStyle(
    id: 'comparaison',
    nom: 'Comparaison',
    famille: FamillesFigures.analogie,
    definition:
        'Rapprochement explicite entre deux éléments (le comparé et le comparant) à l’aide d’un outil de comparaison (comme, tel, semblable à, pareil à, ressembler à).',
    exemple:
        '« La lumière du matin entrait dans la chambre comme un fleuve d’or silencieux. »',
    source: 'D’après Ahmed Sefrioui, La Boîte à Merveilles',
    effet:
        'Rend une image concrète et visuelle en soulignant un point commun précis entre deux réalités.',
    proches: ['Métaphore', 'Allégorie'],
  ),
  FigureStyle(
    id: 'metaphore',
    nom: 'Métaphore',
    famille: FamillesFigures.analogie,
    definition:
        'Rapprochement implicite entre deux réalités sans aucun outil de comparaison : le comparé est directement assimilé au comparant.',
    exemple: '« Ma mémoire était une cire fraîche où s’imprimaient les moindres images. »',
    source: 'Ahmed Sefrioui, La Boîte à Merveilles',
    effet:
        'Crée une identification forte, poétique et saisissante qui enrichit le sens du texte.',
    proches: ['Comparaison', 'Métaphore filée'],
  ),
  FigureStyle(
    id: 'metaphore_filee',
    nom: 'Métaphore filée',
    famille: FamillesFigures.analogie,
    definition:
        'Suite de métaphores développées autour d’un même champ lexical tout au long d’une phrase, d’un paragraphe ou d’un poème.',
    exemple:
        '« Le condamné sentait le navire de sa vie sombrer lentement ; chaque heure était une vague glacée qui brisait la coque de ses derniers espoirs. »',
    source: 'Inspiré de Victor Hugo, Le Dernier Jour d’un Condamné',
    effet:
        'Installe un univers imaginaire cohérent et renforce durablement une émotion ou une obsession.',
    proches: ['Métaphore', 'Allégorie'],
  ),
  FigureStyle(
    id: 'personnification',
    nom: 'Personnification',
    famille: FamillesFigures.analogie,
    definition:
        'Attribution de comportements, de sentiments ou de traits humains à un objet inanimé, un animal ou un élément naturel.',
    exemple:
        '« Les murs de Bicêtre suintaient l’angoisse et semblaient chuchoter le nom des anciens prisonniers. »',
    source: 'Inspiré de Victor Hugo, Le Dernier Jour d’un Condamné',
    effet:
        'Rend le décor vivant, expressif ou menaçant, et reflète souvent l’état d’âme du personnage.',
    proches: ['Allégorie', 'Métaphore'],
  ),
  FigureStyle(
    id: 'allegorie',
    nom: 'Allégorie',
    famille: FamillesFigures.analogie,
    definition:
        'Représentation concrète d’une idée abstraite (la mort, la justice, la liberté, le temps) sous les traits d’un personnage ou d’une image symbolique, souvent avec une majuscule.',
    exemple:
        '« La Mort se tenait déjà au seuil du cachot, patiente et silencieuse, attendant son heure. »',
    source: 'Inspiré de Victor Hugo, Le Dernier Jour d’un Condamné',
    effet:
        'Donne corps à une notion abstraite pour la rendre plus frappante, solennelle ou dramatique.',
    proches: ['Personnification', 'Métaphore'],
  ),

  // ── 2. OPPOSITION (5) ──────────────────────────────────────────────────────
  FigureStyle(
    id: 'antithese',
    nom: 'Antithèse',
    famille: FamillesFigures.opposition,
    definition:
        'Mise en parallèle, dans une même phrase ou un même passage, de deux mots ou de deux idées de sens contraires.',
    exemple:
        '« Moi, je suis là pour dire oui ; toi, tu es là pour dire non et pour mourir. »',
    source: 'Jean Anouilh, Antigone',
    effet:
        'Met en relief un conflit moral, psychologique ou dramatique en accusant les contrastes.',
    proches: ['Oxymore', 'Chiasme'],
  ),
  FigureStyle(
    id: 'oxymore',
    nom: 'Oxymore',
    famille: FamillesFigures.opposition,
    definition:
        'Association immédiate, dans un même groupe syntaxique, de deux termes aux sens contradictoires.',
    exemple: '« Cette obscure clarté qui tombe des étoiles. »',
    source: 'Pierre Corneille, Le Cid',
    effet:
        'Exprime une réalité complexe, troublante ou paradoxale en créant un choc sémantique bref.',
    proches: ['Antithèse', 'Paradoxe'],
  ),
  FigureStyle(
    id: 'antiphrase',
    nom: 'Antiphrase',
    famille: FamillesFigures.opposition,
    definition:
        'Emploi d’un mot ou d’une phrase dans le sens exactement opposé à ce que l’on pense véritablement, généralement dans une intention ironique.',
    exemple:
        '« Quel admirable spectacle que cette foule avide de voir tomber une tête humaine ! »',
    source: 'Inspiré de Victor Hugo, Le Dernier Jour d’un Condamné',
    effet:
        'Dénonce avec ironie une injustice, un travers ou une absurdité en prenant le lecteur à témoin.',
    proches: ['Litote', 'Paradoxe'],
  ),
  FigureStyle(
    id: 'paradoxe',
    nom: 'Paradoxe',
    famille: FamillesFigures.opposition,
    definition:
        'Énoncé qui va à l’encontre de l’opinion commune ou de la logique apparente, mais qui révèle une vérité profonde à la réflexion.',
    exemple:
        '« Antigone choisit la mort parce qu’elle aime trop la vie pour la supporter médiocre. »',
    source: 'D’après Jean Anouilh, Antigone',
    effet:
        'Surprend le lecteur, bouscule ses certitudes et l’invite à réfléchir au-delà des apparences.',
    proches: ['Oxymore', 'Antithèse'],
  ),
  FigureStyle(
    id: 'chiasme',
    nom: 'Chiasme',
    famille: FamillesFigures.opposition,
    definition:
        'Disposition croisée de termes ou de groupes grammaticaux selon le schéma symétrique AB / BA.',
    exemple: '« Il faut manger pour vivre et non pas vivre pour manger. »',
    source: 'Molière, L’Avare',
    effet:
        'Crée un effet d’équilibre mémorable qui souligne soit une opposition, soit une réciprocité.',
    proches: ['Parallélisme', 'Antithèse'],
  ),

  // ── 3. INSISTANCE & AMPLIFICATION (6) ──────────────────────────────────────
  FigureStyle(
    id: 'hyperbole',
    nom: 'Hyperbole',
    famille: FamillesFigures.insistance,
    definition:
        'Exagération volontaire dans le choix des mots pour amplifier une idée, une émotion ou une situation.',
    exemple:
        '« Ma mère poussait des cris capables de fendre les murs de toute la médina. »',
    source: 'D’après Ahmed Sefrioui, La Boîte à Merveilles',
    effet:
        'Accentue l’intensité dramatique, tragique ou comique d’une scène.',
    proches: ['Gradation', 'Litote'],
  ),
  FigureStyle(
    id: 'anaphore',
    nom: 'Anaphore',
    famille: FamillesFigures.insistance,
    definition:
        'Répétition d’un même mot ou d’un même groupe de mots en début de phrase, de proposition ou de vers successifs.',
    exemple:
        '« Condamné à mort ! Condamné à mort ! Voilà cinq semaines que j’habite avec cette pensée. »',
    source: 'Victor Hugo, Le Dernier Jour d’un Condamné',
    effet:
        'Impose un rythme obsédant, martèle une idée essentielle et renforce la charge émotionnelle.',
    proches: ['Parallélisme', 'Gradation'],
  ),
  FigureStyle(
    id: 'accumulation',
    nom: 'Accumulation',
    famille: FamillesFigures.insistance,
    definition:
        'Succession rapide et abondante de mots appartenant souvent au même champ lexical pour créer un effet de profusion ou d’envahissement.',
    exemple:
        '« Des clous, des billes de verre, des anneaux de cuivre, des boutons de nacre et des chaînes rouillées peuplaient ma boîte. »',
    source: 'D’après Ahmed Sefrioui, La Boîte à Merveilles',
    effet:
        'Traduit le foisonnement, le désordre, la richesse d’un lieu ou le trop-plein d’émotions.',
    proches: ['Énumération', 'Gradation'],
  ),
  FigureStyle(
    id: 'enumeration',
    nom: 'Énumération',
    famille: FamillesFigures.insistance,
    definition:
        'Juxtaposition ordonnée de plusieurs éléments dans une phrase, séparés par des virgules ou des conjonctions de coordination.',
    exemple:
        '« Le matin, on entendait les marchands d’eau, les tisserands, les chaudronniers et les crieurs publics. »',
    source: 'Inspiré d’Ahmed Sefrioui, La Boîte à Merveilles',
    effet:
        'Apporte précision et rythme en détaillant les composantes d’une scène ou d’une argumentation.',
    proches: ['Accumulation', 'Gradation'],
  ),
  FigureStyle(
    id: 'gradation',
    nom: 'Gradation',
    famille: FamillesFigures.insistance,
    definition:
        'Succession de termes rangés par ordre d’intensité croissante (gradation ascendante) ou décroissante (gradation descendante).',
    exemple: '« Va, cours, vole, et nous venge. »',
    source: 'Pierre Corneille, Le Cid',
    effet:
        'Crée un mouvement dynamique qui amplifie la tension dramatique ou souligne un déclin progressif.',
    proches: ['Hyperbole', 'Accumulation'],
  ),
  FigureStyle(
    id: 'pleonasme',
    nom: 'Pléonasme',
    famille: FamillesFigures.insistance,
    definition:
        'Emploi volontaire (ou parfois maladroit) de termes superflus qui répètent une idée déjà contenue dans un autre mot.',
    exemple: '« Je l’ai vu, dis-je, vu, de mes propres yeux vu. »',
    source: 'Molière, Tartuffe',
    effet:
        'Appuie avec force une affirmation, traduit l’indignation ou produit un effet comique d’insistance.',
    proches: ['Hyperbole', 'Anaphore'],
  ),

  // ── 4. ATTÉNUATION (3) ─────────────────────────────────────────────────────
  FigureStyle(
    id: 'euphemisme',
    nom: 'Euphémisme',
    famille: FamillesFigures.attenuation,
    definition:
        'Formulation adoucie d’une réalité brutale, triste, taboue ou choquante afin d’en atténuer la dureté.',
    exemple:
        '« Le vieil homme s’est éteint paisiblement avant le lever du jour. »',
    source: 'Exemple classique d’usage littéraire',
    effet:
        'Exprime la pudeur, le respect, la compassion ou parfois l’hypocrisie face à un sujet pénible.',
    proches: ['Litote', 'Périphrase'],
  ),
  FigureStyle(
    id: 'litote',
    nom: 'Litote',
    famille: FamillesFigures.attenuation,
    definition:
        'Procédé qui consiste à dire moins pour faire entendre beaucoup plus, souvent à l’aide d’une tournure négative.',
    exemple: '« Va, je ne te hais point. »',
    source: 'Pierre Corneille, Le Cid',
    effet:
        'Suggère avec retenue et élégance un sentiment très fort que le locuteur ne veut pas avouer directement.',
    proches: ['Euphémisme', 'Hyperbole'],
  ),
  FigureStyle(
    id: 'preterition',
    nom: 'Prétérition',
    famille: FamillesFigures.attenuation,
    definition:
        'Procédé rhétorique par lequel on feint de ne pas vouloir parler d’un fait tout en le mentionnant clairement.',
    exemple:
        '« Je ne vous rappellerai pas les larmes de ma fille ni l’angoisse de mes nuits sans sommeil. »',
    source: 'Inspiré de Victor Hugo, Le Dernier Jour d’un Condamné',
    effet:
        'Attire habilement l’attention du destinataire sur un argument sensible tout en affectant la discrétion.',
    proches: ['Litote', 'Antiphrase'],
  ),

  // ── 5. SUBSTITUTION (3) ────────────────────────────────────────────────────
  FigureStyle(
    id: 'metonymie',
    nom: 'Métonymie',
    famille: FamillesFigures.substitution,
    definition:
        'Remplacement d’un mot par un autre terme qui entretient avec lui un lien logique (le contenant pour le contenu, le lieu pour l’institution, l’auteur pour l’œuvre, l’instrument pour l’action).',
    exemple: '« Toute la maison retenait son souffle en écoutant les cris du premier étage. »',
    source: 'D’après Ahmed Sefrioui, La Boîte à Merveilles',
    effet:
        'Raccourcit l’expression et donne de la vivacité au récit en désignant l’essentiel par un détail lié.',
    proches: ['Synecdoque', 'Périphrase'],
  ),
  FigureStyle(
    id: 'synecdoque',
    nom: 'Synecdoque',
    famille: FamillesFigures.substitution,
    definition:
        'Variété de métonymie qui consiste à désigner le tout par la partie, la partie par le tout, ou l’objet par sa matière.',
    exemple: '« Des voiles blanches apparurent au loin sur l’horizon calme. »',
    source: 'Guy de Maupassant, Contes et nouvelles',
    effet:
        'Focalise le regard sur un détail significatif qui résume l’ensemble avec force.',
    proches: ['Métonymie', 'Périphrase'],
  ),
  FigureStyle(
    id: 'periphrase',
    nom: 'Périphrase',
    famille: FamillesFigures.substitution,
    definition:
        'Remplacement d’un mot simple par un groupe de mots qui le définit ou le caractérise de manière expressive.',
    exemple: '« La capitale spirituelle du royaume s’éveillait dans la brume matinale. »',
    source: 'Évocation de Fès dans La Boîte à Merveilles',
    effet:
        'Évite les répétitions, met en valeur une qualité particulière ou crée un effet poétique et noble.',
    proches: ['Métonymie', 'Euphémisme'],
  ),

  // ── 6. CONSTRUCTION (3) ────────────────────────────────────────────────────
  FigureStyle(
    id: 'parallelisme',
    nom: 'Parallélisme',
    famille: FamillesFigures.construction,
    definition:
        'Reprise d’une même structure syntaxique dans deux ou plusieurs phrases, propositions ou vers qui se suivent.',
    exemple:
        '« Innocente ou coupable, elle marchera droite ; vivante ou morte, elle restera fidèle à son frère. »',
    source: 'Inspiré de Jean Anouilh, Antigone',
    effet:
        'Donne de la solennité, de la clarté et un rythme équilibré au discours.',
    proches: ['Anaphore', 'Chiasme'],
  ),
  FigureStyle(
    id: 'ellipse',
    nom: 'Ellipse',
    famille: FamillesFigures.construction,
    definition:
        'Suppression volontaire d’un ou de plusieurs mots grammaticalement attendus, sans nuire à la compréhension globale de la phrase.',
    exemple: '« Heureux qui, comme Ulysse, a fait un beau voyage. »',
    source: 'Joachim Du Bellay, Les Regrets',
    effet:
        'Resserre la phrase, accélère le rythme et donne au propos une densité expressive.',
    proches: ['Parallélisme', 'Gradation'],
  ),
  FigureStyle(
    id: 'question_rhetorique',
    nom: 'Question rhétorique',
    famille: FamillesFigures.construction,
    definition:
        'Fausse question qui n’attend pas de réponse réelle, car celle-ci est évidente et déjà suggérée par le locuteur.',
    exemple:
        '« De quel droit la société retire-t-elle la vie qu’elle n’a jamais donnée ? »',
    source: 'Inspiré de Victor Hugo, Le Dernier Jour d’un Condamné',
    effet:
        'Interpelle directement le lecteur ou l’auditoire pour le convaincre et provoquer son indignation.',
    proches: ['Antiphrase', 'Anaphore'],
  ),

  // ── 7. SONORITÉS (3) ───────────────────────────────────────────────────────
  FigureStyle(
    id: 'alliteration',
    nom: 'Allitération',
    famille: FamillesFigures.sonorite,
    definition:
        'Répétition marquée d’un même son consonne (ou de consonnes proches) dans une phrase ou un vers.',
    exemple: '« Pour qui sont ces serpents qui sifflent sur vos têtes ? »',
    source: 'Jean Racine, Andromaque',
    effet:
        'Crée une harmonie imitative (ici le sifflement) et renforce la musicalité ou la violence du propos.',
    proches: ['Assonance', 'Onomatopée'],
  ),
  FigureStyle(
    id: 'assonance',
    nom: 'Assonance',
    famille: FamillesFigures.sonorite,
    definition:
        'Répétition sensible d’un même son voyelle au sein d’un vers ou d’un énoncé.',
    exemple: '« Les sanglots longs des violons de l’automne. »',
    source: 'Paul Verlaine, Poèmes saturniens',
    effet:
        'Produit une mélodie particulière, souvent douce, mélancolique ou lancinante.',
    proches: ['Allitération', 'Onomatopée'],
  ),
  FigureStyle(
    id: 'onomatopee',
    nom: 'Onomatopée',
    famille: FamillesFigures.sonorite,
    definition:
        'Mot dont la sonorité imite directement un bruit naturel, un cri d’animal ou un son mécanique.',
    exemple:
        '« Tic-tac… l’horloge de la prison égrenait sans pitié les dernières minutes avant l’aube. »',
    source: 'Exemple inspiré du Dernier Jour d’un Condamné',
    effet:
        'Rend la scène immédiatement audible et vivante en plongeant le lecteur dans l’atmosphère sonore.',
    proches: ['Allitération', 'Assonance'],
  ),
];

/// 30 termes essentiels du lexique grammatical et narratif (Collège / 3AC).
const List<TermeLexique> kLexiqueGrammatical3AC = [
  // ── GRAMMAIRE (5) ──────────────────────────────────────────────────────────
  TermeLexique(
    terme: 'Proposition subordonnée relative',
    categorie: 'Grammaire',
    definition:
        'Proposition introduite par un pronom relatif (qui, que, dont, où, lequel…) qui complète un nom ou un pronom appelé antécédent.',
    exemple: 'Le livre que tu m’as prêté est passionnant.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Proposition subordonnée circonstancielle',
    categorie: 'Grammaire',
    definition:
        'Proposition introduite par une conjonction de subordination qui précise les circonstances de l’action principale (cause, conséquence, but, temps, concession, condition).',
    exemple: 'Il révise sérieusement afin qu’il réussisse son examen.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Voix passive',
    categorie: 'Grammaire',
    definition:
        'Tournure verbale dans laquelle le sujet grammatical subit l’action exprimée par le verbe, conjugué avec l’auxiliaire être suivi du participe passé.',
    exemple: 'La lettre a été écrite par l’élève avec beaucoup de soin.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Discours indirect',
    categorie: 'Grammaire',
    definition:
        'Manière de rapporter les paroles d’autrui dans une proposition subordonnée, sans guillemets, en adaptant les pronoms, les temps verbaux et les repères spatio-temporels.',
    exemple: 'Le professeur a annoncé que la dictée aurait lieu le lendemain.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Complément d’objet direct (COD)',
    categorie: 'Grammaire',
    definition:
        'Mot ou groupe de mots relié directement au verbe transitif, sans préposition, qui répond à la question « qui ? » ou « quoi ? ».',
    exemple: 'Les élèves préparent un exposé sur la nouvelle réaliste.',
    niveau: '3AC',
  ),

  // ── CONJUGAISON (5) ────────────────────────────────────────────────────────
  TermeLexique(
    terme: 'Imparfait de l’indicatif',
    categorie: 'Conjugaison',
    definition:
        'Temps du passé employé pour décrire un décor, exprimer une habitude ou évoquer une action durable en arrière-plan d’un récit.',
    exemple: 'La pluie tombait doucement tandis que le village dormait encore.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Passé simple',
    categorie: 'Conjugaison',
    definition:
        'Temps littéraire du passé qui exprime des actions brèves, achevées et successives constituant le premier plan de la narration.',
    exemple: 'Soudain, la porte s’ouvrit et un inconnu entra dans la salle.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Plus-que-parfait',
    categorie: 'Conjugaison',
    definition:
        'Temps composé de l’indicatif qui marque une action passée antérieure à une autre action déjà située dans le passé.',
    exemple: 'Quand il arriva à la gare, le train était déjà parti.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Conditionnel présent',
    categorie: 'Conjugaison',
    definition:
        'Mode-temps qui sert à formuler une hypothèse, un souhait, une demande polie ou un futur dans le passé.',
    exemple: 'Si nous partions plus tôt, nous arriverions avant le coucher du soleil.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Subjonctif présent',
    categorie: 'Conjugaison',
    definition:
        'Mode verbal employé dans les propositions subordonnées pour exprimer le doute, la volonté, la nécessité, le but ou le sentiment.',
    exemple: 'Il faut que tu lises attentivement la consigne avant de répondre.',
    niveau: '3AC',
  ),

  // ── ORTHOGRAPHE (5) ────────────────────────────────────────────────────────
  TermeLexique(
    terme: 'Accord du participe passé',
    categorie: 'Orthographe',
    definition:
        'Règle selon laquelle le participe passé s’accorde avec le sujet avec l’auxiliaire être, et avec le COD uniquement si celui-ci est placé avant le verbe avec l’auxiliaire avoir.',
    exemple: 'Les poèmes que nous avons appris resteront dans notre mémoire.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Homophones grammaticaux',
    categorie: 'Orthographe',
    definition:
        'Mots qui se prononcent de la même façon mais n’ont ni la même orthographe ni la même nature grammaticale (a/à, et/est, son/sont, ces/ses, ou/où).',
    exemple: 'Il a rangé ses cahiers à côté de ces livres neufs.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Accord de l’adjectif qualificatif',
    categorie: 'Orthographe',
    definition:
        'L’adjectif qualificatif s’accorde toujours en genre (masculin/féminin) et en nombre (singulier/pluriel) avec le nom ou le pronom auquel il se rapporte.',
    exemple: 'De longues avenues lumineuses traversent la ville moderne.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Pluriel des noms composés',
    categorie: 'Orthographe',
    definition:
        'Dans un nom composé, seuls les noms et les adjectifs prennent généralement la marque du pluriel, selon le sens, tandis que les verbes et prépositions restent invariables.',
    exemple: 'Des chefs-d’œuvre, des porte-monnaie, des rouges-gorges.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Accentuation et tréma',
    categorie: 'Orthographe',
    definition:
        'Signes diacritiques (aigu, grave, circonflexe, tréma) qui précisent la prononciation d’une voyelle ou distinguent des homonymes.',
    exemple: 'Une héroïne naïve s’arrêta près de l’île où brillait un phare.',
    niveau: '3AC',
  ),

  // ── RÉCIT (5) ──────────────────────────────────────────────────────────────
  TermeLexique(
    terme: 'Schéma narratif',
    categorie: 'Récit',
    definition:
        'Organisation classique d’un récit en cinq étapes : situation initiale, élément perturbateur, péripéties, dénouement et situation finale.',
    exemple:
        'Dans une nouvelle policière, le meurtre constitue l’élément perturbateur qui déclenche l’enquête.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Focalisation (point de vue)',
    categorie: 'Récit',
    definition:
        'Angle de perception adopté par le narrateur : focalisation zéro (narrateur omniscient), interne (à travers un personnage) ou externe (regard neutre d’observateur).',
    exemple:
        'En focalisation interne, le lecteur ne découvre que ce que le héros voit et ressent.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Incipit',
    categorie: 'Récit',
    definition:
        'Premières phrases ou premières pages d’un roman ou d’une nouvelle, qui présentent le cadre spatio-temporel, les personnages et le ton de l’œuvre.',
    exemple:
        'Un incipit in medias res plonge immédiatement le lecteur au cœur de l’action.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Narrateur',
    categorie: 'Récit',
    definition:
        'Voix fictive qui raconte l’histoire (à ne pas confondre avec l’auteur réel). Il peut être personnage du récit (« je ») ou extérieur à l’histoire (« il/elle »).',
    exemple:
        'Dans un récit autobiographique, l’auteur, le narrateur et le personnage principal sont confondus.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Ellipse narrative',
    categorie: 'Récit',
    definition:
        'Procédé de rythme qui consiste à passer sous silence une période plus ou moins longue de l’histoire pour accélérer le récit.',
    exemple: '« Dix années s’écoulèrent sans qu’il reçût aucune nouvelle. »',
    niveau: '3AC',
  ),

  // ── ARGUMENTATION (5) ──────────────────────────────────────────────────────
  TermeLexique(
    terme: 'Thèse',
    categorie: 'Argumentation',
    definition:
        'Opinion principale ou point de vue précis que l’auteur défend et cherche à faire partager dans un texte argumentatif.',
    exemple:
        'La thèse de l’auteur est que la lecture développe l’esprit critique des jeunes.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Connecteur logique',
    categorie: 'Argumentation',
    definition:
        'Mot ou locution (d’abord, car, cependant, par conséquent, en effet…) qui relie les idées et rend visible la progression d’un raisonnement.',
    exemple: 'Le numérique facilite la recherche ; cependant, il exige de la vigilance.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Argument et exemple',
    categorie: 'Argumentation',
    definition:
        'L’argument est une raison abstraite qui justifie la thèse ; l’exemple est un fait concret, historique ou littéraire qui illustre cet argument.',
    exemple:
        'Argument : le sport renforce la cohésion. Exemple : les tournois scolaires créent des amitiés durables.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Concession',
    categorie: 'Argumentation',
    definition:
        'Stratégie argumentative consistant à reconnaître partiellement la valeur d’un argument adverse avant de le nuancer ou de le dépasser.',
    exemple:
        'Certes, les écrans offrent un accès rapide au savoir, mais rien ne remplace la profondeur d’un livre.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Réfutation',
    categorie: 'Argumentation',
    definition:
        'Démarche qui consiste à contester et à démonter la thèse adverse à l’aide de contre-arguments rigoureux.',
    exemple:
        'L’orateur réfute l’idée que la peine de mort serait dissuasive en citant des faits précis.',
    niveau: '3AC',
  ),

  // ── THÉÂTRE (5) ────────────────────────────────────────────────────────────
  TermeLexique(
    terme: 'Didascalie',
    categorie: 'Théâtre',
    definition:
        'Indication scénique écrite par le dramaturge (souvent en italique) précisant le décor, les gestes, les déplacements ou le ton des comédiens.',
    exemple: '(Il s’assoit lentement, le regard fixé sur la porte.)',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Réplique et tirade',
    categorie: 'Théâtre',
    definition:
        'Une réplique est chaque prise de parole d’un personnage ; une tirade est une longue réplique ininterrompue destinée à convaincre ou à expliquer.',
    exemple:
        'La grande tirade de Créon expose sa conception du pouvoir politique.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Monologue',
    categorie: 'Théâtre',
    definition:
        'Scène où un personnage seul sur scène s’adresse à lui-même à voix haute, dévoilant ainsi ses doutes, ses projets ou ses tourments intérieurs.',
    exemple:
        'Dans son monologue, le héros hésite entre son devoir familial et son amour.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Aparté',
    categorie: 'Théâtre',
    definition:
        'Parole prononcée par un personnage à l’intention du public seul, que les autres personnages présents sur scène sont censés ne pas entendre.',
    exemple:
        'Le valet glisse un aparté moqueur sur l’avarice de son maître.',
    niveau: '3AC',
  ),
  TermeLexique(
    terme: 'Coup de théâtre',
    categorie: 'Théâtre',
    definition:
        'Événement brusque et imprévu qui renverse totalement la situation dramatique et relance l’intrigue.',
    exemple:
        'L’arrivée inattendue du messager provoque un coup de théâtre au dernier acte.',
    niveau: '3AC',
  ),
];

/// 36 termes littéraires et culturels tirés des 3 œuvres au programme de 1ère Bac
/// (12 par œuvre : La Boîte à Merveilles, Le Dernier Jour d’un Condamné, Antigone).
const List<TermeLexique> kVocabulaireOeuvres1Bac = [
  // ── LA BOÎTE À MERVEILLES (12) ─────────────────────────────────────────────
  TermeLexique(
    terme: 'Msid',
    categorie: 'Culture & tradition',
    definition:
        'École coranique traditionnelle où les jeunes enfants apprennent à réciter le Coran et à écrire sur des planchettes en bois enduites d’argile.',
    exemple:
        'Sidi Mohammed redoute la sévérité du Msid, mais s’enthousiasme lors des préparatifs de l’Achoura.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),
  TermeLexique(
    terme: 'Fqih',
    categorie: 'Culture & tradition',
    definition:
        'Maître de l’école coranique et homme de savoir religieux, respecté dans le quartier pour sa piété et son autorité.',
    exemple:
        'Armé de sa baguette de cognassier, le fqih veille à la discipline et à la mémorisation des sourates.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),
  TermeLexique(
    terme: 'Chouafa',
    categorie: 'Culture & tradition',
    definition:
        'Voyante traditionnelle qui pratique la divination et organise des séances rituelles de musique gnaoua pour chasser les mauvais esprits.',
    exemple:
        'Kenza la Chouafa habite au rez-de-chaussée de la maison qui porte son nom, Dar Chouafa.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),
  TermeLexique(
    terme: 'Dar Chouafa',
    categorie: 'Lieu du récit',
    definition:
        'Maison traditionnelle de Fès partagée par plusieurs familles (Lalla Zoubida, Rahma, Fatma Bziouya et Kenza), véritable microcosme de la société marocaine.',
    exemple:
        'À Dar Chouafa, les rires, les disputes et les entraides rythment le quotidien des voisines.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),
  TermeLexique(
    terme: 'Bain maure (Hammam)',
    categorie: 'Culture & tradition',
    definition:
        'Établissement de bains de vapeur traditionnel, lieu d’hygiène et de sociabilité féminine que le jeune narrateur perçoit comme un espace étouffant.',
    exemple:
        'Pour l’enfant de six ans, la vapeur et le vacarme du bain maure évoquent une vision infernale.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),
  TermeLexique(
    terme: 'Mausolée (Sidi Ali Boughaleb)',
    categorie: 'Culture & tradition',
    definition:
        'Sanctuaire abritant le tombeau d’un saint vénéré, où les fidèles viennent prier et chercher réconfort ou guérison.',
    exemple:
        'Lalla Zoubida emmène son fils au mausolée de Sidi Ali Boughaleb dans l’espoir d’apaiser sa fièvre.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),
  TermeLexique(
    terme: 'Achoura',
    categorie: 'Culture & tradition',
    definition:
        'Fête religieuse et populaire célébrée le dixième jour de Mouharram, marquée par le nettoyage du Msid, les chants, les jouets et les habits neufs.',
    exemple:
        'La fête de l’Achoura illumine l’enfance de Sidi Mohammed par sa gaieté et ses couleurs.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),
  TermeLexique(
    terme: 'Kissaria',
    categorie: 'Lieu & société',
    definition:
        'Quartier commerçant couvert au cœur de la médina de Fès, renommé pour ses étoffes précieuses, ses broderies et ses vêtements de fête.',
    exemple:
        'Mâalem Abdeslem conduit sa femme et son fils à la Kissaria pour acheter des vêtements de l’Achoura.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),
  TermeLexique(
    terme: 'Roman autobiographique',
    categorie: 'Genre littéraire',
    definition:
        'Récit à la première personne inspiré des souvenirs réels de l’auteur, mais retravaillé par l’imagination et la distance poétique.',
    exemple:
        'La Boîte à Merveilles est un roman autobiographique où le narrateur adulte regarde son enfance avec tendresse.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),
  TermeLexique(
    terme: 'Solitude',
    categorie: 'Thème littéraire',
    definition:
        'Sentiment d’isolement ressenti par le narrateur enfant qui, différent de ses camarades, se réfugie dans le monde imaginaire de sa boîte.',
    exemple:
        'Dès les premières pages, Sidi Mohammed confie le poids de sa solitude face aux jeux bruyants des autres enfants.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),
  TermeLexique(
    terme: 'Merveilleux',
    categorie: 'Registre littéraire',
    definition:
        'Univers où l’imaginaire transfigure le quotidien et confère à de simples objets ordinaires un pouvoir magique et consolateur.',
    exemple:
        'Les boutons, clous et billes de la boîte deviennent, grâce au merveilleux, des trésors et des amis fidèles.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),
  TermeLexique(
    terme: 'Superstition',
    categorie: 'Thème littéraire',
    definition:
        'Croyance populaire attribuant à certains signes, mauvais yeux, amulettes ou pratiques occultes une influence directe sur le destin.',
    exemple:
        'L’entourage de Lalla Zoubida recourt souvent aux voyants et aux rituels pour conjurer le mauvais sort.',
    niveau: '1BAC',
    oeuvre: 'La Boîte à Merveilles',
  ),

  // ── LE DERNIER JOUR D’UN CONDAMNÉ (12) ─────────────────────────────────────
  TermeLexique(
    terme: 'Roman à thèse',
    categorie: 'Genre littéraire',
    definition:
        'Œuvre narrative conçue pour défendre une idée philosophique, sociale ou politique précise et convaincre le lecteur.',
    exemple:
        'Le Dernier Jour d’un Condamné est un roman à thèse engagé contre la peine de mort.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),
  TermeLexique(
    terme: 'Réquisitoire',
    categorie: 'Argumentation',
    definition:
        'Discours ou texte accusateur qui dénonce avec vigueur une injustice, une institution ou un crime moral.',
    exemple:
        'À travers le journal du prisonnier, Victor Hugo dresse un réquisitoire implacable contre l’échafaud.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),
  TermeLexique(
    terme: 'Abolitionnisme',
    categorie: 'Idées & société',
    definition:
        'Courant de pensée humaniste qui milite pour la suppression définitive de la peine de mort dans la loi.',
    exemple:
        'Dans la préface de 1832, Hugo affirme hautement son combat abolitionniste.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),
  TermeLexique(
    terme: 'Guillotine',
    categorie: 'Lexique judiciaire',
    definition:
        'Instrument d’exécution capitale par décapitation utilisé en France à partir de la Révolution, symbole de la brutalité pénale dans le roman.',
    exemple:
        'L’ombre obsédante de la guillotine hante chaque pensée du condamné jusqu’à quatre heures.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),
  TermeLexique(
    terme: 'Cachot',
    categorie: 'Lieu carcéral',
    definition:
        'Cellule étroite, sombre et humide où est enfermé le prisonnier, accentuant son isolement physique et moral.',
    exemple:
        'Sur les murs de pierre de son cachot, le condamné déchiffre les inscriptions laissées par ses prédécesseurs.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),
  TermeLexique(
    terme: 'Bicêtre',
    categorie: 'Lieu carcéral',
    definition:
        'Ancienne prison située aux portes de Paris où le condamné attend la réponse à son pourvoi en cassation pendant plusieurs semaines.',
    exemple:
        'C’est dans la cour de Bicêtre que le narrateur assiste à la scène terrifiante du ferrage des forçats.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),
  TermeLexique(
    terme: 'Conciergerie',
    categorie: 'Lieu carcéral',
    definition:
        'Prison parisienne située sur l’île de la Cité où le condamné est transféré le matin même de son exécution.',
    exemple:
        'À la Conciergerie, le condamné reçoit la dernière visite déchirante de sa petite fille Marie.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),
  TermeLexique(
    terme: 'Place de Grève',
    categorie: 'Lieu historique',
    definition:
        'Ancienne place publique de Paris (actuelle place de l’Hôtel-de-Ville) où se déroulaient les exécutions capitales devant une foule curieuse.',
    exemple:
        'Le trajet en charrette jusqu’à la place de Grève transforme la mort d’un homme en spectacle cruel.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),
  TermeLexique(
    terme: 'Pourvoi en cassation',
    categorie: 'Lexique judiciaire',
    definition:
        'Recours juridique formé devant la Cour de cassation pour faire annuler un jugement en cas d’erreur de droit.',
    exemple:
        'Le rejet de son pourvoi en cassation brise l’avant-dernier espoir du condamné.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),
  TermeLexique(
    terme: 'Ferrage des forçats',
    categorie: 'Lexique carcéral',
    definition:
        'Opération humiliante qui consiste à river au cou des bagnards des colliers de fer reliés à une longue chaîne avant leur départ pour le bagne.',
    exemple:
        'Le spectacle du ferrage des forçats plonge le condamné dans l’horreur et l’évanouissement.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),
  TermeLexique(
    terme: 'Monologue intérieur',
    categorie: 'Procédé narratif',
    definition:
        'Technique narrative qui restitue directement le flux des pensées, des souvenirs et des angoisses d’un personnage à la première personne.',
    exemple:
        'Le monologue intérieur du condamné fait partager au lecteur la torture psychologique de l’attente.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),
  TermeLexique(
    terme: 'Registre pathétique',
    categorie: 'Registre littéraire',
    definition:
        'Tonalité visant à susciter une profonde pitié et une vive émotion face à la souffrance humaine.',
    exemple:
        'La scène où Marie ne reconnaît plus son père atteint le sommet du registre pathétique.',
    niveau: '1BAC',
    oeuvre: 'Le Dernier Jour d’un Condamné',
  ),

  // ── ANTIGONE (12) ──────────────────────────────────────────────────────────
  TermeLexique(
    terme: 'Tragédie moderne',
    categorie: 'Genre théâtral',
    definition:
        'Réécriture contemporaine d’un mythe antique mêlant la fatalité tragique classique à une langue familière et à des questions modernes.',
    exemple:
        'Dans Antigone, Jean Anouilh revisite la pièce de Sophocle sous la forme d’une tragédie moderne.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
  TermeLexique(
    terme: 'Prologue',
    categorie: 'Structure théâtrale',
    definition:
        'Personnage neutre qui ouvre la pièce en présentant tous les protagonistes et en annonçant d’emblée leur destin funeste.',
    exemple:
        'Dès le lever de rideau, le Prologue avertit le public qu’Antigone va mourir.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
  TermeLexique(
    terme: 'Chœur',
    categorie: 'Structure théâtrale',
    definition:
        'Personnage unique, hérité du théâtre grec, qui commente l’action, définit le mécanisme implacable de la tragédie et tente de fléchir Créon.',
    exemple:
        'Dans sa célèbre intervention, le Chœur compare la tragédie à un ressort parfaitement tendu.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
  TermeLexique(
    terme: 'Fatalité (Fatum)',
    categorie: 'Thème tragique',
    definition:
        'Force supérieure et inéluctable qui conduit les personnages tragiques vers leur perte, quoi qu’ils entreprennent.',
    exemple:
        'Même lorsque Créon cherche à sauver sa nièce, la fatalité précipite le dénouement sanglant.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
  TermeLexique(
    terme: 'Anachronisme',
    categorie: 'Procédé stylistique',
    definition:
        'Introduction volontaire d’objets, d’expressions ou de références d’une époque moderne dans un récit situé dans l’Antiquité.',
    exemple:
        'Le café au lait, les cartes à jouer et les voitures rapides sont des anachronismes célèbres d’Antigone.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
  TermeLexique(
    terme: 'Dilemme tragique',
    categorie: 'Thème tragique',
    definition:
        'Situation sans issue où un personnage doit choisir entre deux obligations également impérieuses mais inconciliables.',
    exemple:
        'Créon fait face à un dilemme tragique : épargner sa nièce ou faire respecter l’autorité de l’État.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
  TermeLexique(
    terme: 'Raison d’État',
    categorie: 'Thème politique',
    definition:
        'Principe selon lequel l’intérêt supérieur de l’ordre public et de la cité passe avant les sentiments personnels ou la morale individuelle.',
    exemple:
        'Créon invoque la raison d’État pour justifier l’interdiction d’enterrer le corps de Polynice.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
  TermeLexique(
    terme: 'Loi divine / Loi humaine',
    categorie: 'Thème tragique',
    definition:
        'Opposition fondamentale entre les devoirs moraux et sacrés envers la famille (défendus par Antigone) et les décrets politiques du roi (incarnés par Créon).',
    exemple:
        'En recouvrant son frère de terre, Antigone place la loi morale au-dessus de la loi humaine.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
  TermeLexique(
    terme: 'Hybris (Démesure)',
    categorie: 'Notion tragique',
    definition:
        'Orgueil absolu ou refus de tout compromis qui pousse le héros tragique à dépasser les limites ordinaires de la prudence humaine.',
    exemple:
        'Par son refus obstiné du « petit bonheur », Antigone manifeste une forme d’hybris héroïque.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
  TermeLexique(
    terme: 'Catharsis',
    categorie: 'Notion tragique',
    definition:
        'Purification des passions (terreur et pitié) que ressent le spectateur devant la souffrance des héros tragiques.',
    exemple:
        'La fin solitaire de Créon suscite chez le spectateur une émotion proche de la catharsis antique.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
  TermeLexique(
    terme: 'Stichomythie',
    categorie: 'Procédé théâtral',
    definition:
        'Enchaînement rapide de répliques très courtes qui traduit un affrontement verbal vif et tendu entre deux personnages.',
    exemple:
        'Au cœur du face-à-face entre Antigone et Créon, la stichomythie accélère la confrontation.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
  TermeLexique(
    terme: 'Dénouement tragique',
    categorie: 'Structure théâtrale',
    definition:
        'Issue fatale de la pièce qui entraîne la mort des personnages principaux et laisse le survivant dans la solitude.',
    exemple:
        'La mort en chaîne d’Antigone, d’Hémon et d’Eurydice scelle le dénouement tragique de la pièce.',
    niveau: '1BAC',
    oeuvre: 'Antigone',
  ),
];
