import 'dart:convert';
import 'package:flutter/services.dart';
import 'correction_engine.dart';

enum VerbeFiltre {
  tous('Tous'),
  groupe1('1er groupe'),
  groupe2('2e groupe'),
  groupe3('3e groupe'),
  reguliers('Réguliers'),
  irreguliers('Irréguliers'),
  pronominaux('Pronominaux');

  final String label;
  const VerbeFiltre(this.label);
}

class ConjugaisonResult {
  final String infinitif;
  final int groupe; // 1, 2 ou 3 (0 = auxiliaire)
  final String auxiliaire; // 'avoir', 'être', 'avoir / être'
  final List<String> particularites;
  final Map<String, Map<String, List<String>>> modes; // Mode -> Temps -> 6 lignes (ou 3 pour impératif)
  final String participePresent;
  final String participePasse;
  final String gerondif;

  const ConjugaisonResult({
    required this.infinitif,
    required this.groupe,
    required this.auxiliaire,
    required this.particularites,
    required this.modes,
    required this.participePresent,
    required this.participePasse,
    required this.gerondif,
  });

  String get groupeLibelle {
    if (groupe == 0) return 'Auxiliaire';
    if (groupe == 1) return '1er groupe';
    if (groupe == 2) return '2e groupe';
    return '3e groupe';
  }
}

class ReverseLookupMatch {
  final String infinitif;
  final String mode;
  final String temps;
  final String forme;

  const ReverseLookupMatch({
    required this.infinitif,
    required this.mode,
    required this.temps,
    required this.forme,
  });
}

class _IrregSpec {
  final List<String> present; // 6 formes
  final String impStem; // radical imparfait (sans -ais)
  final List<String> passeSimple; // 6 formes
  final String futurStem; // radical futur (sans -ai)
  final List<String> subjPresent; // 6 formes
  final String pp; // participe passé
  final String ppres; // participe présent
  final List<String>? imperatif; // 3 formes si spécial (être, avoir, savoir, vouloir)
  final String aux;
  final List<String> notes;

  const _IrregSpec({
    required this.present,
    required this.impStem,
    required this.passeSimple,
    required this.futurStem,
    required this.subjPresent,
    required this.pp,
    required this.ppres,
    this.imperatif,
    this.aux = 'avoir',
    this.notes = const [],
  });
}

class ConjugueurService {
  static const List<String> pronoms = ['je', 'tu', 'il / elle', 'nous', 'vous', 'ils / elles'];
  static const List<String> pronomsReflexifs = ['me', 'te', 'se', 'nous', 'vous', 'se'];

  static const Set<String> _verbesEtre = {
    'aller', 'arriver', 'descendre', 'devenir', 'entrer', 'monter', 'mourir',
    'naître', 'partir', 'passer', 'rentrer', 'rester', 'retourner', 'revenir',
    'sortir', 'tomber', 'venir', 'intervenir', 'parvenir', 'survenir', 'redevenir',
    'repartir', 'ressortir', 'retomber', 'décéder', 'apparaître',
  };

  static const Set<String> _doubleAuxiliaire = {
    'monter', 'descendre', 'sortir', 'rentrer', 'passer', 'retourner',
  };

  static const Set<String> _verbes2eGroupe = {
    'finir', 'choisir', 'réussir', 'grandir', 'rougir', 'blanchir', 'noircir',
    'obéir', 'désobéir', 'punir', 'remplir', 'bâtir', 'réfléchir', 'agir',
    'réagir', 'applaudir', 'guérir', 'nourrir', 'saisir', 'fournir', 'trahir',
    'envahir', 'établir', 'rétablir', 'garantir', 'avertir', 'convertir',
    'divertir', 'investir', 'réunir', 'unir', 'définir', 'élargir', 'enrichir',
    'appauvrir', 'affaiblir', 'ralentir', 'raccourcir', 'rajeunir', 'vieillir',
    'maigrir', 'grossir', 'pâlir', 'frémir', 'gémir', 'bondir', 'franchir',
    'jaillir', 'fleurir', 'mûrir', 'pourrir', 'accomplir', 'abolir', 'démolir',
    'polir', 'salir', 'subir', 'surgir', 'tarir', 'vernir', 'vomir', 'jouir',
    'éblouir', 'épanouir', 'évanouir', 'rafraîchir', 'assombrir', 'éclaircir',
    'endurcir', 'adoucir', 'approfondir', 'arrondir', 'assourdir', 'atterrir',
    'compatir', 'dépérir', 'enfouir', 'engloutir', 'esquiver', 'fléchir',
    'gravir', 'haïr', 'languir', 'lotir', 'meurtrir', 'mincir', 'moisir',
    'mugir', 'obscurcir', 'périr', 'pétrir', 'rôtir', 'rugir', 'sévir',
    'tapir', 'ternir', 'tiédir', 'verdir',
  };

  /// Catalogue étendu de 300+ verbes courants (irréguliers + modèles 1er/2e/3e groupe).
  static final List<String> catalogueVerbes = _buildCatalogue();

