import 'dart:math';

import '../models/exercice.dart';
import '../models/lecon.dart';
import '../models/niveau.dart';
import 'conjugueur_service.dart';

/// Une série d'exercices générée (présentée comme une « leçon » sans cours,
/// ce qui permet de la faire dans l'app avec ExerciceScreen et de l'exporter en PDF).
class SerieExercices {
  final int numero;
  final Lecon lecon;

  const SerieExercices({required this.numero, required this.lecon});

  List<Exercice> get exercices => lecon.exercices;
  int get nbQuestions => exercices.fold(0, (s, e) => s + e.questions.length);
}

/// Réglages d'une génération.
class ConfigGeneration {
  final List<String> niveaux; // codes : 1ac, 2ac, 3ac, tc, 1bac, 2bac
  final Set<String> competences; // vide = toutes
  final int nbSeries;
  final int exercicesParSerie;
  final int questionsParExercice;
  final bool inclureConjugaison;
  final int graine;

  const ConfigGeneration({
    required this.niveaux,
    this.competences = const {},
    this.nbSeries = 200,
    this.exercicesParSerie = 8,
    this.questionsParExercice = 4,
    this.inclureConjugaison = true,
    required this.graine,
  });
}

class _QuestionSource {
  final Question question;
  final String consigne;
  final String competence;
  final String type;
  final String cle; // identifiant unique pour éviter les doublons dans une série

  _QuestionSource(this.question, this.consigne, this.competence, this.type, this.cle);
}

/// Pioche « sac mélangé » : on épuise toutes les questions avant de repasser
/// sur les mêmes, ce qui répartit au mieux la banque sur les séries.
class _Pioche<T> {
  final List<T> _items;
  final Random _rnd;
  final List<T> _sac = [];

  _Pioche(this._items, this._rnd);

  bool get estVide => _items.isEmpty;
  int get taille => _items.length;

  T tirer() {
    if (_sac.isEmpty) {
      _sac.addAll(_items);
      _sac.shuffle(_rnd);
    }
    return _sac.removeLast();
  }
}

class GenerateurExercicesService {
  static const Map<String, String> libellesNiveaux = {
    '1ac': '1ère AC',
    '2ac': '2ème AC',
    '3ac': '3ème AC',
    'tc': 'Tronc Commun',
    '1bac': '1ère Bac',
    '2bac': '2ème Bac',
  };

  static const Map<String, String> libellesTypes = {
    'qcm': 'QCM',
    'vrai_faux': 'Vrai ou faux',
    'trous': 'Texte à trous',
    'transformation': 'Transformation',
    'association': 'Association',
    'remise_en_ordre': 'Remise en ordre',
    'conjugaison': 'Conjugaison',
  };

  static const Map<String, String> _consignesTypes = {
    'qcm': 'Choisissez la bonne réponse.',
    'vrai_faux': 'Indiquez si chaque affirmation est vraie ou fausse.',
    'trous': 'Complétez chaque phrase en suivant la consigne écrite au début de la question.',
    'transformation': 'Transformez chaque phrase en suivant la consigne écrite au début de la question.',
    'association': 'Associez chaque élément de gauche à l’élément de droite qui convient.',
    'remise_en_ordre': 'Remettez les éléments dans le bon ordre.',
  };

  /// Ordre de rotation des types dans une série (varié et équilibré).
  static const List<String> _rotation = [
    'qcm',
    'trous',
    'vrai_faux',
    'association',
    'transformation',
    'conjugaison',
    'qcm',
    'remise_en_ordre',
    'vrai_faux',
    'trous',
  ];

  static const List<String> _verbesCollege = [
    'être', 'avoir', 'aller', 'faire', 'dire', 'pouvoir', 'vouloir', 'savoir', 'venir', 'voir',
    'prendre', 'mettre', 'partir', 'sortir', 'finir', 'choisir', 'réussir', 'grandir', 'parler',
    'chanter', 'jouer', 'aimer', 'manger', 'commencer', 'appeler', 'jeter', 'acheter', 'lever',
    'envoyer', 'payer', 'écrire', 'lire', 'boire', 'courir', 'devoir', 'recevoir', 'ouvrir',
    'offrir', 'dormir', 'tenir', 'apprendre', 'comprendre', 'travailler', 'regarder', 'écouter',
    'arriver', 'tomber', 'rester', 'entrer', 'nager', 'voyager', 'employer', 'essayer', 'peindre',
    'craindre', 'connaître', 'naître', 'mourir', 'vivre', 'croire',
  ];

