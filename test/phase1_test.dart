import 'package:flutter_test/flutter_test.dart';
import 'package:rhetorique/models/exercice.dart';
import 'package:rhetorique/models/lecon.dart';
import 'package:rhetorique/models/niveau.dart';
import 'package:rhetorique/services/correction_engine.dart';
import 'package:rhetorique/services/error_notebook_service.dart';
import 'package:rhetorique/services/global_search_service.dart';
import 'package:rhetorique/services/storage_service.dart';
import 'package:rhetorique/theme/theme_palette.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Préalable — Compétences et tags', () {
    test('Lecon.fromJson utilise grammaire par défaut si competence est absente', () {
      final lecon = Lecon.fromJson({
        'id': 'test_1',
        'niveau': '3ème AC',
        'categorie': 'gram',
        'titre': 'La phrase complexe',
        'contenu': [],
        'exercices': [],
      });

      expect(lecon.competence, Competences.grammaire);
      expect(lecon.competenceLibelle, 'Grammaire');
      expect(lecon.tags, isEmpty);
    });

    test('Lecon.fromJson lit competence et tags, et Exercice hérite ou surcharge', () {
      final lecon = Lecon.fromJson({
        'id': 'test_2',
        'niveau': '3ème AC',
        'categorie': 'orth',
        'competence': 'orthographe',
        'tags': ['participe_passe', 'avoir'],
        'titre': 'L’accord du participe passé',
        'contenu': [],
        'exercices': [
          {
            'id': 'ex_herite',
            'titre': 'Ex 1',
            'type': 'qcm',
            'consigne': 'Choisissez.',
            'questions': [],
          },
          {
            'id': 'ex_surcharge',
            'titre': 'Ex 2',
            'type': 'qcm',
            'competence': 'conjugaison',
            'consigne': 'Conjuguez.',
            'questions': [],
          },
        ],
      });

      expect(lecon.competence, 'orthographe');
      expect(lecon.tags, ['participe_passe', 'avoir']);
      expect(lecon.competencePourExercice(lecon.exercices[0]), 'orthographe');
      expect(lecon.competencePourExercice(lecon.exercices[1]), 'conjugaison');
    });
  });

  group('Phase 1.1 & 1.2 — StorageService (thème, favoris, notes, marque-page, surlignage)', () {
    late StorageService storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
    });

    test('Persistance du thème de lecture', () async {
      expect(storage.readingTheme, AppReadingTheme.parchemin);

      await storage.setReadingTheme(AppReadingTheme.nuit);
      expect(storage.readingTheme, AppReadingTheme.nuit);

      await storage.setReadingTheme(AppReadingTheme.sepia);
      expect(storage.readingTheme, AppReadingTheme.sepia);

      await storage.setReadingTheme(AppReadingTheme.system);
      expect(storage.readingTheme, AppReadingTheme.system);
    });

    test('Favoris, notes personnelles, marque-page et surlignages', () async {
      expect(storage.isFavorite('3ac_01'), isFalse);
      await storage.toggleFavorite('3ac_01');
      expect(storage.isFavorite('3ac_01'), isTrue);
      expect(storage.favorites, contains('3ac_01'));

      await storage.toggleFavorite('3ac_01');
      expect(storage.isFavorite('3ac_01'), isFalse);

      await storage.saveNote('3ac_01', 'Revoir la règle du COD avant le verbe.');
      expect(storage.hasNote('3ac_01'), isTrue);
      expect(storage.getNote('3ac_01'), 'Revoir la règle du COD avant le verbe.');

      await storage.saveNote('3ac_01', '   ');
      expect(storage.hasNote('3ac_01'), isFalse);

      await storage.saveBookmarkOffset('3ac_01', 420.5);
      expect(storage.getBookmarkOffset('3ac_01'), closeTo(420.5, 0.01));

      await storage.toggleHighlight('3ac_01', 2);
      expect(storage.getHighlights('3ac_01'), contains(2));
      await storage.toggleHighlight('3ac_01', 2);
      expect(storage.getHighlights('3ac_01'), isNot(contains(2)));
    });
  });

  group('Phase 1.3 — ErrorNotebookService (Carnet d’erreurs)', () {
    late StorageService storage;
    late ErrorNotebookService notebook;
    late Lecon sampleLecon;
    late Exercice sampleExercice;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = StorageService();
      await storage.init();
      notebook = ErrorNotebookService(storage);

      sampleExercice = Exercice(
        id: 'ex_pp_1',
        titre: 'Accord du participe passé',
        type: 'qcm',
        consigne: 'Choisissez la bonne forme.',
        questions: [
          Question(
            enonce: 'Les fleurs que j’ai ___.',
            options: ['cueilli', 'cueillies'],
            reponse: 1,
            explication: 'Le COD « que » (= les fleurs, fém. plur.) est placé avant avoir.',
          ),
          Question(
            enonce: 'Ils sont ___.',
            options: ['parti', 'partis'],
            reponse: 1,
            explication: 'Avec être, accord avec le sujet « Ils ».',
          ),
        ],
      );

      sampleLecon = Lecon(
        id: '3ac_pp',
        niveau: '3ème AC',
        categorie: 'orth',
        competence: Competences.orthographe,
        titre: 'L’accord du participe passé',
        aValider: false,
        contenu: const [],
        exercices: [sampleExercice],
      );
    });

    test('Une question ratée entre dans le carnet et en sort après 2 réussites consécutives', () async {
      // Tentative 1 : Q0 ratée, Q1 réussie
      final resFail = CorrectionEngine.corrigerExercice(sampleExercice, {0: 0, 1: 1});
      await notebook.recordExerciceResult(
        lecon: sampleLecon,
        niveauCode: '3ac',
        result: resFail,
      );

      expect(notebook.count, 1);
      expect(notebook.allErrors.first.consecutiveSuccesses, 0);
      expect(notebook.allErrors.first.competence, Competences.orthographe);
      expect(notebook.allErrors.first.niveauCode, '3ac');

      // Tentative 2 : Q0 réussie (1/2) -> reste dans le carnet
      final resSuccess1 = CorrectionEngine.corrigerExercice(sampleExercice, {0: 1, 1: 1});
      await notebook.recordExerciceResult(
        lecon: sampleLecon,
        niveauCode: '3ac',
        result: resSuccess1,
      );
      expect(notebook.count, 1);
      expect(notebook.allErrors.first.consecutiveSuccesses, 1);

      // Tentative 3 : Q0 ratée à nouveau -> compteur remis à 0
      await notebook.recordExerciceResult(
        lecon: sampleLecon,
        niveauCode: '3ac',
        result: resFail,
      );
      expect(notebook.count, 1);
      expect(notebook.allErrors.first.consecutiveSuccesses, 0);

      // Tentative 4 & 5 : 2 réussites consécutives -> sortie automatique du carnet
      await notebook.recordExerciceResult(
        lecon: sampleLecon,
        niveauCode: '3ac',
        result: resSuccess1,
      );
      expect(notebook.count, 1);
      await notebook.recordExerciceResult(
        lecon: sampleLecon,
        niveauCode: '3ac',
        result: resSuccess1,
      );
      expect(notebook.count, 0);
    });

    test('Filtrage et génération de leçon de révision', () async {
      final resFail = CorrectionEngine.corrigerExercice(sampleExercice, {0: 0, 1: 0});
      await notebook.recordExerciceResult(
        lecon: sampleLecon,
        niveauCode: '3ac',
        result: resFail,
      );

      expect(notebook.filter(niveauCode: '3ac').length, 2);
      expect(notebook.filter(niveauCode: '1bac').length, 0);
      expect(notebook.filter(competence: Competences.orthographe).length, 2);
      expect(notebook.filter(competence: Competences.grammaire).length, 0);

      final revLecon = notebook.buildRevisionLecon(notebook.allErrors);
      expect(revLecon, isNotNull);
      expect(revLecon!.exercices.length, 1);
      expect(revLecon.exercices.first.questions.length, 2);
    });
  });

  group('Phase 1.4 — GlobalSearchService (Recherche multi-niveaux)', () {
    final niveaux = [
      Niveau(
        code: '3ac',
        nom: '3ème Année Collège',
        description: 'Préparation au régional',
        lecons: [
          Lecon(
            id: '3ac_pp',
            niveau: '3ème AC',
            categorie: 'orth',
            competence: Competences.orthographe,
            tags: const ['participe_passe', 'cod'],
            titre: 'L’accord du participe passé',
            aValider: false,
            contenu: [
              BlocParagraphe(
                texte: 'Avec l’auxiliaire avoir, le participe passé s’accorde avec le COD placé avant.',
              ),
              BlocSchema(id: 'arbre_participe_passe'),
            ],
            exercices: const [],
          ),
        ],
      ),
      Niveau(
        code: '1bac',
        nom: '1ère Année Bac',
        description: 'Examen régional',
        lecons: [
          Lecon(
            id: '1bac_fig',
            niveau: '1ère Bac',
            categorie: 'style',
            competence: Competences.style,
            titre: 'Les figures de style',
            aValider: false,
            contenu: [
              BlocSousTitre(texte: 'La métaphore'),
              BlocParagraphe(texte: 'Une comparaison sans outil de comparaison.'),
            ],
            exercices: const [],
          ),
        ],
      ),
    ];

    test('Recherche insensible aux accents et à la casse', () {
      final grouped = GlobalSearchService.searchAll(niveaux, 'participe passe');
      final allHits = grouped.values.expand((v) => v).toList();
      expect(allHits, isNotEmpty);
      expect(allHits.first.lecon.id, '3ac_pp');
      expect(allHits.first.niveau.code, '3ac');
    });

    test('Recherche dans les sections et renvoie le bon blockIndex', () {
      final grouped = GlobalSearchService.searchAll(niveaux, 'metaphore');
      final allHits = grouped.values.expand((v) => v).toList();
      expect(allHits.length, 1);
      expect(allHits.first.lecon.id, '1bac_fig');
      expect(allHits.first.blockIndex, 0);
      expect(allHits.first.snippet.toLowerCase(), contains('métaphore'));
    });

    test('Recherche dans les schémas', () {
      final grouped = GlobalSearchService.searchAll(niveaux, 'arbre');
      final allHits = grouped.values.expand((v) => v).toList();
      expect(allHits.length, 1);
      expect(allHits.first.blockIndex, 1);
      expect(allHits.first.matchSource, 'Schéma');
    });
  });
}