  static List<String> _buildCatalogue() {
    final set = <String>{
      ..._irreguliers.keys,
      ..._verbes2eGroupe,
      // Verbes du 1er groupe très fréquents et à particularités orthographiques
      'aimer', 'parler', 'chanter', 'donner', 'penser', 'trouver', 'regarder',
      'écouter', 'travailler', 'étudier', 'jouer', 'marcher', 'arriver', 'entrer',
      'monter', 'passer', 'rester', 'tomber', 'retourner', 'rentrer', 'porter',
      'apporter', 'emporter', 'demander', 'montrer', 'laisser', 'garder', 'chercher',
      'rencontrer', 'raconter', 'expliquer', 'préparer', 'commencer', 'lancer',
      'avancer', 'placer', 'remplacer', 'annoncer', 'prononcer', 'effacer', 'forcer',
      'menacer', 'tracer', 'manger', 'changer', 'voyager', 'partager', 'nager',
      'ranger', 'bouger', 'juger', 'protéger', 'corriger', 'diriger', 'exiger',
      'négliger', 'obliger', 'plonger', 'songer', 'interroger', 'encourager',
      'payer', 'essayer', 'employer', 'nettoyer', 'appuyer', 'ennuyer', 'essuyer',
      'balayer', 'effrayer', 'appeler', 'rappeler', 'épeler', 'jeter', 'rejeter',
      'projeter', 'acheter', 'racheter', 'geler', 'congeler', 'modeler', 'peler',
      'lever', 'élever', 'enlever', 'soulever', 'mener', 'amener', 'emmener',
      'promener', 'ramener', 'peser', 'semer', 'achever', 'crever', 'préférer',
      'espérer', 'répéter', 'célébrer', 'compléter', 'considérer', 'exagérer',
      'gérer', 'libérer', 'modérer', 'opérer', 'pénétrer', 'posséder', 'révéler',
      'suggérer', 'tolérer', 'créer', 'agréer', 'suppléer', 'crier',
      'oublier', 'remercier', 'prier', 'plier', 'relier', 'confier', 'méfier',
      'vérifier', 'justifier', 'modifier', 'signifier', 'simplifier', 'multiplier',
      'continuer', 'habituer', 'situer', 'saluer', 'évaluer', 'diminuer', 'tuer',
      'louer', 'avouer', 'nouer', 'dénouer', 'secouer', 'échouer',
      'accepter', 'refuser', 'décider', 'choisir', 'proposer', 'imposer', 'opposer',
      'supposer', 'composer', 'exposer', 'déposer', 'reposer', 'poser', 'oser',
      'causer', 'accuser', 'excuser', 'amuser', 'user', 'utiliser', 'réaliser',
      'organiser', 'analyser', 'préciser', 'diviser', 'viser', 'briser', 'griser',
      'fermer', 'former', 'informer', 'transformer', 'confirmer', 'affirmer',
      'calmer', 'allumer', 'fumer', 'résumer', 'assumer', 'consommer', 'nommer',
      'compter', 'démonter', 'surmonter', 'affronter',
      'planter', 'tenter', 'présenter', 'représenter', 'inventer',
      'commenter', 'augmenter', 'fréquenter', 'orienter', 'respecter', 'inspecter',
      'exister', 'insister', 'résister', 'assister', 'persister', 'consister',
      'visiter', 'habiter', 'éviter', 'inviter', 'hésiter', 'profiter', 'mériter',
      'imiter', 'limiter', 'citer', 'réciter', 'exciter', 'agiter', 'méditer',
      'quitter', 'lutter', 'frotter', 'flotter', 'noter', 'voter', 'doter',
      'goûter', 'coûter', 'douter', 'ajouter', 'redouter', 'brouter',
      'sauver', 'laver', 'rêver', 'observer', 'conserver', 'réserver', 'préserver',
      'prouver', 'approuver', 'éprouver', 'retrouver', 'priver',
      'cultiver', 'motiver', 'activer', 'dériver', 'captiver',
      // Verbes du 3e groupe courants dérivés des modèles irréguliers
      'rendre', 'vendre', 'attendre', 'entendre', 'descendre', 'défendre', 'perdre',
      'répondre', 'correspondre', 'fondre', 'confondre', 'pendre', 'tendre', 'étendre',
      'prétendre', 'répandre', 'mordre', 'tordre', 'apprendre', 'comprendre',
      'entreprendre', 'reprendre', 'surprendre', 'permettre', 'promettre', 'admettre',
      'commettre', 'remettre', 'soumettre', 'transmettre', 'battre', 'combattre',
      'débattre', 'abattre', 'devenir', 'revenir', 'parvenir', 'intervenir', 'prévenir',
      'souvenir', 'convenir', 'obtenir', 'retenir', 'maintenir', 'contenir', 'appartenir',
      'soutenir', 'entretenir', 'découvrir', 'recouvrir', 'rouvrir', 'offrir', 'souffrir',
      'cueillir', 'accueillir', 'recueillir', 'mentir', 'sentir', 'consentir', 'pressentir',
      'ressentir', 'servir', 'desservir', 'dormir', 'endormir', 'sortir', 'ressortir',
      'partir', 'repartir', 'conduire', 'produire', 'traduire', 'construire', 'détruire',
      'instruire', 'introduire', 'réduire', 'séduire', 'cuire', 'nuire', 'luire',
      'craindre', 'plaindre', 'contraindre', 'peindre', 'éteindre', 'atteindre',
      'feindre', 'teindre', 'joindre', 'rejoindre', 'adjoindre', 'décrire', 'inscrire',
      'prescrire', 'transcrire', 'relire', 'élire', 'interdire', 'prédire', 'médire',
      'contredire', 'satisfaire', 'défaire', 'refaire', 'revoir', 'prévoir', 'entrevoir',
      'apercevoir', 'concevoir', 'décevoir', 'percevoir', 'recevoir', 'reconnaître',
      'paraître', 'apparaître', 'disparaître', 'comparaître', 'renaître', 'survivre',
      'poursuivre', 'résoudre', 'absoudre', 'conclure', 'exclure', 'inclure',
      'sourire', 'suffire', 'confire', 'courir', 'parcourir', 'secourir', 'accourir',
      'concourir', 'discourir', 'recourir', 'acquérir', 'conquérir', 'requérir',
      'valoir', 'équivaloir', 'prévaloir', 'falloir', 'pleuvoir',
      // Pronominaux fréquents
      'se lever', 'se laver', 'se souvenir', 'se taire', 's’asseoir', 'se rendre',
      'se battre', 'se plaindre', 'se conduire', 's’appeler', 'se promener',
    };
    final list = set.toList()..sort();
    return list;
  }

