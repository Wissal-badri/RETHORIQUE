import 'package:flutter_test/flutter_test.dart';
import 'package:rhetorique/models/examen_blanc.dart';
import 'package:rhetorique/models/exercice.dart';
import 'package:rhetorique/models/flashcard.dart';
import 'package:rhetorique/models/lecon.dart';
import 'package:rhetorique/models/niveau.dart';
import 'package:rhetorique/services/correction_engine.dart';
import 'package:rhetorique/services/error_notebook_service.dart';
import 'package:rhetorique/services/exam_generator_service.dart';
import 'package:rhetorique/services/flashcard_service.dart';
import 'package:rhetorique/services/gamification_service.dart';
import 'package:rhetorique/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Niveau _buildSampleNiveau() {
  return Niveau(
    code: '3ac',
    nom: '3ème Année Collège',
    description: 'Test',
    lecons: [
      Lecon(
        id: '3ac_gram',
        niveau: '3ème AC',
        categorie: 'gram',
        competence: Competences.grammaire,
        titre: 'La cause et la conséquence',
        aValider: false,
        contenu: [
          BlocRetenir(texte: '**Parce que** introduit la cause ; **donc** introduit la conséquence.'),
          BlocTableau(
            entetes: ['Connecteur', 'Valeur'],
            lignes: [
              ['parce que', 'Cause'],
              ['tellement... que', 'Conséquence'],
            ],
          ),
        ],
        exercices: [
          Exercice(
            id: 'ex_g1',
            titre: 'Ex Gram',
            type: 'qcm',
            consigne: 'Choisissez.',
            questions: [
              Question(enonce: 'G1', options: ['A', 'B'], reponse: 0, explication: 'Exp G1'),
              Question(enonce: 'G2', options: ['A', 'B'], reponse: 1, explication: 'Exp G2'),
              Question(enonce: 'G3', options: ['A', 'B'], reponse: 0, explication: 'Exp G3'),
            ],
          ),
        ],
      ),
      Lecon(
        id: '3ac_conj',
        niveau: '3ème AC',
        categorie: 'conj',
        competence: Competences.conjugaison,
        titre: 'Le subjonctif présent',
        aValider: false,
        contenu: [
          BlocRetenir(texte: 'Le subjonctif exprime le souhait, le doute ou l’obligation.'),
        ],
        exercices: [
          Exercice(
            id: 'ex_c1',
            titre: 'Ex Conj',
            type: 'trous',
            consigne: 'Complétez.',
            questions: [
              Question(enonce: 'Il faut que tu ___ (faire).', reponse: 'fasses', explication: 'Subjonctif de faire'),
              Question(enonce: 'Je veux qu’il ___ (être).', reponse: 'soit', explication: 'Subjonctif de être'),
              Question(enonce: 'Bien qu’elle ___ (aller).', reponse: 'aille', explication: 'Subjonctif de aller'),
            ],
          ),
        ],
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 2.1 — ExamGeneratorService (Examen blanc)', () {
    test('Tirage équilibré entre compétences sans doublons', () {
      final niveau = _buildSampleNiveau();
      final config = const ExamenConfig(
        titre: 'Test',
        niveauCode: '3ac',
        niveauLibelle: '3ème AC',
        nbQuestions: 4,
        dureeMinutes: 15,
      );

      final items = ExamGeneratorService.genererQuestions(
        niveau: niveau,
        config: config,
        seed: 42,
      );

      expect(items.length, 4);
      final uniqueIds = items.map((e) => e.id).toSet();
      expect(uniqueIds.length, 4);

      final comps = items.map((e) => e.competence).toSet();
      expect(comps, containsAll([Competences.grammaire, Competences.conjugaison]));
    });

    test('Calcul de la note sur 20, mention et détail par compétence', () {
      final niveau = _buildSampleNiveau();
      final config = const ExamenConfig(
        titre: 'Test Note',
        niveauCode: '3ac',
        niveauLibelle: '3ème AC',
        nbQuestions: 4,
        dureeMinutes: 15,
      );

      final items = ExamGeneratorService.genererQuestions(
        niveau: niveau,
        config: config,
        seed: 7,
      );

      // Répondre correctement aux 3 premières questions, rater la 4e -> 3/4 = 15/20 (Bien)
      final reponses = <int, dynamic>{};
      for (int i = 0; i < items.length; i++) {
        if (i < 3) {
          reponses[i] = items[i].question.reponse;
        } else {
          reponses[i] = items[i].exerciceType == 'qcm' ? 99 : 'faux_texte';
        }
      }

      final result = ExamGeneratorService.corrigerExamen(
        config: config,
        items: items,
        reponses: reponses,
        dureeUtiliseeSecondes: 320,
      );

      expect(result.scoreBrut, 3);
      expect(result.totalQuestions, 4);
      expect(result.noteSur20, 15.0);
      expect(result.mention, 'Bien');
      expect(result.estReussi, isTrue);
      expect(result.parCompetence.values.fold<int>(0, (s, c) => s + c.total), 4);
    });
  });

  group('Phase 2.2 — FlashcardService (Leitner 5 boîtes)', () {
    late StorageService storage;
    late FlashcardService fc;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      fc = FlashcardService(storage);
    });

    test('Algorithme de Leitner : intervalles 1, 2, 4, 8, 16 jours', () {
      final day0 = DateTime(2026, 5, 1);

      // Boîte 1 -> Je savais -> Boîte 2 (+2 jours)
      final p1 = FlashcardService.computeNextLeitner(1, LeitnerRating.savais, now: day0);
      expect(p1.box, 2);
      expect(DateTime.parse(p1.nextReviewIso).difference(day0).inDays, 2);

      // Boîte 2 -> Je savais -> Boîte 3 (+4 jours)
      final p2 = FlashcardService.computeNextLeitner(2, LeitnerRating.savais, now: day0);
      expect(p2.box, 3);
      expect(DateTime.parse(p2.nextReviewIso).difference(day0).inDays, 4);

      // Boîte 4 -> Je savais -> Boîte 5 (+16 jours)
      final p5 = FlashcardService.computeNextLeitner(4, LeitnerRating.savais, now: day0);
      expect(p5.box, 5);
      expect(DateTime.parse(p5.nextReviewIso).difference(day0).inDays, 16);

      // Boîte 3 -> Hésitant -> reste Boîte 3 (+1 jour)
      final pH = FlashcardService.computeNextLeitner(3, LeitnerRating.hesitant, now: day0);
      expect(pH.box, 3);
      expect(DateTime.parse(pH.nextReviewIso).difference(day0).inDays, 1);

      // Boîte 4 -> Je ne savais pas -> retour Boîte 1 (+1 jour)
      final pN = FlashcardService.computeNextLeitner(4, LeitnerRating.neSavaisPas, now: day0);
      expect(pN.box, 1);
      expect(DateTime.parse(pN.nextReviewIso).difference(day0).inDays, 1);
    });

    test('Génération automatique depuis les leçons et révision persistée', () async {
      final niveau = _buildSampleNiveau();
      final day0 = DateTime(2026, 5, 1);
      final deck = fc.buildDeck([niveau], now: day0);

      // 2 blocs retenir + 2 lignes tableau = 4 cartes
      expect(deck.length, 4);
      expect(fc.countDue(now: day0), 4);

      await fc.reviewCard(deck.first, LeitnerRating.savais, now: day0);
      expect(fc.countDue(now: day0), 3);
    });
  });

  group('Phase 2.3 — GamificationService (Streaks, Joker hebdomadaire, Défi, Badges)', () {
    late StorageService storage;
    late GamificationService gamif;
    late ErrorNotebookService errors;
    late ExamGeneratorService exams;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      gamif = GamificationService(storage);
      errors = ErrorNotebookService(storage);
      exams = ExamGeneratorService(storage);
    });

    test('Série de jours consécutifs et protection par 1 joker par semaine', () async {
      // Lundi 4 mai 2026
      final d1 = DateTime(2026, 5, 4);
      await gamif.recordActivity(now: d1);
      expect(gamif.streak.currentStreak, 1);

      // Mardi 5 mai (consécutif)
      final d2 = DateTime(2026, 5, 5);
      await gamif.recordActivity(now: d2);
      expect(gamif.streak.currentStreak, 2);

      // Même jour (mardi) -> ne double pas
      await gamif.recordActivity(now: d2);
      expect(gamif.streak.currentStreak, 2);

      // Jeudi 7 mai (1 jour manqué : mercredi) -> joker hebdomadaire sauve la série !
      final d4 = DateTime(2026, 5, 7);
      expect(gamif.hasWeeklyJokerAvailable(d4), isTrue);
      await gamif.recordActivity(now: d4);
      expect(gamif.streak.currentStreak, 3);
      expect(gamif.hasWeeklyJokerAvailable(d4), isFalse);

      // Samedi 9 mai (encore 1 jour manqué la même semaine : vendredi) -> plus de joker -> retour à 1
      final d6 = DateTime(2026, 5, 9);
      await gamif.recordActivity(now: d6);
      expect(gamif.streak.currentStreak, 1);
      expect(gamif.streak.bestStreak, 3);
    });

    test('Défi du jour priorise le carnet d’erreurs et débloque des badges', () async {
      final niveau = _buildSampleNiveau();
      final lecon = niveau.lecons.first;
      final ex = lecon.exercices.first;

      // Enregistrer une erreur dans le carnet
      final failRes = CorrectionEngine.corrigerExercice(ex, {0: 1, 1: 1, 2: 0});
      await errors.recordExerciceResult(lecon: lecon, niveauCode: '3ac', result: failRes);

      final challenge = gamif.buildDailyChallenge(
        niveaux: [niveau],
        errorNotebook: errors,
        now: DateTime(2026, 5, 10),
      );

      expect(challenge.questions.length, 5);
      // La question ratée (G1) doit être priorisée en tête du défi
      expect(challenge.questions.first.question.enonce, 'G1');

      // Valider un score parfait sur un exercice + un examen réussi -> badges débloqués
      await storage.saveScore(exerciceId: ex.id, leconId: lecon.id, score: 3, total: 3);
      await gamif.recordActivity(passedExam: true, completedDailyChallenge: true, dailyScore: 5);

      final badges = gamif.evaluateBadges(
        niveaux: [niveau],
        storage: storage,
        examService: exams,
      );
      expect(badges.firstWhere((b) => b.id == 'premier_pas').estDebloque, isTrue);
      expect(badges.firstWhere((b) => b.id == 'examen_reussi').estDebloque, isTrue);
    });
  });
}
