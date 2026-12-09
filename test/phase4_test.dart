import 'package:flutter_test/flutter_test.dart';
import 'package:rhetorique/models/exercice.dart';
import 'package:rhetorique/models/lecon.dart';
import 'package:rhetorique/models/niveau.dart';
import 'package:rhetorique/services/backup_service.dart';
import 'package:rhetorique/services/exam_generator_service.dart';
import 'package:rhetorique/services/gamification_service.dart';
import 'package:rhetorique/services/stats_service.dart';
import 'package:rhetorique/services/storage_service.dart';
import 'package:rhetorique/theme/theme_palette.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 4.1 — StatsService (Tableau de bord)', () {
    late StorageService storage;
    late ExamGeneratorService exams;
    late GamificationService gamif;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      exams = ExamGeneratorService(storage);
      gamif = GamificationService(storage);
    });

    test('Agrège par compétence, identifie points forts/faibles et construit la courbe', () async {
      final niveau = Niveau(
        code: '3ac',
        nom: '3ème AC',
        description: 'Test',
        lecons: [
          Lecon(
            id: 'l_fort',
            niveau: '3ème AC',
            categorie: 'gram',
            competence: Competences.grammaire,
            titre: 'La cause',
            aValider: false,
            contenu: const [],
            exercices: [
              Exercice(id: 'ex_fort', titre: 'Ex', type: 'qcm', consigne: 'C', questions: const []),
            ],
          ),
          Lecon(
            id: 'l_faible',
            niveau: '3ème AC',
            categorie: 'orth',
            competence: Competences.orthographe,
            titre: 'Participe passé',
            aValider: false,
            contenu: const [],
            exercices: [
              Exercice(id: 'ex_faible', titre: 'Ex', type: 'qcm', consigne: 'C', questions: const []),
            ],
          ),
        ],
      );

      await storage.saveScore(exerciceId: 'ex_fort', leconId: 'l_fort', score: 9, total: 10);
      await storage.saveScore(exerciceId: 'ex_faible', leconId: 'l_faible', score: 4, total: 10);
      await gamif.recordActivity();

      final snap = StatsService.compute(
        niveaux: [niveau],
        storage: storage,
        examService: exams,
        gamification: gamif,
      );

      expect(snap.totalExercicesFait, 2);
      expect(snap.totalLeconsValidees, 1);
      expect(snap.moyenneGlobalePct, closeTo(65.0, 0.1));
      expect(snap.pointsForts.first.lecon.id, 'l_fort');
      expect(snap.pointsFaibles.first.lecon.id, 'l_faible');
      expect(snap.parCompetence.firstWhere((c) => c.code == Competences.grammaire).pourcentage, closeTo(90.0, 0.1));
      expect(snap.parCompetence.firstWhere((c) => c.code == Competences.orthographe).pourcentage, closeTo(40.0, 0.1));
      expect(snap.evolution30Jours, isNotEmpty);
    });
  });

  group('Phase 4.3 — BackupService (Sauvegarde et restauration JSON)', () {
    test('Export, aperçu et restauration complète round-trip', () async {
      SharedPreferences.setMockInitialValues({});
      final storage1 = StorageService();
      await storage1.init();

      await storage1.setReadingTheme(AppReadingTheme.nuit);
      await storage1.toggleFavorite('3ac-l01');
      await storage1.saveNote('3ac-l01', 'Note importante à conserver');
      await storage1.saveScore(exerciceId: 'ex_1', leconId: '3ac-l01', score: 8, total: 10);

      final exported = BackupService.exportBackupJson(storage1);
      final preview = BackupService.parseAndPreview(exported);

      expect(preview, isNotNull);
      expect(preview!.nbScores, 1);
      expect(preview.nbFavoris, 1);
      expect(preview.nbNotes, 1);

      // Rejeter un JSON invalide
      expect(BackupService.parseAndPreview('{"app":"Autre"}'), isNull);
      expect(BackupService.parseAndPreview('pas du json'), isNull);

      // Restaurer dans une instance vide
      SharedPreferences.setMockInitialValues({});
      final storage2 = StorageService();
      await storage2.init();
      await BackupService.applyRestore(storage2, preview);

      expect(storage2.readingTheme, AppReadingTheme.nuit);
      expect(storage2.isFavorite('3ac-l01'), isTrue);
      expect(storage2.getNote('3ac-l01'), 'Note importante à conserver');
      expect(storage2.getBestScore('ex_1'), 8);
    });
  });
}