  static final Map<String, _IrregSpec> _irreguliers = {
    'être': const _IrregSpec(
      present: ['suis', 'es', 'est', 'sommes', 'êtes', 'sont'],
      impStem: 'ét',
      passeSimple: ['fus', 'fus', 'fut', 'fûmes', 'fûtes', 'furent'],
      futurStem: 'ser',
      subjPresent: ['sois', 'sois', 'soit', 'soyons', 'soyez', 'soient'],
      pp: 'été',
      ppres: 'étant',
      imperatif: ['sois', 'soyons', 'soyez'],
      aux: 'avoir',
      notes: ['Auxiliaire essentiel', 'Participe passé invariable (été)'],
    ),
    'avoir': const _IrregSpec(
      present: ['ai', 'as', 'a', 'avons', 'avez', 'ont'],
      impStem: 'av',
      passeSimple: ['eus', 'eus', 'eut', 'eûmes', 'eûtes', 'eurent'],
      futurStem: 'aur',
      subjPresent: ['aie', 'aies', 'ait', 'ayons', 'ayez', 'aient'],
      pp: 'eu',
      ppres: 'ayant',
      imperatif: ['aie', 'ayons', 'ayez'],
      aux: 'avoir',
      notes: ['Auxiliaire essentiel', 'Subjonctif irrégulier'],
    ),
    'aller': const _IrregSpec(
      present: ['vais', 'vas', 'va', 'allons', 'allez', 'vont'],
      impStem: 'all',
      passeSimple: ['allai', 'allas', 'alla', 'allâmes', 'allâtes', 'allèrent'],
      futurStem: 'ir',
      subjPresent: ['aille', 'ailles', 'aille', 'allions', 'alliez', 'aillent'],
      pp: 'allé',
      ppres: 'allant',
      imperatif: ['va', 'allons', 'allez'],
      aux: 'être',
      notes: ['Seul verbe en -er du 3e groupe', 'Se conjugue avec être'],
    ),
    'faire': const _IrregSpec(
      present: ['fais', 'fais', 'fait', 'faisons', 'faites', 'font'],
      impStem: 'fais',
      passeSimple: ['fis', 'fis', 'fit', 'fîmes', 'fîtes', 'firent'],
      futurStem: 'fer',
      subjPresent: ['fasse', 'fasses', 'fasse', 'fassions', 'fassiez', 'fassent'],
      pp: 'fait',
      ppres: 'faisant',
      notes: ['Vous faites (2e pers. pl.)', 'Subjonctif : que je fasse'],
    ),
    'dire': const _IrregSpec(
      present: ['dis', 'dis', 'dit', 'disons', 'dites', 'disent'],
      impStem: 'dis',
      passeSimple: ['dis', 'dis', 'dit', 'dîmes', 'dîtes', 'dirent'],
      futurStem: 'dir',
      subjPresent: ['dise', 'dises', 'dise', 'disions', 'disiez', 'disent'],
      pp: 'dit',
      ppres: 'disant',
      notes: ['Vous dites (exception au présent et à l’impératif)'],
    ),
    'pouvoir': const _IrregSpec(
      present: ['peux', 'peux', 'peut', 'pouvons', 'pouvez', 'peuvent'],
      impStem: 'pouv',
      passeSimple: ['pus', 'pus', 'put', 'pûmes', 'pûtes', 'purent'],
      futurStem: 'pourr',
      subjPresent: ['puisse', 'puisses', 'puisse', 'puissions', 'puissiez', 'puissent'],
      pp: 'pu',
      ppres: 'pouvant',
      imperatif: ['—', '—', '—'],
      notes: ['Pas d’impératif', 'Participe passé invariable (pu)', '2 r au futur (pourrai)'],
    ),
    'vouloir': const _IrregSpec(
      present: ['veux', 'veux', 'veut', 'voulons', 'voulez', 'veulent'],
      impStem: 'voul',
      passeSimple: ['voulus', 'voulus', 'voulut', 'voulûmes', 'voulûtes', 'voulurent'],
      futurStem: 'voudr',
      subjPresent: ['veuille', 'veuilles', 'veuille', 'voulions', 'vouliez', 'veuillent'],
      pp: 'voulu',
      ppres: 'voulant',
      imperatif: ['veuille', 'veuillons', 'veuillez'],
      notes: ['Impératif de politesse : veuillez'],
    ),
    'savoir': const _IrregSpec(
      present: ['sais', 'sais', 'sait', 'savons', 'savez', 'savent'],
      impStem: 'sav',
      passeSimple: ['sus', 'sus', 'sut', 'sûmes', 'sûtes', 'surent'],
      futurStem: 'saur',
      subjPresent: ['sache', 'saches', 'sache', 'sachions', 'sachiez', 'sachent'],
      pp: 'su',
      ppres: 'sachant',
      imperatif: ['sache', 'sachons', 'sachez'],
      notes: ['Impératif formé sur le subjonctif : sache, sachons, sachez'],
    ),
    'devoir': const _IrregSpec(
      present: ['dois', 'dois', 'doit', 'devons', 'devez', 'doivent'],
      impStem: 'dev',
      passeSimple: ['dus', 'dus', 'dut', 'dûmes', 'dûtes', 'durent'],
      futurStem: 'devr',
      subjPresent: ['doive', 'doives', 'doive', 'devions', 'deviez', 'doivent'],
      pp: 'dû',
      ppres: 'devant',
      notes: ['Accent circonflexe au masc. sing. : dû (mais due, dus, dues)'],
    ),
    'voir': const _IrregSpec(
      present: ['vois', 'vois', 'voit', 'voyons', 'voyez', 'voient'],
      impStem: 'voy',
      passeSimple: ['vis', 'vis', 'vit', 'vîmes', 'vîtes', 'virent'],
      futurStem: 'verr',
      subjPresent: ['voie', 'voies', 'voie', 'voyions', 'voyiez', 'voient'],
      pp: 'vu',
      ppres: 'voyant',
      notes: ['2 r au futur : je verrai'],
    ),
    'venir': const _IrregSpec(
      present: ['viens', 'viens', 'vient', 'venons', 'venez', 'viennent'],
      impStem: 'ven',
      passeSimple: ['vins', 'vins', 'vint', 'vînmes', 'vîntes', 'vinrent'],
      futurStem: 'viendr',
      subjPresent: ['vienne', 'viennes', 'vienne', 'venions', 'veniez', 'viennent'],
      pp: 'venu',
      ppres: 'venant',
      aux: 'être',
      notes: ['Passé simple en -in- : je vins, nous vînmes', 'Auxiliaire être'],
    ),
    'tenir': const _IrregSpec(
      present: ['tiens', 'tiens', 'tient', 'tenons', 'tenez', 'tiennent'],
      impStem: 'ten',
      passeSimple: ['tins', 'tins', 'tint', 'tînmes', 'tîntes', 'tinrent'],
      futurStem: 'tiendr',
      subjPresent: ['tienne', 'tiennes', 'tienne', 'tenions', 'teniez', 'tiennent'],
      pp: 'tenu',
      ppres: 'tenant',
      notes: ['Passé simple en -in- : je tins, nous tînmes'],
    ),
    'prendre': const _IrregSpec(
      present: ['prends', 'prends', 'prend', 'prenons', 'prenez', 'prennent'],
      impStem: 'pren',
      passeSimple: ['pris', 'pris', 'prit', 'prîmes', 'prîtes', 'prirent'],
      futurStem: 'prendr',
      subjPresent: ['prenne', 'prennes', 'prenne', 'prenions', 'preniez', 'prennent'],
      pp: 'pris',
      ppres: 'prenant',
      notes: ['Pas de d au pluriel : nous prenons, ils prennent'],
    ),
    'mettre': const _IrregSpec(
      present: ['mets', 'mets', 'met', 'mettons', 'mettez', 'mettent'],
      impStem: 'mett',
      passeSimple: ['mis', 'mis', 'mit', 'mîmes', 'mîtes', 'mirent'],
      futurStem: 'mettr',
      subjPresent: ['mette', 'mettes', 'mette', 'mettions', 'mettiez', 'mettent'],
      pp: 'mis',
      ppres: 'mettant',
      notes: ['Un seul t au singulier du présent : je mets, il met'],
    ),
    'partir': const _IrregSpec(
      present: ['pars', 'pars', 'part', 'partons', 'partez', 'partent'],
      impStem: 'part',
      passeSimple: ['partis', 'partis', 'partit', 'partîmes', 'partîtes', 'partirent'],
      futurStem: 'partir',
      subjPresent: ['parte', 'partes', 'parte', 'partions', 'partiez', 'partent'],
      pp: 'parti',
      ppres: 'partant',
      aux: 'être',
      notes: ['Auxiliaire être'],
    ),
    'sortir': const _IrregSpec(
      present: ['sors', 'sors', 'sort', 'sortons', 'sortez', 'sortent'],
      impStem: 'sort',
      passeSimple: ['sortis', 'sortis', 'sortit', 'sortîmes', 'sortîtes', 'sortirent'],
      futurStem: 'sortir',
      subjPresent: ['sorte', 'sortes', 'sorte', 'sortions', 'sortiez', 'sortent'],
      pp: 'sorti',
      ppres: 'sortant',
      aux: 'être',
      notes: ['Double auxiliaire : être (intransitif) / avoir (avec COD)'],
    ),
    'dormir': const _IrregSpec(
      present: ['dors', 'dors', 'dort', 'dormons', 'dormez', 'dorment'],
      impStem: 'dorm',
      passeSimple: ['dormis', 'dormis', 'dormit', 'dormîmes', 'dormîtes', 'dormirent'],
      futurStem: 'dormir',
      subjPresent: ['dorme', 'dormes', 'dorme', 'dormions', 'dormiez', 'dorment'],
      pp: 'dormi',
      ppres: 'dormant',
      notes: ['Perd le m au singulier du présent : je dors'],
    ),
    'servir': const _IrregSpec(
      present: ['sers', 'sers', 'sert', 'servons', 'servez', 'servent'],
      impStem: 'serv',
      passeSimple: ['servis', 'servis', 'servit', 'servîmes', 'servîtes', 'servirent'],
      futurStem: 'servir',
      subjPresent: ['serve', 'serves', 'serve', 'servions', 'serviez', 'servent'],
      pp: 'servi',
      ppres: 'servant',
    ),
    'sentir': const _IrregSpec(
      present: ['sens', 'sens', 'sent', 'sentons', 'sentez', 'sentent'],
      impStem: 'sent',
      passeSimple: ['sentis', 'sentis', 'sentit', 'sentîmes', 'sentîtes', 'sentirent'],
      futurStem: 'sentir',
      subjPresent: ['sente', 'sentes', 'sente', 'sentions', 'sentiez', 'sentent'],
      pp: 'senti',
      ppres: 'sentant',
    ),
    'ouvrir': const _IrregSpec(
      present: ['ouvre', 'ouvres', 'ouvre', 'ouvrons', 'ouvrez', 'ouvrent'],
      impStem: 'ouvr',
      passeSimple: ['ouvris', 'ouvris', 'ouvrit', 'ouvrîmes', 'ouvrîtes', 'ouvrirent'],
      futurStem: 'ouvrir',
      subjPresent: ['ouvre', 'ouvres', 'ouvre', 'ouvrions', 'ouvriez', 'ouvrent'],
      pp: 'ouvert',
      ppres: 'ouvrant',
      notes: ['Présent comme le 1er groupe (-e, -es, -e)', 'Participe passé : ouvert'],
    ),
    'courir': const _IrregSpec(
      present: ['cours', 'cours', 'court', 'courons', 'courez', 'courent'],
      impStem: 'cour',
      passeSimple: ['courus', 'courus', 'courut', 'courûmes', 'courûtes', 'coururent'],
      futurStem: 'courr',
      subjPresent: ['coure', 'coures', 'coure', 'courions', 'couriez', 'courent'],
      pp: 'couru',
      ppres: 'courant',
      notes: ['2 r au futur : je courrai'],
    ),
    'mourir': const _IrregSpec(
      present: ['meurs', 'meurs', 'meurt', 'mourons', 'mourez', 'meurent'],
      impStem: 'mour',
      passeSimple: ['mourus', 'mourus', 'mourut', 'mourûmes', 'mourûtes', 'moururent'],
      futurStem: 'mourr',
      subjPresent: ['meure', 'meures', 'meure', 'mourions', 'mouriez', 'meurent'],
      pp: 'mort',
      ppres: 'mourant',
      aux: 'être',
      notes: ['2 r au futur : je mourrai', 'Auxiliaire être'],
    ),
    'naître': const _IrregSpec(
      present: ['nais', 'nais', 'naît', 'naissons', 'naissez', 'naissent'],
      impStem: 'naiss',
      passeSimple: ['naquis', 'naquis', 'naquit', 'naquîmes', 'naquîtes', 'naquirent'],
      futurStem: 'naîtr',
      subjPresent: ['naisse', 'naisses', 'naisse', 'naissions', 'naissiez', 'naissent'],
      pp: 'né',
      ppres: 'naissant',
      aux: 'être',
      notes: ['Passé simple irrégulier : je naquis', 'Auxiliaire être'],
    ),
    'connaître': const _IrregSpec(
      present: ['connais', 'connais', 'connaît', 'connaissons', 'connaissez', 'connaissent'],
      impStem: 'connaiss',
      passeSimple: ['connus', 'connus', 'connut', 'connûmes', 'connûtes', 'connurent'],
      futurStem: 'connaîtr',
      subjPresent: ['connaisse', 'connaisses', 'connaisse', 'connaissions', 'connaissiez', 'connaissent'],
      pp: 'connu',
      ppres: 'connaissant',
      notes: ['Accent circonflexe devant t : il connaît'],
    ),
    'écrire': const _IrregSpec(
      present: ['écris', 'écris', 'écrit', 'écrivons', 'écrivez', 'écrivent'],
      impStem: 'écriv',
      passeSimple: ['écrivis', 'écrivis', 'écrivit', 'écrivîmes', 'écrivîtes', 'écrivirent'],
      futurStem: 'écrir',
      subjPresent: ['écrive', 'écrives', 'écrive', 'écrivions', 'écriviez', 'écrivent'],
      pp: 'écrit',
      ppres: 'écrivant',
    ),
    'lire': const _IrregSpec(
      present: ['lis', 'lis', 'lit', 'lisons', 'lisez', 'lisent'],
      impStem: 'lis',
      passeSimple: ['lus', 'lus', 'lut', 'lûmes', 'lûtes', 'lurent'],
      futurStem: 'lir',
      subjPresent: ['lise', 'lises', 'lise', 'lisions', 'lisiez', 'lisent'],
      pp: 'lu',
      ppres: 'lisant',
    ),
    'boire': const _IrregSpec(
      present: ['bois', 'bois', 'boit', 'buvons', 'buvez', 'boivent'],
      impStem: 'buv',
      passeSimple: ['bus', 'bus', 'but', 'bûmes', 'bûtes', 'burent'],
      futurStem: 'boir',
      subjPresent: ['boive', 'boives', 'boive', 'buvions', 'buviez', 'boivent'],
      pp: 'bu',
      ppres: 'buvant',
    ),
    'croire': const _IrregSpec(
      present: ['crois', 'crois', 'croit', 'croyons', 'croyez', 'croient'],
      impStem: 'croy',
      passeSimple: ['crus', 'crus', 'crut', 'crûmes', 'crûtes', 'crurent'],
      futurStem: 'croir',
      subjPresent: ['croie', 'croies', 'croie', 'croyions', 'croyiez', 'croient'],
      pp: 'cru',
      ppres: 'croyant',
    ),
    'vivre': const _IrregSpec(
      present: ['vis', 'vis', 'vit', 'vivons', 'vivez', 'vivent'],
      impStem: 'viv',
      passeSimple: ['vécus', 'vécus', 'vécut', 'vécûmes', 'vécûtes', 'vécurent'],
      futurStem: 'vivr',
      subjPresent: ['vive', 'vives', 'vive', 'vivions', 'viviez', 'vivent'],
      pp: 'vécu',
      ppres: 'vivant',
      notes: ['Passé simple irrégulier : je vécus'],
    ),
    'suivre': const _IrregSpec(
      present: ['suis', 'suis', 'suit', 'suivons', 'suivez', 'suivent'],
      impStem: 'suiv',
      passeSimple: ['suivis', 'suivis', 'suivit', 'suivîmes', 'suivîtes', 'suivirent'],
      futurStem: 'suivr',
      subjPresent: ['suive', 'suives', 'suive', 'suivions', 'suiviez', 'suivent'],
      pp: 'suivi',
      ppres: 'suivant',
    ),
    'rire': const _IrregSpec(
      present: ['ris', 'ris', 'rit', 'rions', 'riez', 'rient'],
      impStem: 'ri',
      passeSimple: ['ris', 'ris', 'rit', 'rîmes', 'rîtes', 'rirent'],
      futurStem: 'rir',
      subjPresent: ['rie', 'ries', 'rie', 'riions', 'riiez', 'rient'],
      pp: 'ri',
      ppres: 'riant',
      notes: ['Participe passé invariable (ri)'],
    ),
    'envoyer': const _IrregSpec(
      present: ['envoie', 'envoies', 'envoie', 'envoyons', 'envoyez', 'envoient'],
      impStem: 'envoy',
      passeSimple: ['envoyai', 'envoyas', 'envoya', 'envoyâmes', 'envoyâtes', 'envoyèrent'],
      futurStem: 'enverr',
      subjPresent: ['envoie', 'envoies', 'envoie', 'envoyions', 'envoyiez', 'envoient'],
      pp: 'envoyé',
      ppres: 'envoyant',
      notes: ['Verbe du 1er groupe à futur irrégulier : j’enverrai'],
    ),
    'recevoir': const _IrregSpec(
      present: ['reçois', 'reçois', 'reçoit', 'recevons', 'recevez', 'reçoivent'],
      impStem: 'recev',
      passeSimple: ['reçus', 'reçus', 'reçut', 'reçûmes', 'reçûtes', 'reçurent'],
      futurStem: 'recevr',
      subjPresent: ['reçoive', 'reçoives', 'reçoive', 'recevions', 'receviez', 'reçoivent'],
      pp: 'reçu',
      ppres: 'recevant',
      notes: ['Cédille (ç) devant o et u'],
    ),
    'asseoir': const _IrregSpec(
      present: ['assieds', 'assieds', 'assied', 'asseyons', 'asseyez', 'asseyent'],
      impStem: 'assey',
      passeSimple: ['assis', 'assis', 'assit', 'assîmes', 'assîtes', 'assirent'],
      futurStem: 'assiér',
      subjPresent: ['asseye', 'asseyes', 'asseye', 'asseyions', 'asseyiez', 'asseyent'],
      pp: 'assis',
      ppres: 'asseyant',
      notes: ['Deux conjugaisons admises (j’assieds ou j’assois)'],
    ),
    'taire': const _IrregSpec(
      present: ['tais', 'tais', 'tait', 'taisons', 'taisez', 'taisent'],
      impStem: 'tais',
      passeSimple: ['tus', 'tus', 'tut', 'tûmes', 'tûtes', 'turent'],
      futurStem: 'tair',
      subjPresent: ['taise', 'taises', 'taise', 'taisions', 'taisiez', 'taisent'],
      pp: 'tu',
      ppres: 'taisant',
    ),
    'plaire': const _IrregSpec(
      present: ['plais', 'plais', 'plaît', 'plaisons', 'plaisez', 'plaisent'],
      impStem: 'plais',
      passeSimple: ['plus', 'plus', 'plut', 'plûmes', 'plûtes', 'plurent'],
      futurStem: 'plair',
      subjPresent: ['plaise', 'plaises', 'plaise', 'plaisions', 'plaisiez', 'plaisent'],
      pp: 'plu',
      ppres: 'plaisant',
    ),
    'valoir': const _IrregSpec(
      present: ['vaux', 'vaux', 'vaut', 'valons', 'valez', 'valent'],
      impStem: 'val',
      passeSimple: ['valus', 'valus', 'valut', 'valûmes', 'valûtes', 'valurent'],
      futurStem: 'vaudr',
      subjPresent: ['vaille', 'vailles', 'vaille', 'valions', 'valiez', 'vaillent'],
      pp: 'valu',
      ppres: 'valant',
    ),
    'résoudre': const _IrregSpec(
      present: ['résous', 'résous', 'résout', 'résolvons', 'résolvez', 'résolvent'],
      impStem: 'résolv',
      passeSimple: ['résolus', 'résolus', 'résolut', 'résolûmes', 'résolûtes', 'résolurent'],
      futurStem: 'résoudr',
      subjPresent: ['résolve', 'résolves', 'résolve', 'résolvions', 'résolviez', 'résolvent'],
      pp: 'résolu',
      ppres: 'résolvant',
    ),
    'vaincre': const _IrregSpec(
      present: ['vaincs', 'vaincs', 'vainc', 'vainquons', 'vainquez', 'vainquent'],
      impStem: 'vainqu',
      passeSimple: ['vainquis', 'vainquis', 'vainquit', 'vainquîmes', 'vainquîtes', 'vainquirent'],
      futurStem: 'vaincr',
      subjPresent: ['vainque', 'vainques', 'vainque', 'vainquions', 'vainquiez', 'vainquent'],
      pp: 'vaincu',
      ppres: 'vainquant',
      notes: ['Pas de t à la 3e pers. sing. : il vainc'],
    ),
    'acquérir': const _IrregSpec(
      present: ['acquiers', 'acquiers', 'acquiert', 'acquérons', 'acquérez', 'acquièrent'],
      impStem: 'acquér',
      passeSimple: ['acquis', 'acquis', 'acquit', 'acquîmes', 'acquîtes', 'acquirent'],
      futurStem: 'acquerr',
      subjPresent: ['acquière', 'acquières', 'acquière', 'acquérions', 'acquériez', 'acquièrent'],
      pp: 'acquis',
      ppres: 'acquérant',
    ),
    'conclure': const _IrregSpec(
      present: ['conclus', 'conclus', 'conclut', 'concluons', 'concluez', 'concluent'],
      impStem: 'conclu',
      passeSimple: ['conclus', 'conclus', 'conclut', 'conclûmes', 'conclûtes', 'conclurent'],
      futurStem: 'conclur',
      subjPresent: ['conclue', 'conclues', 'conclue', 'concluions', 'concluiez', 'concluent'],
      pp: 'conclu',
      ppres: 'concluant',
    ),
    'falloir': const _IrregSpec(
      present: ['—', '—', 'faut', '—', '—', '—'],
      impStem: 'fall',
      passeSimple: ['—', '—', 'fallut', '—', '—', '—'],
      futurStem: 'faudr',
      subjPresent: ['—', '—', 'faille', '—', '—', '—'],
      pp: 'fallu',
      ppres: '—',
      imperatif: ['—', '—', '—'],
      notes: ['Verbe impersonnel (uniquement « il »)'],
    ),
    'pleuvoir': const _IrregSpec(
      present: ['—', '—', 'pleut', '—', '—', '—'],
      impStem: 'pleuv',
      passeSimple: ['—', '—', 'plut', '—', '—', '—'],
      futurStem: 'pleuvr',
      subjPresent: ['—', '—', 'pleuve', '—', '—', '—'],
      pp: 'plu',
      ppres: 'pleuvant',
      imperatif: ['—', '—', '—'],
      notes: ['Verbe impersonnel (uniquement « il »)'],
    ),
  };