  static const List<String> _verbesLycee = [
    'résoudre', 'conclure', 'acquérir', 'vaincre', 'convaincre', 'plaire', 'suffire', 'coudre',
    'moudre', 'rejoindre', 'atteindre', 'émouvoir', 'asseoir', 'valoir', 'falloir', 'cueillir',
    'fuir', 'interrompre', 'battre', 'mentir', 'servir', 'construire', 'produire', 'détruire',
    'suivre', 'poursuivre', 'naître', 'rire', 'conduire', 'prévoir',
  ];

  static const List<(String, String)> _tempsCollege = [
    ('Indicatif', 'Présent'),
    ('Indicatif', 'Imparfait'),
    ('Indicatif', 'Futur simple'),
    ('Indicatif', 'Passé composé'),
    ('Indicatif', 'Passé simple'),
    ('Indicatif', 'Plus-que-parfait'),
    ('Conditionnel', 'Présent'),
    ('Impératif', 'Présent'),
  ];

  static const List<(String, String)> _tempsLycee = [
    ..._tempsCollege,
    ('Indicatif', 'Futur antérieur'),
    ('Indicatif', 'Passé antérieur'),
    ('Subjonctif', 'Présent'),
    ('Subjonctif', 'Passé'),
    ('Conditionnel', 'Passé'),
  ];

  static final RegExp _sujetRe = RegExp(
    r'^((?:que |qu’)?(?:je |j’|tu |il / elle |nous |vous |ils / elles )(?:me |te |se |nous |vous |m’|t’|s’)?)',
  );

  static bool _estLycee(String code) => code == 'tc' || code == '1bac' || code == '2bac';

  /// Génère [config.nbSeries] séries de [config.exercicesParSerie] exercices
  /// à partir des exercices des niveaux choisis. Le résultat dépend uniquement
  /// de la configuration (même graine → mêmes séries).
  static List<SerieExercices> genererSeries(List<Niveau> tousNiveaux, ConfigGeneration config) {
    final rnd = Random(config.graine);
    final niveaux = tousNiveaux.where((n) => config.niveaux.contains(n.code)).toList();
    final nomNiveaux = niveaux.map((n) => libellesNiveaux[n.code] ?? n.nom).join(', ');

    // 1. Banque de questions par type
    final parType = <String, List<_QuestionSource>>{};
    for (final niveau in niveaux) {
      for (final lecon in niveau.lecons) {
        for (int e = 0; e < lecon.exercices.length; e++) {
          final ex = lecon.exercices[e];
          final comp = ex.competence ?? lecon.competence;
          if (config.competences.isNotEmpty && !config.competences.contains(comp)) continue;
          if (!_consignesTypes.containsKey(ex.type)) continue;
          for (int q = 0; q < ex.questions.length; q++) {
            final question = ex.questions[q];
            if (!_questionValide(ex.type, question)) continue;
            parType.putIfAbsent(ex.type, () => []).add(
                  _QuestionSource(question, ex.consigne, comp, ex.type, '${niveau.code}/${lecon.id}/${ex.id}/$q'),
                );
          }
        }
      }
    }
    final pioches = {for (final e in parType.entries) e.key: _Pioche(e.value, rnd)};

    // 2. Conjugaison générée à partir du conjugueur (variété quasi illimitée)
    final conjAutorisee = config.inclureConjugaison &&
        (config.competences.isEmpty || config.competences.contains(Competences.conjugaison));
    final lycee = config.niveaux.any(_estLycee);
    final verbes = <ConjugaisonResult>[];
    if (conjAutorisee) {
      final liste = lycee ? [..._verbesCollege, ..._verbesLycee] : _verbesCollege;
      for (final v in liste) {
        final r = ConjugueurService.conjuguer(v);
        if (r != null) verbes.add(r);
      }
    }
    final temps = lycee ? _tempsLycee : _tempsCollege;
    final piocheVerbes = _Pioche(verbes, rnd);

    final typesDispo = _rotation
        .where((t) => t == 'conjugaison' ? verbes.isNotEmpty : (pioches[t]?.estVide == false))
        .toList();
    if (typesDispo.isEmpty) return const [];

    // 3. Construction des séries
    final series = <SerieExercices>[];
    for (int s = 0; s < config.nbSeries; s++) {
      final numero = s + 1;
      final deja = <String>{};
      final exercices = <Exercice>[];
      final decalage = rnd.nextInt(typesDispo.length);
      var t = 0;
      for (int i = 0; i < config.exercicesParSerie; i++) {
        final id = 'serie-${config.graine}-$numero-ex-${i + 1}';
        Exercice? exercice;
        // Si un type est épuisé pour cette série, on passe au type suivant.
        for (int essai = 0; essai < typesDispo.length && exercice == null; essai++) {
          final type = typesDispo[(decalage + t) % typesDispo.length];
          t++;
          final titre = 'Exercice ${i + 1} — ${libellesTypes[type]}';
          final ex = type == 'conjugaison'
              ? _exerciceConjugaison(id, titre, piocheVerbes, temps, rnd, config.questionsParExercice, deja)
              : _exerciceDepuisBanque(id, titre, type, pioches[type]!, deja, config.questionsParExercice);
          if (ex.questions.isNotEmpty) exercice = ex;
        }
        if (exercice == null) break;
        exercices.add(exercice);
      }
      final lecon = Lecon(
        id: 'serie-${config.graine}-$numero',
        categorie: 'methode',
        competence: _competenceDominante(exercices),
        tags: const ['serie_generee'],
        titre: 'Série n° $numero',
        niveau: nomNiveaux,
        aValider: false,
        contenu: const [],
        exercices: exercices,
      );
      series.add(SerieExercices(numero: numero, lecon: lecon));
    }
    return series;
  }

