import 'correction_engine.dart';

enum TypeFauteDictee {
  correct,
  accent,
  accord,
  homophone,
  conjugaison,
  orthographe,
  manquant,
  enTrop,
}

extension TypeFauteDicteeExt on TypeFauteDictee {
  String get libelle {
    switch (this) {
      case TypeFauteDictee.correct:
        return 'Juste';
      case TypeFauteDictee.accent:
        return 'Accent';
      case TypeFauteDictee.accord:
        return 'Accord';
      case TypeFauteDictee.homophone:
        return 'Homophone';
      case TypeFauteDictee.conjugaison:
        return 'Conjugaison';
      case TypeFauteDictee.orthographe:
        return 'Orthographe';
      case TypeFauteDictee.manquant:
        return 'Mot manquant';
      case TypeFauteDictee.enTrop:
        return 'Mot en trop';
    }
  }
}

class MotDicteeResult {
  final String? attendu;
  final String? saisi;
  final TypeFauteDictee type;
  final double penalite;

  const MotDicteeResult({
    required this.attendu,
    required this.saisi,
    required this.type,
    required this.penalite,
  });

  bool get estCorrect => type == TypeFauteDictee.correct;
}

class DicteeBareme {
  final double penaliteAccent;
  final double penaliteFaute;

  const DicteeBareme({
    this.penaliteAccent = 0.5,
    this.penaliteFaute = 1.0,
  });
}

class DicteeResult {
  final List<MotDicteeResult> mots;
  final double noteSur20;
  final int nbMotsAttendus;
  final int nbMotsJustes;
  final Map<TypeFauteDictee, int> compteursFautes;

  const DicteeResult({
    required this.mots,
    required this.noteSur20,
    required this.nbMotsAttendus,
    required this.nbMotsJustes,
    required this.compteursFautes,
  });

  int get totalFautes => compteursFautes.values.fold<int>(0, (a, b) => a + b);
}

class DicteeEngine {
  static const List<Set<String>> _groupesHomophones = [
    {'a', 'à', 'as'},
    {'et', 'est', 'es', 'ai', 'aie'},
    {'son', 'sont'},
    {'on', 'ont'},
    {'ou', 'où'},
    {'ce', 'se'},
    {'ces', 'ses', 'c’est', 's’est', 'sais', 'sait'},
    {'leur', 'leurs'},
    {'quel', 'quels', 'quelle', 'quelles', 'qu’elle', 'qu’elles'},
    {'tout', 'tous', 'toute', 'toutes'},
    {'mais', 'mes', 'met', 'mets'},
    {'la', 'là', 'l’a'},
    {'peu', 'peut', 'peux'},
    {'sans', 's’en', 'cent', 'sens', 'sent'},
    {'dans', 'd’en'},
    {'quand', 'quant', 'qu’en'},
  ];

  static const List<String> _terminaisonsVerbales = [
    'ais', 'ait', 'aient', 'ions', 'iez',
    'ai', 'as', 'âmes', 'âtes', 'èrent',
    'is', 'it', 'îmes', 'îtes', 'irent',
    'us', 'ut', 'ûmes', 'ûtes', 'urent',
    'er', 'ez', 'ons', 'ent', 'erai', 'eras', 'era', 'erons', 'erez', 'eront',
    'erais', 'erait', 'eraient', 'é', 'ée', 'és', 'ées',
  ];

  /// Découpe un texte en mots normalisés (conserve les apostrophes internes et les accents,
  /// retire la ponctuation périphérique).
  static List<String> tokeniser(String texte) {
    final cleaned = texte
        .replaceAll('’', "'")
        .replaceAll('‘', "'")
        .replaceAll(RegExp(r'[«»".,;:!?()—–…\[\]]'), ' ')
        .trim();
    if (cleaned.isEmpty) return [];
    return cleaned.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  }