  /// Conjugue un verbe français (infinitif simple ou pronominal) à tous les modes et temps.
  static ConjugaisonResult? conjuguer(String rawInput) {
    final cleaned = rawInput.trim().toLowerCase().replaceAll("’", "'");
    if (cleaned.length < 3) return null;

    bool isPronominal = false;
    String base = cleaned;
    if (cleaned.startsWith('se ')) {
      isPronominal = true;
      base = cleaned.substring(3).trim();
    } else if (cleaned.startsWith("s'")) {
      isPronominal = true;
      base = cleaned.substring(2).trim();
    }

    final spec = _resolveSpec(base);
    if (spec == null) return null;

    final int groupe = _detectGroupe(base);
    final String aux = isPronominal
        ? 'être'
        : (_doubleAuxiliaire.contains(base) ? 'avoir / être' : spec.aux);
    final String auxUsed = isPronominal ? 'être' : (spec.aux == 'être' ? 'être' : 'avoir');

    final notes = <String>[
      ...spec.notes,
      if (isPronominal) 'Verbe pronominal : toujours conjugué avec l’auxiliaire être aux temps composés',
    ];

    final bool impersonnel = base == 'falloir' || base == 'pleuvoir';

    // Temps simples
    final present = spec.present;
    final imparfait = _buildImparfait(spec.impStem, impersonnel);
    final passeSimple = spec.passeSimple;
    final futur = _buildFutur(spec.futurStem, impersonnel);
    final condPresent = _buildConditionnel(spec.futurStem, impersonnel);
    final subjPresent = spec.subjPresent;
    final subjImparfait = _buildSubjImparfait(passeSimple, impersonnel);

    // Impératif présent (3 formes : tu, nous, vous)
    List<String> impPresent;
    if (spec.imperatif != null) {
      impPresent = spec.imperatif!;
    } else {
      String tuForm = present[1];
      if ((groupe == 1 || base.endsWith('ouvrir') || base.endsWith('offrir') || base.endsWith('cueillir')) &&
          tuForm.endsWith('es')) {
        tuForm = tuForm.substring(0, tuForm.length - 1);
      }
      impPresent = [tuForm, present[3], present[4]];
    }

    // Temps composés
    final auxSpec = auxUsed == 'être' ? _irreguliers['être']! : _irreguliers['avoir']!;
    final pp = spec.pp;
    final passeCompose = _buildCompose(auxSpec.present, pp, isPronominal, auxUsed == 'être', impersonnel);
    final plusQueParfait = _buildCompose(_buildImparfait(auxSpec.impStem, false), pp, isPronominal, auxUsed == 'être', impersonnel);
    final passeAnterieur = _buildCompose(auxSpec.passeSimple, pp, isPronominal, auxUsed == 'être', impersonnel);
    final futurAnterieur = _buildCompose(_buildFutur(auxSpec.futurStem, false), pp, isPronominal, auxUsed == 'être', impersonnel);
    final condPasse = _buildCompose(_buildConditionnel(auxSpec.futurStem, false), pp, isPronominal, auxUsed == 'être', impersonnel);
    final subjPasse = _buildCompose(auxSpec.subjPresent, pp, isPronominal, auxUsed == 'être', impersonnel);
    final subjPqp = _buildCompose(_buildSubjImparfait(auxSpec.passeSimple, false), pp, isPronominal, auxUsed == 'être', impersonnel);
    final impPasse = impersonnel
        ? ['—', '—', '—']
        : [
            '${auxSpec.imperatif![0]} $pp',
            '${auxSpec.imperatif![1]} $pp${auxUsed == 'être' ? '(s)' : ''}',
            '${auxSpec.imperatif![2]} $pp${auxUsed == 'être' ? '(s)' : ''}',
          ];

    return ConjugaisonResult(
      infinitif: isPronominal ? _formatPronominalInfinitif(base) : base,
      groupe: groupe,
      auxiliaire: aux,
      particularites: notes,
      participePresent: spec.ppres,
      participePasse: pp,
      gerondif: spec.ppres == '—' ? '—' : 'en ${spec.ppres}',
      modes: {
        'Indicatif': {
          'Présent': _formatLines(present, isPronominal, impersonnel),
          'Imparfait': _formatLines(imparfait, isPronominal, impersonnel),
          'Passé simple': _formatLines(passeSimple, isPronominal, impersonnel),
          'Futur simple': _formatLines(futur, isPronominal, impersonnel),
          'Passé composé': _formatLines(passeCompose, isPronominal, impersonnel),
          'Plus-que-parfait': _formatLines(plusQueParfait, isPronominal, impersonnel),
          'Passé antérieur': _formatLines(passeAnterieur, isPronominal, impersonnel),
          'Futur antérieur': _formatLines(futurAnterieur, isPronominal, impersonnel),
        },
        'Subjonctif': {
          'Présent': _formatLines(subjPresent, isPronominal, impersonnel, subjonctif: true),
          'Imparfait': _formatLines(subjImparfait, isPronominal, impersonnel, subjonctif: true),
          'Passé': _formatLines(subjPasse, isPronominal, impersonnel, subjonctif: true),
          'Plus-que-parfait': _formatLines(subjPqp, isPronominal, impersonnel, subjonctif: true),
        },
        'Conditionnel': {
          'Présent': _formatLines(condPresent, isPronominal, impersonnel),
          'Passé': _formatLines(condPasse, isPronominal, impersonnel),
        },
        'Impératif': {
          'Présent': isPronominal
              ? [
                  '${impPresent[0]}-toi',
                  '${impPresent[1]}-nous',
                  '${impPresent[2]}-vous',
                ]
              : impPresent,
          'Passé': impPasse,
        },
      },
    );
  }

