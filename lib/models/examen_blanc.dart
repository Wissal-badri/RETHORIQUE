import 'exercice.dart';

class ExamenConfig {
  final String titre;
  final String niveauCode;
  final String niveauLibelle;
  final Set<String> competences; // vide = toutes
  final int nbQuestions;
  final int dureeMinutes;
  final bool includeProductionEcrite;
  final String? sujetProductionEcrite;

  const ExamenConfig({
    required this.titre,
    required this.niveauCode,
    required this.niveauLibelle,
    this.competences = const {},
    this.nbQuestions = 15,
    this.dureeMinutes = 30,
    this.includeProductionEcrite = false,
    this.sujetProductionEcrite,
  });

  /// Modèle prédéfini : Examen régional 3AC
  factory ExamenConfig.regional3AC() => const ExamenConfig(
        titre: 'Examen régional blanc — 3ème AC',
        niveauCode: '3ac',
        niveauLibelle: '3ème Année Collège',
        competences: {},
        nbQuestions: 20,
        dureeMinutes: 45,
        includeProductionEcrite: true,
        sujetProductionEcrite:
            'Rédigez un récit cohérent (12 à 15 lignes) dans lequel vous racontez un événement marquant de votre vie scolaire qui vous a appris une leçon importante. Respectez les étapes du schéma narratif et les temps du récit (imparfait / passé simple).',
      );

  /// Modèle prédéfini : Examen régional 1ère Bac
  factory ExamenConfig.regional1Bac() => const ExamenConfig(
        titre: 'Examen régional blanc — 1ère Bac',
        niveauCode: '1bac',
        niveauLibelle: '1ère Année Baccalauréat',
        competences: {},
        nbQuestions: 20,
        dureeMinutes: 60,
        includeProductionEcrite: true,
        sujetProductionEcrite:
            '« Certains pensent que la lecture des œuvres littéraires classiques est dépassée à l’ère du numérique ; d’autres estiment au contraire qu’elle reste indispensable à la formation de l’esprit. »\nDéveloppez votre point de vue dans un texte argumentatif structuré (plan dialectique ou analytique) en vous appuyant sur des arguments précis et des exemples tirés des œuvres au programme.',
      );

  /// Modèle prédéfini : Examen national 2ème Bac
  factory ExamenConfig.national2Bac() => const ExamenConfig(
        titre: 'Examen national blanc — 2ème Bac',
        niveauCode: '2bac',
        niveauLibelle: '2ème Année Baccalauréat',
        competences: {},
        nbQuestions: 20,
        dureeMinutes: 120,
        includeProductionEcrite: true,
        sujetProductionEcrite:
            '« Dans Le Père Goriot, Balzac montre une société où l’argent remplace les sentiments. » Pensez-vous que l’argent soit, aujourd’hui encore, un obstacle aux relations humaines sincères ?\nRédigez un texte argumentatif bien structuré (introduction, développement en deux parties, conclusion) en vous appuyant sur des arguments précis et des exemples tirés de vos lectures et de votre expérience.',
      );
}

class ExamenQuestionItem {
  final String id;
  final String leconId;
  final String leconTitre;
  final String competence;
  final String exerciceType;
  final String consigne;
  final Question question;
  final int difficulte; // 1 = facile, 2 = moyen, 3 = difficile

  const ExamenQuestionItem({
    required this.id,
    required this.leconId,
    required this.leconTitre,
    required this.competence,
    required this.exerciceType,
    required this.consigne,
    required this.question,
    required this.difficulte,
  });
}

class CompetenceScore {
  final String competence;
  final int correct;
  final int total;

  const CompetenceScore({
    required this.competence,
    required this.correct,
    required this.total,
  });

  double get pourcentage => total > 0 ? (correct / total) * 100.0 : 0.0;
}

class ExamenQuestionFeedback {
  final ExamenQuestionItem item;
  final bool estCorrect;
  final String reponseEleveAffichee;
  final String bonneReponseAffichee;

  const ExamenQuestionFeedback({
    required this.item,
    required this.estCorrect,
    required this.reponseEleveAffichee,
    required this.bonneReponseAffichee,
  });
}

class ExamenResult {
  final ExamenConfig config;
  final DateTime date;
  final int dureeUtiliseeSecondes;
  final int scoreBrut;
  final int totalQuestions;
  final double noteSur20;
  final Map<String, CompetenceScore> parCompetence;
  final List<ExamenQuestionFeedback> details;

  const ExamenResult({
    required this.config,
    required this.date,
    required this.dureeUtiliseeSecondes,
    required this.scoreBrut,
    required this.totalQuestions,
    required this.noteSur20,
    required this.parCompetence,
    required this.details,
  });

  String get mention {
    if (noteSur20 >= 16.0) return 'Très Bien';
    if (noteSur20 >= 14.0) return 'Bien';
    if (noteSur20 >= 12.0) return 'Assez Bien';
    if (noteSur20 >= 10.0) return 'Passable';
    return 'À renforcer';
  }

  bool get estReussi => noteSur20 >= 10.0;
}

class ExamenHistoryEntry {
  final String titre;
  final String niveauCode;
  final double noteSur20;
  final int scoreBrut;
  final int totalQuestions;
  final String dateIso;

  const ExamenHistoryEntry({
    required this.titre,
    required this.niveauCode,
    required this.noteSur20,
    required this.scoreBrut,
    required this.totalQuestions,
    required this.dateIso,
  });

  factory ExamenHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ExamenHistoryEntry(
      titre: json['titre'] as String? ?? 'Examen blanc',
      niveauCode: json['niveauCode'] as String? ?? '3ac',
      noteSur20: (json['noteSur20'] as num?)?.toDouble() ?? 0.0,
      scoreBrut: (json['scoreBrut'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      dateIso: json['dateIso'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'titre': titre,
        'niveauCode': niveauCode,
        'noteSur20': noteSur20,
        'scoreBrut': scoreBrut,
        'totalQuestions': totalQuestions,
        'dateIso': dateIso,
      };
}