  /// Nombre de questions disponibles dans la banque pour une configuration.
  static int tailleBanque(List<Niveau> tousNiveaux, List<String> codes, Set<String> competences) {
    var total = 0;
    for (final n in tousNiveaux.where((n) => codes.contains(n.code))) {
      for (final l in n.lecons) {
        for (final ex in l.exercices) {
          final comp = ex.competence ?? l.competence;
          if (competences.isNotEmpty && !competences.contains(comp)) continue;
          if (!_consignesTypes.containsKey(ex.type)) continue;
          total += ex.questions.where((q) => _questionValide(ex.type, q)).length;
        }
      }
    }
    return total;
  }

  static bool _questionValide(String type, Question q) {
    switch (type) {
      case 'qcm':
        return (q.options?.length ?? 0) >= 2;
      case 'association':
        return (q.paires?.length ?? 0) >= 2;
      case 'remise_en_ordre':
        return (q.elements?.length ?? 0) >= 2;
      default:
        return q.enonce.trim().isNotEmpty;
    }
  }

  static Exercice _exerciceDepuisBanque(
    String id,
    String titre,
    String type,
    _Pioche<_QuestionSource> pioche,
    Set<String> deja,
    int nbQuestions,
  ) {
    // Une association contient déjà plusieurs paires : une seule question suffit.
    final cible = switch (type) {
      'association' => 1,
      'remise_en_ordre' => min(2, nbQuestions),
      _ => nbQuestions,
    };
    final choisies = <_QuestionSource>[];
    var essais = 0;
    while (choisies.length < min(cible, pioche.taille) && essais < pioche.taille * 2 + 10) {
      essais++;
      final q = pioche.tirer();
      final cleTexte = '${q.type}|${q.question.enonce.trim().toLowerCase()}';
      if (deja.contains(q.cle) || deja.contains(cleTexte)) continue;
      deja.add(q.cle);
      deja.add(cleTexte);
      choisies.add(q);
    }

    final consignesDifferentes = choisies.map((c) => c.consigne.trim()).toSet().length > 1;
    final consigneParQuestion = consignesDifferentes &&
        (type == 'trous' || type == 'transformation' || type == 'remise_en_ordre');
    final questions = choisies.map((c) {
      final q = c.question;
      var enonce = q.enonce;
      // Sécurité : un mot entre crochets dans un texte à trous pourrait donner la réponse.
      if (type == 'trous') {
        enonce = enonce.replaceAll(RegExp(r'\[(?!\.\.\.\])[^\]]+\]'), '___');
      }
      if (consigneParQuestion && c.consigne.trim().isNotEmpty) {
        enonce = '${c.consigne.trim()} — $enonce';
      }
      return Question(
        enonce: enonce,
        options: q.options,
        reponse: q.reponse,
        acceptees: q.acceptees,
        paires: q.paires,
        elements: q.elements,
        explication: q.explication,
      );
    }).toList();

    final consigne = (!consignesDifferentes && choisies.isNotEmpty && choisies.first.consigne.trim().isNotEmpty)
        ? choisies.first.consigne
        : _consignesTypes[type]!;
    final competences = choisies.map((c) => c.competence).toSet();
    return Exercice(
      id: id,
      titre: titre,
      consigne: consigne,
      type: type,
      competence: competences.length == 1 ? competences.first : null,
      questions: questions,
    );
  }