  static String _formatPronominalInfinitif(String base) {
    return _startsWithVowelOrH(base) ? 's’$base' : 'se $base';
  }

  static int _detectGroupe(String base) {
    if (base == 'être' || base == 'avoir') return 0;
    if (base == 'aller') return 3;
    if (base.endsWith('er')) return 1;
    if (_verbes2eGroupe.contains(base)) return 2;
    if (base.endsWith('ir') &&
        !_irreguliers.containsKey(base) &&
        _tryDerivedIrregular(base) == null) {
      return 2;
    }
    return 3;
  }

  static _IrregSpec? _resolveSpec(String base) {
    // 1. Irrégulier direct
    if (_irreguliers.containsKey(base)) {
      return _irreguliers[base];
    }

    // 2. Dérivé par préfixe d'un irrégulier connu (ex: comprendre -> prendre, revenir -> venir, inscrire -> écrire...)
    final derived = _tryDerivedIrregular(base);
    if (derived != null) return derived;

    // 3. Modèles réguliers du 3e groupe (-uire, -aindre/-eindre/-oindre, -dre, -battre)
    final pattern3 = _tryThirdGroupPattern(base);
    if (pattern3 != null) return pattern3;

    // 4. 2e groupe (-ir en -issant) : tous les verbes en -ir non irréguliers
    if (_verbes2eGroupe.contains(base) || (base.endsWith('ir') && base.length >= 4)) {
      final stem = base.substring(0, base.length - 2);
      return _IrregSpec(
        present: ['${stem}is', '${stem}is', '${stem}it', '${stem}issons', '${stem}issez', '${stem}issent'],
        impStem: '${stem}iss',
        passeSimple: ['${stem}is', '${stem}is', '${stem}it', '$stemîmes', '$stemîtes', '${stem}irent'],
        futurStem: base,
        subjPresent: ['${stem}isse', '${stem}isses', '${stem}isse', '${stem}issions', '${stem}issiez', '${stem}issent'],
        pp: '${stem}i',
        ppres: '${stem}issant',
        aux: _verbesEtre.contains(base) ? 'être' : 'avoir',
        notes: ['Verbe régulier du 2e groupe (-issant)'],
      );
    }

    // 5. 1er groupe (-er) avec règles orthographiques (-cer, -ger, -yer, -eler, -eter, e_er, é_er)
    if (base.endsWith('er') && base.length >= 4) {
      return _buildFirstGroupSpec(base);
    }

    return null;
  }

