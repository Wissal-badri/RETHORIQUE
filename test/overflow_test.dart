import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rhetorique/models/exercice.dart';
import 'package:rhetorique/models/lecon.dart';
import 'package:rhetorique/models/niveau.dart';
import 'package:rhetorique/screens/a_propos_screen.dart';
import 'package:rhetorique/screens/badges_screen.dart';
import 'package:rhetorique/screens/carnet_erreurs_screen.dart';
import 'package:rhetorique/screens/conjugueur_screen.dart';
import 'package:rhetorique/screens/dashboard_screen.dart';
import 'package:rhetorique/screens/dictee_screen.dart';
import 'package:rhetorique/screens/dictionnaire_screen.dart';
import 'package:rhetorique/screens/examen_config_screen.dart';
import 'package:rhetorique/screens/flashcards_hub_screen.dart';
import 'package:rhetorique/screens/global_search_screen.dart';
import 'package:rhetorique/screens/guide_screen.dart';
import 'package:rhetorique/screens/home_screen.dart';
import 'package:rhetorique/screens/lecon_screen.dart';
import 'package:rhetorique/screens/mes_revisions_screen.dart';
import 'package:rhetorique/screens/niveau_screen.dart';
import 'package:rhetorique/screens/onboarding_level_screen.dart';
import 'package:rhetorique/screens/schemas_gallery_screen.dart';
import 'package:rhetorique/services/data_service.dart';
import 'package:rhetorique/services/error_notebook_service.dart';
import 'package:rhetorique/services/exam_generator_service.dart';
import 'package:rhetorique/services/flashcard_service.dart';
import 'package:rhetorique/services/gamification_service.dart';
import 'package:rhetorique/services/storage_service.dart';
import 'package:rhetorique/services/tts_service.dart';
import 'package:rhetorique/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDataService extends DataService {
  final List<Niveau> _niveaux;
  _FakeDataService(this._niveaux);

  @override
  Future<List<Niveau>> getTousNiveaux() async => _niveaux;

  @override
  Future<Niveau> getNiveau(String code) async =>
      _niveaux.firstWhere((n) => n.code == code, orElse: () => _niveaux.first);
}

Niveau _sampleNiveau() {
  return Niveau(
    code: '3ac',
    nom: '3ème Année Collège',
    description: 'Préparation complète à l’examen régional',
    lecons: [
      Lecon(
        id: '3ac_sample',
        niveau: '3ème AC',
        categorie: 'gram',
        competence: Competences.grammaire,
        titre: 'La subordonnée circonstancielle de cause et de conséquence',
        aValider: false,
        contenu: [
          BlocParagraphe(texte: 'Introduction très claire avec **mots en gras**.'),
          BlocTableau(
            entetes: ['Relation', 'Conjonctions', 'Exemple'],
            lignes: [
              ['Cause', 'parce que, puisque', 'Il réussit parce qu’il travaille.'],
            ],
          ),
          BlocRetenir(texte: 'Vérifiez toujours le mode verbal après la conjonction.'),
        ],
        exercices: [
          Exercice(
            id: 'ex_ov_1',
            titre: 'Exercice 1',
            type: 'qcm',
            consigne: 'Choisissez.',
            questions: [
              Question(enonce: 'Q1', options: ['A', 'B'], reponse: 0, explication: 'Exp'),
            ],
          ),
        ],
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpAtMobileSize(WidgetTester tester, Widget screen, List<Niveau> niveaux) async {
    SharedPreferences.setMockInitialValues({'v2_onboarding_done': true});
    final storage = StorageService();
    await storage.init();

    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<DataService>.value(value: _FakeDataService(niveaux)),
          ChangeNotifierProvider<StorageService>.value(value: storage),
          ChangeNotifierProvider<ErrorNotebookService>.value(value: ErrorNotebookService(storage)),
          ChangeNotifierProvider<ExamGeneratorService>.value(value: ExamGeneratorService(storage)),
          ChangeNotifierProvider<FlashcardService>.value(value: FlashcardService(storage)),
          ChangeNotifierProvider<GamificationService>.value(value: GamificationService(storage)),
          ChangeNotifierProvider<TtsService>.value(value: TtsService()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: screen,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  }

  final niveau = _sampleNiveau();
  final niveaux = [niveau];

  final screens = <String, Widget Function()>{
    'HomeScreen': () => const HomeScreen(),
    'OnboardingLevelScreen': () => OnboardingLevelScreen(onFinished: () {}),
    'NiveauScreen': () => NiveauScreen(niveau: niveau),
    'LeconScreen': () => LeconScreen(lecon: niveau.lecons.first),
    'AProposScreen': () => const AProposScreen(),
    'MesRevisionsScreen': () => const MesRevisionsScreen(),
    'CarnetErreursScreen': () => const CarnetErreursScreen(),
    'GlobalSearchScreen': () => const GlobalSearchScreen(),
    'ExamenConfigScreen': () => const ExamenConfigScreen(),
    'FlashcardsHubScreen': () => const FlashcardsHubScreen(),
    'BadgesScreen': () => const BadgesScreen(),
    'ConjugueurScreen': () => const ConjugueurScreen(),
    'DictionnaireScreen': () => const DictionnaireScreen(),
    'DicteeScreen': () => const DicteeScreen(),
    'DashboardScreen': () => const DashboardScreen(),
    'GuideScreen': () => const GuideScreen(),
    'SchemasGalleryScreen': () => const SchemasGalleryScreen(),
  };

  for (final entry in screens.entries) {
    testWidgets('Aucun overflow à 360px sur ${entry.key}', (tester) async {
      await pumpAtMobileSize(tester, entry.value(), niveaux);
    });
  }
}