  static Exercice _exerciceConjugaison(
    String id,
    String titre,
    _Pioche<ConjugaisonResult> verbes,
    List<(String, String)> temps,
    Random rnd,
    int nbQuestions,
    Set<String> vus,
  ) {
    final questions = <Question>[];
    var essais = 0;
    while (questions.length < nbQuestions && essais < 60) {
      essais++;
      final verbe = verbes.tirer();
      final (mode, tps) = temps[rnd.nextInt(temps.length)];
      final lignes = verbe.modes[mode]?[tps];
      if (lignes == null || lignes.isEmpty) continue;
      final idx = rnd.nextInt(lignes.length);
      final ligne = lignes[idx];
      if (ligne.endsWith('—')) continue;
      final cle = '${verbe.infinitif}/$mode/$tps/$idx';
      if (!vus.add(cle)) continue;

      String sujet;
      String forme;
      String indice = '';
      if (mode == 'Impératif') {
        sujet = '';
        indice = const ['(2ᵉ pers. du singulier)', '(1ʳᵉ pers. du pluriel)', '(2ᵉ pers. du pluriel)'][idx];
        forme = ligne;
      } else {
        final m = _sujetRe.firstMatch(ligne);
        if (m == null) continue;
        sujet = m.group(1)!.trim();
        forme = ligne.substring(m.end).trim();
        // Élision (j’, m’, s’…) : le petit mot élidé fait partie de la réponse.
        if (sujet.endsWith('’')) {
          final mots = sujet.split(' ');
          forme = '${mots.removeLast()}$forme';
          sujet = mots.join(' ');
          indice = '(${lignes.length == 6 ? ConjugueurService.pronoms[idx] : 'il'})';
        }
      }
      final nomTemps = mode == 'Indicatif'
          ? tps.toLowerCase()
          : '${tps.toLowerCase()} ${mode == 'Impératif' ? 'de l’' : 'du '}${mode.toLowerCase()}';
      final enonce = 'Conjuguez « ${verbe.infinitif} » au $nomTemps : '
          '${sujet.isEmpty ? '' : '$sujet '}____${indice.isEmpty ? '' : ' $indice'}';
      questions.add(Question(
        enonce: enonce,
        reponse: forme,
        acceptees: [ligne],
        explication: '${verbe.infinitif[0].toUpperCase()}${verbe.infinitif.substring(1)} '
            '(${verbe.groupeLibelle}) au $nomTemps : $ligne.',
      ));
    }
    return Exercice(
      id: id,
      titre: titre,
      consigne: 'Conjuguez le verbe entre guillemets au temps demandé (écrivez seulement le verbe).',
      type: 'trous',
      competence: Competences.conjugaison,
      questions: questions,
    );
  }

  static String _competenceDominante(List<Exercice> exercices) {
    final compte = <String, int>{};
    for (final e in exercices) {
      final c = e.competence;
      if (c != null) compte[c] = (compte[c] ?? 0) + 1;
    }
    if (compte.isEmpty) return Competences.grammaire;
    return compte.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }
}