  static _IrregSpec? _tryDerivedIrregular(String base) {
    const families = [
      'prendre', 'mettre', 'venir', 'tenir', 'ouvrir', 'offrir', 'souffrir',
      'courir', 'écrire', 'crire', 'dire', 'faire', 'voir', 'connaître', 'paraître',
      'naître', 'vivre', 'suivre', 'rire', 'lire', 'partir', 'sortir',
      'dormir', 'servir', 'sentir', 'mentir', 'recevoir', 'cevoir', 'clure', 'quérir',
      'valoir', 'plaire', 'battre', 'cueillir', 'vaincre', 'asseoir',
    ];

    for (final root in families) {
      if (base.endsWith(root) && base.length > root.length) {
        final prefix = base.substring(0, base.length - root.length);
        // Cas spéciaux de modèles
        if (root == 'crire') {
          final rSpec = _irreguliers['écrire']!;
          return _prefixSpec(prefix, rSpec, stripPrefix: 'é', aux: 'avoir');
        }
        if (root == 'mentir') {
          final rSpec = _irreguliers['sentir']!;
          return _prefixSpec('${prefix}m', rSpec, stripPrefix: 's', aux: 'avoir');
        }
        if (root == 'cevoir') {
          final rSpec = _irreguliers['recevoir']!;
          return _prefixSpec(prefix, rSpec, stripPrefix: 're', aux: 'avoir');
        }
        if (root == 'offrir' || root == 'souffrir') {
          final rSpec = _irreguliers['ouvrir']!;
          return _prefixSpec(base.substring(0, base.length - 4), rSpec, stripPrefix: 'ou', aux: 'avoir');
        }
        if (root == 'paraître') {
          final rSpec = _irreguliers['connaître']!;
          return _prefixSpec(base.substring(0, base.length - 5), rSpec, stripPrefix: 'conn', aux: _verbesEtre.contains(base) ? 'être' : 'avoir');
        }
        if (root == 'clure') {
          final rSpec = _irreguliers['conclure']!;
          return _prefixSpec(prefix, rSpec, stripPrefix: 'con', aux: 'avoir');
        }
        if (root == 'quérir') {
          final rSpec = _irreguliers['acquérir']!;
          return _prefixSpec(prefix, rSpec, stripPrefix: 'ac', aux: 'avoir');
        }
        if (root == 'battre') {
          final rSpec = _irreguliers['mettre']!;
          final bStem = base.substring(0, base.length - 3); // ex: comba -> batt
          return _IrregSpec(
            present: ['${bStem}ts', '${bStem}ts', '${bStem}t', '${bStem}ttons', '${bStem}ttez', '${bStem}ttent'],
            impStem: '${bStem}tt',
            passeSimple: ['${bStem}ttis', '${bStem}ttis', '${bStem}ttit', '${bStem}ttîmes', '${bStem}ttîtes', '${bStem}ttirent'],
            futurStem: '${bStem}ttr',
            subjPresent: ['${bStem}tte', '${bStem}ttes', '${bStem}tte', '${bStem}ttions', '${bStem}ttiez', '${bStem}ttent'],
            pp: '${bStem}ttu',
            ppres: '${bStem}ttant',
            aux: rSpec.aux,
          );
        }
        if (root == 'cueillir') {
          final cStem = base.substring(0, base.length - 2);
          return _IrregSpec(
            present: ['${cStem}e', '${cStem}es', '${cStem}e', '${cStem}ons', '${cStem}ez', '${cStem}ent'],
            impStem: cStem,
            passeSimple: ['${cStem}is', '${cStem}is', '${cStem}it', '$cStemîmes', '$cStemîtes', '${cStem}irent'],
            futurStem: '${cStem}er',
            subjPresent: ['${cStem}e', '${cStem}es', '${cStem}e', '${cStem}ions', '${cStem}iez', '${cStem}ent'],
            pp: '${cStem}i',
            ppres: '${cStem}ant',
          );
        }

        final rSpec = _irreguliers[root];
        if (rSpec != null) {
          return _prefixSpec(
            prefix,
            rSpec,
            aux: _verbesEtre.contains(base) ? 'être' : 'avoir',
          );
        }
      }
    }

    // Cas directs non préfixés : offrir, souffrir, paraître, battre, cueillir, mentir
    if (base == 'offrir' || base == 'souffrir') {
      final p = base.substring(0, base.length - 4);
      return _prefixSpec(p, _irreguliers['ouvrir']!, stripPrefix: 'ou', aux: 'avoir');
    }
    if (base == 'paraître') {
      return _prefixSpec('par', _irreguliers['connaître']!, stripPrefix: 'conn', aux: 'avoir');
    }
    if (base == 'battre') {
      return const _IrregSpec(
        present: ['bats', 'bats', 'bat', 'battons', 'battez', 'battent'],
        impStem: 'batt',
        passeSimple: ['battis', 'battis', 'battit', 'battîmes', 'battîtes', 'battirent'],
        futurStem: 'battr',
        subjPresent: ['batte', 'battes', 'batte', 'battions', 'battiez', 'battent'],
        pp: 'battu',
        ppres: 'battant',
      );
    }
    if (base == 'cueillir') {
      return const _IrregSpec(
        present: ['cueille', 'cueilles', 'cueille', 'cueillons', 'cueillez', 'cueillent'],
        impStem: 'cueill',
        passeSimple: ['cueillis', 'cueillis', 'cueillit', 'cueillîmes', 'cueillîtes', 'cueillirent'],
        futurStem: 'cueiller',
        subjPresent: ['cueille', 'cueilles', 'cueille', 'cueillions', 'cueilliez', 'cueillent'],
        pp: 'cueilli',
        ppres: 'cueillant',
      );
    }
    if (base == 'mentir') {
      return _prefixSpec('m', _irreguliers['sentir']!, stripPrefix: 's', aux: 'avoir');
    }

    return null;
  }