  /// Aligne les mots saisis sur les mots attendus (programmation dynamique),
  /// classe chaque erreur et calcule la note sur 20.
  static DicteeResult corriger({
    required String texteAttendu,
    required String texteEleve,
    DicteeBareme bareme = const DicteeBareme(),
  }) {
    final exp = tokeniser(texteAttendu);
    final got = tokeniser(texteEleve);

    final n = exp.length;
    final m = got.length;

    // Matrice DP d'alignement minimal
    final dp = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
    for (int i = 0; i <= n; i++) {
      dp[i][0] = i;
    }
    for (int j = 0; j <= m; j++) {
      dp[0][j] = j;
    }

    for (int i = 1; i <= n; i++) {
      for (int j = 1; j <= m; j++) {
        final same = exp[i - 1].toLowerCase() == got[j - 1].toLowerCase();
        final subCost = same ? 0 : 1;
        dp[i][j] = [
          dp[i - 1][j - 1] + subCost,
          dp[i - 1][j] + 1,
          dp[i][j - 1] + 1,
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    // Backtracking pour reconstruire l'alignement mot par mot
    final aligned = <MotDicteeResult>[];
    int i = n;
    int j = m;
    while (i > 0 || j > 0) {
      if (i > 0 && j > 0) {
        final same = exp[i - 1].toLowerCase() == got[j - 1].toLowerCase();
        final subCost = same ? 0 : 1;
        if (dp[i][j] == dp[i - 1][j - 1] + subCost) {
          if (same) {
            aligned.add(MotDicteeResult(
              attendu: exp[i - 1],
              saisi: got[j - 1],
              type: TypeFauteDictee.correct,
              penalite: 0.0,
            ));
          } else {
            final type = _classifierErreur(exp[i - 1], got[j - 1]);
            final pen = type == TypeFauteDictee.accent ? bareme.penaliteAccent : bareme.penaliteFaute;
            aligned.add(MotDicteeResult(
              attendu: exp[i - 1],
              saisi: got[j - 1],
              type: type,
              penalite: pen,
            ));
          }
          i--;
          j--;
          continue;
        }
      }
      if (i > 0 && dp[i][j] == dp[i - 1][j] + 1) {
        aligned.add(MotDicteeResult(
          attendu: exp[i - 1],
          saisi: null,
          type: TypeFauteDictee.manquant,
          penalite: bareme.penaliteFaute,
        ));
        i--;
      } else {
        aligned.add(MotDicteeResult(
          attendu: null,
          saisi: got[j - 1],
          type: TypeFauteDictee.enTrop,
          penalite: bareme.penaliteFaute,
        ));
        j--;
      }
    }

    final resultMots = aligned.reversed.toList();
    double totalPenalite = 0.0;
    int nbJustes = 0;
    final compteurs = <TypeFauteDictee, int>{};

    for (final mot in resultMots) {
      if (mot.estCorrect) {
        nbJustes++;
      } else {
        totalPenalite += mot.penalite;
        compteurs[mot.type] = (compteurs[mot.type] ?? 0) + 1;
      }
    }

    final rawNote = (20.0 - totalPenalite).clamp(0.0, 20.0);
    final noteArrondie = (rawNote * 2).round() / 2.0;

    return DicteeResult(
      mots: resultMots,
      noteSur20: noteArrondie,
      nbMotsAttendus: n,
      nbMotsJustes: nbJustes,
      compteursFautes: compteurs,
    );
  }

  static TypeFauteDictee _classifierErreur(String attendu, String saisi) {
    final a = attendu.toLowerCase();
    final s = saisi.toLowerCase();

    // 1. Faute d'accent uniquement
    if (CorrectionEngine.normaliserSansAccents(a) ==
        CorrectionEngine.normaliserSansAccents(s)) {
      // Vérifier si ce n'est pas un homophone connu (a/à, ou/où, la/là)
      for (final grp in _groupesHomophones) {
        if (grp.contains(a) && grp.contains(s)) {
          return TypeFauteDictee.homophone;
        }
      }
      return TypeFauteDictee.accent;
    }

    // 2. Homophones grammaticaux
    for (final grp in _groupesHomophones) {
      if (grp.contains(a) && grp.contains(s)) {
        return TypeFauteDictee.homophone;
      }
    }

    // 3. Faute d'accord (genre / nombre : -e, -s, -es, -x)
    final aBase = a.replaceAll(RegExp(r'(es|s|e|x)$'), '');
    final sBase = s.replaceAll(RegExp(r'(es|s|e|x)$'), '');
    if (aBase.length >= 3 && aBase == sBase) {
      return TypeFauteDictee.accord;
    }

    // 4. Faute de conjugaison (même radical >= 3 lettres + terminaisons verbales)
    if (a.length >= 4 && s.length >= 4 && a.substring(0, 3) == s.substring(0, 3)) {
      final aHasTerm = _terminaisonsVerbales.any((t) => a.endsWith(t));
      final sHasTerm = _terminaisonsVerbales.any((t) => s.endsWith(t));
      if (aHasTerm && sHasTerm) {
        return TypeFauteDictee.conjugaison;
      }
    }

    return TypeFauteDictee.orthographe;
  }
}
