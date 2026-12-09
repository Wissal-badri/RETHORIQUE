import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_level_screen.dart';
import 'services/data_service.dart';
import 'services/error_notebook_service.dart';
import 'services/exam_generator_service.dart';
import 'services/flashcard_service.dart';
import 'services/gamification_service.dart';
import 'services/storage_service.dart';
import 'services/tts_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  await storageService.init();

  final errorNotebookService = ErrorNotebookService(storageService);
  final examService = ExamGeneratorService(storageService);
  final flashcardService = FlashcardService(storageService);
  final gamificationService = GamificationService(storageService);
  final ttsService = TtsService();

  runApp(
    RhetoriqueApp(
      storageService: storageService,
      errorNotebookService: errorNotebookService,
      examService: examService,
      flashcardService: flashcardService,
      gamificationService: gamificationService,
      ttsService: ttsService,
    ),
  );
}

class RhetoriqueApp extends StatelessWidget {
  final StorageService? storageService;
  final DataService? dataService;
  final ErrorNotebookService? errorNotebookService;
  final ExamGeneratorService? examService;
  final FlashcardService? flashcardService;
  final GamificationService? gamificationService;
  final TtsService? ttsService;

  const RhetoriqueApp({
    super.key,
    this.storageService,
    this.dataService,
    this.errorNotebookService,
    this.examService,
    this.flashcardService,
    this.gamificationService,
    this.ttsService,
  });

  @override
  Widget build(BuildContext context) {
    final storage = storageService ?? StorageService();
    final data = dataService ?? DataService();
    final errors = errorNotebookService ?? ErrorNotebookService(storage);
    final exams = examService ?? ExamGeneratorService(storage);
    final flashcards = flashcardService ?? FlashcardService(storage);
    final gamif = gamificationService ?? GamificationService(storage);
    final tts = ttsService ?? TtsService();

    return MultiProvider(
      providers: [
        Provider<DataService>.value(value: data),
        ChangeNotifierProvider<StorageService>.value(value: storage),
        ChangeNotifierProvider<ErrorNotebookService>.value(value: errors),
        ChangeNotifierProvider<ExamGeneratorService>.value(value: exams),
        ChangeNotifierProvider<FlashcardService>.value(value: flashcards),
        ChangeNotifierProvider<GamificationService>.value(value: gamif),
        ChangeNotifierProvider<TtsService>.value(value: tts),
      ],
      child: Consumer<StorageService>(
        builder: (context, store, _) {
          final mode = store.readingTheme;
          ThemeMode themeMode;
          ThemeData light;
          ThemeData dark = AppTheme.darkTheme;

          switch (mode) {
            case AppReadingTheme.parchemin:
              themeMode = ThemeMode.light;
              light = AppTheme.lightTheme;
              break;
            case AppReadingTheme.sepia:
              themeMode = ThemeMode.light;
              light = AppTheme.sepiaTheme;
              break;
            case AppReadingTheme.nuit:
              themeMode = ThemeMode.dark;
              light = AppTheme.lightTheme;
              break;
            case AppReadingTheme.system:
              themeMode = ThemeMode.system;
              light = AppTheme.lightTheme;
              break;
          }

          return MaterialApp(
            title: 'Rhétorique — L’art de Molière',
            debugShowCheckedModeBanner: false,
            theme: light,
            darkTheme: dark,
            themeMode: themeMode,
            home: store.isInitialized && !store.hasCompletedOnboarding
                ? OnboardingLevelScreen(onFinished: () {})
                : const HomeScreen(),
          );
        },
      ),
    );
  }
}