  static _IrregSpec _prefixSpec(
    String prefix,
    _IrregSpec base, {
    String stripPrefix = '',
    required String aux,
  }) {
    String apply(String s) {
      if (s == '—') return s;
      final trimmed = stripPrefix.isNotEmpty && s.startsWith(stripPrefix)
          ? s.substring(stripPrefix.length)
          : s;
      return '$prefix$trimmed';
    }

    return _IrregSpec(
      present: base.present.map(apply).toList(),
      impStem: apply(base.impStem),
      passeSimple: base.passeSimple.map(apply).toList(),
      futurStem: apply(base.futurStem),
      subjPresent: base.subjPresent.map(apply).toList(),
      pp: apply(base.pp),
      ppres: apply(base.ppres),
      imperatif: base.imperatif?.map(apply).toList(),
      aux: aux,
    );
  }

  static _IrregSpec? _tryThirdGroupPattern(String base) {
    // Verbes en -uire (conduire, produire, traduire, construire, détruire, cuire...)
    if (base.endsWith('uire')) {
      final stem = base.substring(0, base.length - 2); // ex: condui
      final pp = (base == 'nuire' || base == 'luire') ? stem : '${stem}t';
      return _IrregSpec(
        present: ['${stem}s', '${stem}s', '${stem}t', '${stem}sons', '${stem}sez', '${stem}sent'],
        impStem: '${stem}s',
        passeSimple: ['${stem}sis', '${stem}sis', '${stem}sit', '${stem}sîmes', '${stem}sîtes', '${stem}sirent'],
        futurStem: '${stem}r',
        subjPresent: ['${stem}se', '${stem}ses', '${stem}se', '${stem}sions', '${stem}siez', '${stem}sent'],
        pp: pp,
        ppres: '${stem}sant',
      );
    }

    // Verbes en -aindre, -eindre, -oindre (craindre, peindre, joindre...)
    if (base.endsWith('aindre') || base.endsWith('eindre') || base.endsWith('oindre')) {
      final stem = base.substring(0, base.length - 3); // ex: crain, pein, join
      final gn = '${stem.substring(0, stem.length - 1)}gn'; // craign, peign, joign
      return _IrregSpec(
        present: ['${stem}s', '${stem}s', '${stem}t', '${gn}ons', '${gn}ez', '${gn}ent'],
        impStem: gn,
        passeSimple: ['${gn}is', '${gn}is', '${gn}it', '$gnîmes', '$gnîtes', '${gn}irent'],
        futurStem: '${stem}dr',
        subjPresent: ['${gn}e', '${gn}es', '${gn}e', '${gn}ions', '${gn}iez', '${gn}ent'],
        pp: '${stem}t',
        ppres: '${gn}ant',
        notes: ['Radical en -gn- au pluriel et à l’imparfait'],
      );
    }

    // Verbes réguliers en -dre (rendre, vendre, attendre, entendre, répondre, perdre, descendre...)
    if (base.endsWith('dre') && !base.endsWith('prendre')) {
      final stem = base.substring(0, base.length - 2); // ex: rend
      return _IrregSpec(
        present: ['${stem}s', '${stem}s', stem, '${stem}ons', '${stem}ez', '${stem}ent'],
        impStem: stem,
        passeSimple: ['${stem}is', '${stem}is', '${stem}it', '$stemîmes', '$stemîtes', '${stem}irent'],
        futurStem: '${stem}r',
        subjPresent: ['${stem}e', '${stem}es', '${stem}e', '${stem}ions', '${stem}iez', '${stem}ent'],
        pp: '${stem}u',
        ppres: '${stem}ant',
        aux: _verbesEtre.contains(base) ? 'être' : 'avoir',
        notes: ['Conserve le d à la 3e pers. sing. : il $stem'],
      );
    }

    return null;
  }

  static _IrregSpec _buildFirstGroupSpec(String base) {
    final stem = base.substring(0, base.length - 2);
    final notes = <String>[];
    String softStem(String s) => s;

    bool isCer = base.endsWith('cer');
    bool isGer = base.endsWith('ger');
    bool isYer = base.endsWith('oyer') || base.endsWith('uyer') || base.endsWith('ayer');
    bool isDoubleL = base == 'appeler' || base == 'rappeler' || base == 'épeler';
    bool isDoubleT = base == 'jeter' || base == 'rejeter' || base == 'projeter';

    if (isCer) notes.add('Verbe en -cer : prend une cédille (ç) devant a et o');
    if (isGer) notes.add('Verbe en -ger : conserve le e devant a et o (nous mangeons)');
    if (isYer) notes.add('Verbe en -yer : le y devient i devant un e muet');
    if (isDoubleL) notes.add('Double le l devant un e muet (j’appelle)');
    if (isDoubleT) notes.add('Double le t devant un e muet (je jette)');

    String stemBeforeE(String s) {
      if (isYer) return '${s.substring(0, s.length - 1)}i';
      if (isDoubleL) return '${s}l';
      if (isDoubleT) return '${s}t';
      // e muet ou é avant la dernière consonne (acheter, lever, mener, préférer, espérer...)
      final idxE = s.lastIndexOf('é');
      if (idxE != -1 && idxE >= s.length - 3) {
        return '${s.substring(0, idxE)}è${s.substring(idxE + 1)}';
      }
      final idxPlainE = s.lastIndexOf('e');
      if (idxPlainE != -1 && idxPlainE == s.length - 2 && RegExp(r'[bcdfglmnprstv]$').hasMatch(s)) {
        return '${s.substring(0, idxPlainE)}è${s.substring(idxPlainE + 1)}';
      }
      return s;
    }

    String stemBeforeAO(String s) {
      if (isCer) return '${s.substring(0, s.length - 1)}ç';
      if (isGer) return '${s}e';
      return softStem(s);
    }

    final se = stemBeforeE(stem);
    final sao = stemBeforeAO(stem);

    return _IrregSpec(
      present: ['${se}e', '${se}es', '${se}e', '${sao}ons', '${stem}ez', '${se}ent'],
      impStem: sao == stem ? stem : sao, // note: pour -cer/-ger, nous/vous imparfait utilisent stem
      passeSimple: ['${sao}ai', '${sao}as', '${sao}a', '$saoâmes', '$saoâtes', '$stemèrent'],
      futurStem: '${se}er',
      subjPresent: ['${se}e', '${se}es', '${se}e', '${stem}ions', '${stem}iez', '${se}ent'],
      pp: '$stemé',
      ppres: '${sao}ant',
      aux: _verbesEtre.contains(base) ? 'être' : 'avoir',
      notes: notes,
    );
  }

  static List<String> _buildImparfait(String stem, bool impersonnel) {
    if (impersonnel) return ['—', '—', '${stem}ait', '—', '—', '—'];
    // Pour -ger/-cer, retirer le e/ç devant i (ions, iez)
    String cleanI = stem;
    if (stem.endsWith('ge')) cleanI = stem.substring(0, stem.length - 1);
    if (stem.endsWith('ç')) cleanI = '${stem.substring(0, stem.length - 1)}c';
    return ['${stem}ais', '${stem}ais', '${stem}ait', '${cleanI}ions', '${cleanI}iez', '${stem}aient'];
  }

  static List<String> _buildFutur(String stem, bool impersonnel) {
    if (impersonnel) return ['—', '—', '${stem}a', '—', '—', '—'];
    return ['${stem}ai', '${stem}as', '${stem}a', '${stem}ons', '${stem}ez', '${stem}ont'];
  }

  static List<String> _buildConditionnel(String stem, bool impersonnel) {
    if (impersonnel) return ['—', '—', '${stem}ait', '—', '—', '—'];
    return ['${stem}ais', '${stem}ais', '${stem}ait', '${stem}ions', '${stem}iez', '${stem}aient'];
  }

  static List<String> _buildSubjImparfait(List<String> passeSimple, bool impersonnel) {
    if (impersonnel) {
      final p3 = passeSimple[2];
      if (p3 == '—') return ['—', '—', '—', '—', '—', '—'];
      final base = p3.substring(0, p3.length - 1);
      return ['—', '—', '${_addCircumflex(base)}t', '—', '—', '—'];
    }
    final tu = passeSimple[1]; // ex: chantas, finis, fus, vins
    final base = tu.substring(0, tu.length - 1); // chanta, fini, fu, vin
    return [
      '${base}sse',
      '${base}sses',
      '${_addCircumflex(base)}t',
      '${base}ssions',
      '${base}ssiez',
      '${base}ssent',
    ];
  }

  static String _addCircumflex(String s) {
    if (s.endsWith('a')) return '${s.substring(0, s.length - 1)}â';
    if (s.endsWith('i')) return '${s.substring(0, s.length - 1)}î';
    if (s.endsWith('u')) return '${s.substring(0, s.length - 1)}û';
    if (s.endsWith('in')) return '${s.substring(0, s.length - 2)}în';
    return s;
  }

  static List<String> _buildCompose(
    List<String> auxForms,
    String pp,
    bool isPronominal,
    bool accordSujet,
    bool impersonnel,
  ) {
    if (impersonnel) return ['—', '—', '${auxForms[2]} $pp', '—', '—', '—'];
    return List.generate(6, (i) {
      final suffix = accordSujet && i >= 3 && !pp.endsWith('s') && !pp.endsWith('x') ? 's' : '';
      return '${auxForms[i]} $pp$suffix';
    });
  }

  static List<String> _formatLines(
    List<String> forms,
    bool isPronominal,
    bool impersonnel, {
    bool subjonctif = false,
  }) {
    final result = <String>[];
    for (int i = 0; i < 6; i++) {
      final f = forms[i];
      if (impersonnel && i != 2) continue;
      if (f == '—') {
        result.add('${pronoms[i]} —');
        continue;
      }
      final quePrefix = subjonctif ? (i == 2 || i == 5 ? 'qu’' : 'que ') : '';
      if (isPronominal) {
        final refl = pronomsReflexifs[i];
        final elidedRefl = (i == 0 || i == 1 || i == 2 || i == 5) && _startsWithVowelOrH(f)
            ? '${refl.substring(0, 1)}’$f'
            : '$refl $f';
        result.add('$quePrefix${pronoms[i]} $elidedRefl');
      } else if (i == 0 && _startsWithVowelOrH(f)) {
        result.add('${subjonctif ? 'que ' : ''}j’$f');
      } else {
        result.add('$quePrefix${pronoms[i]} $f');
      }
    }
    return result;
  }

  static bool _startsWithVowelOrH(String s) {
    if (s.isEmpty) return false;
    const vowels = 'aàâeéèêëiîïoôuùûüyh';
    return vowels.contains(s[0].toLowerCase());
  }

  // --- Index de recherche inverse (construit paresseusement en mémoire) ---
  static Map<String, List<ReverseLookupMatch>>? _reverseIndex;

  static void _ensureReverseIndex() {
    if (_reverseIndex != null) return;
    final idx = <String, List<ReverseLookupMatch>>{};

    // Indexer les verbes du catalogue (les plus courants + tous les irréguliers)
    for (final verb in catalogueVerbes) {
      if (verb.startsWith('se ') || verb.startsWith('s’')) continue;
      final res = conjuguer(verb);
      if (res == null) continue;

      res.modes.forEach((mode, tempsMap) {
        tempsMap.forEach((temps, lines) {
          // On indexe surtout les temps simples pour la recherche inverse rapide
          if (temps.contains('composé') ||
              temps.contains('antérieur') ||
              temps.contains('Plus-que') ||
              temps == 'Passé') {
            return;
          }
          for (final line in lines) {
            final clean = line
                .replaceAll(RegExp(r'^(que |qu’)'), '')
                .replaceAll(RegExp(r'^(je |j’|tu |il / elle |nous |vous |ils / elles )'), '')
                .trim();
            if (clean.isEmpty || clean == '—') continue;
            final key = CorrectionEngine.normaliserSansAccents(clean);
            final list = idx.putIfAbsent(key, () => []);
            if (!list.any((m) => m.infinitif == verb && m.temps == temps && m.mode == mode)) {
              list.add(ReverseLookupMatch(
                infinitif: verb,
                mode: mode,
                temps: temps,
                forme: line,
              ));
            }
          }
        });
      });
    }
    _reverseIndex = idx;
  }

  /// Recherche inverse : à partir d'une forme conjuguée (ex. « fassions », « vécurent »),
  /// retrouve le verbe à l'infinitif, le mode et le temps.
  static List<ReverseLookupMatch> rechercherFormeInverse(String forme) {
    final norm = CorrectionEngine.normaliserSansAccents(forme.trim());
    if (norm.length < 2) return [];
    _ensureReverseIndex();
    return List.unmodifiable(_reverseIndex![norm] ?? const []);
  }

  static List<String>? _catalogueEtendu;
  static bool _chargementEnCours = false;

  /// Charge la base complète de 5 000+ verbes depuis `assets/data/verbes_fr.json`.
  static Future<void> chargerCatalogueEtendu() async {
    if (_catalogueEtendu != null || _chargementEnCours) return;
    _chargementEnCours = true;
    try {
      final raw = await rootBundle.loadString('assets/data/verbes_fr.json');
      final list = (json.decode(raw) as List<dynamic>).map((e) => e.toString()).toList();
      final merged = <String>{...catalogueVerbes, ...list}.toList()..sort();
      _catalogueEtendu = merged;
    } catch (_) {
      _catalogueEtendu = catalogueVerbes;
    } finally {
      _chargementEnCours = false;
    }
  }

  /// Liste complète active (5 000+ verbes une fois chargée, sinon catalogue embarqué).
  static List<String> get tousLesVerbes => _catalogueEtendu ?? catalogueVerbes;

  static bool estPronominal(String verbe) {
    final v = verbe.trim().toLowerCase().replaceAll('’', "'");
    return v.startsWith('se ') || v.startsWith("s'");
  }

  static String _sansPronom(String verbe) {
    final v = verbe.trim().toLowerCase().replaceAll('’', "'");
    if (v.startsWith('se ')) return v.substring(3).trim();
    if (v.startsWith("s'")) return v.substring(2).trim();
    return v;
  }

  /// Retourne le groupe du verbe : 0 (Auxiliaire), 1, 2 ou 3.
  static int getGroupe(String verbe) => _detectGroupe(_sansPronom(verbe));

  /// Indique si le verbe est régulier (1er ou 2e groupe, hors aller/envoyer).
  static bool estRegulier(String verbe) {
    final base = _sansPronom(verbe);
    if (base == 'aller' || base == 'envoyer' || base == 'renvoyer') return false;
    final g = _detectGroupe(base);
    return g == 1 || g == 2;
  }

  static bool correspondAuFiltre(String verbe, VerbeFiltre filtre) {
    switch (filtre) {
      case VerbeFiltre.tous:
        return true;
      case VerbeFiltre.groupe1:
        return getGroupe(verbe) == 1;
      case VerbeFiltre.groupe2:
        return getGroupe(verbe) == 2;
      case VerbeFiltre.groupe3:
        return getGroupe(verbe) == 3 || getGroupe(verbe) == 0;
      case VerbeFiltre.reguliers:
        return estRegulier(verbe);
      case VerbeFiltre.irreguliers:
        return !estRegulier(verbe);
      case VerbeFiltre.pronominaux:
        return estPronominal(verbe);
    }
  }

  static int compterVerbes(VerbeFiltre filtre) {
    if (filtre == VerbeFiltre.tous) return tousLesVerbes.length;
    int count = 0;
    for (final v in tousLesVerbes) {
      if (correspondAuFiltre(v, filtre)) count++;
    }
    return count;
  }

  /// Recherche instantanée dans le catalogue des verbes avec filtre de groupe / régularité.
  static List<String> suggererVerbes(
    String query, {
    VerbeFiltre filtre = VerbeFiltre.tous,
    int limit = 25,
  }) {
    final norm = CorrectionEngine.normaliserSansAccents(query.trim());
    final source = tousLesVerbes;
    if (norm.isEmpty) {
      final out = <String>[];
      for (final v in source) {
        if (correspondAuFiltre(v, filtre)) {
          out.add(v);
          if (out.length >= limit) break;
        }
      }
      return out;
    }
    final starts = <String>[];
    final contains = <String>[];
    for (final v in source) {
      if (!correspondAuFiltre(v, filtre)) continue;
      final vn = CorrectionEngine.normaliserSansAccents(v);
      if (vn.startsWith(norm)) {
        starts.add(v);
      } else if (vn.contains(norm)) {
        contains.add(v);
      }
    }
    return [...starts, ...contains].take(limit).toList();
  }
}
