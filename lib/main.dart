import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'services/data_service.dart';
import 'services/error_notebook_service.dart';
import 'services/exam_generator_service.dart';
import 'services/flashcard_service.dart';
import 'services/gamification_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  await storageService.init();

  final errorNotebookService = ErrorNotebookService(storageService);
  final examService = ExamGeneratorService(storageService);
  final flashcardService = FlashcardService(storageService);
  final gamificationService = GamificationService(storageService);

  runApp(
    RhetoriqueApp(
      storageService: storageService,
      errorNotebookService: errorNotebookService,
      examService: examService,
      flashcardService: flashcardService,
      gamificationService: gamificationService,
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

  const RhetoriqueApp({
    super.key,
    this.storageService,
    this.dataService,
    this.errorNotebookService,
    this.examService,
    this.flashcardService,
    this.gamificationService,
  });

  @override
  Widget build(BuildContext context) {
    final storage = storageService ?? StorageService();
    final data = dataService ?? DataService();
    final errors = errorNotebookService ?? ErrorNotebookService(storage);
    final exams = examService ?? ExamGeneratorService(storage);
    final flashcards = flashcardService ?? FlashcardService(storage);
    final gamif = gamificationService ?? GamificationService(storage);

    return MultiProvider(
      providers: [
        Provider<DataService>.value(value: data),
        ChangeNotifierProvider<StorageService>.value(value: storage),
        ChangeNotifierProvider<ErrorNotebookService>.value(value: errors),
        ChangeNotifierProvider<ExamGeneratorService>.value(value: exams),
        ChangeNotifierProvider<FlashcardService>.value(value: flashcards),
        ChangeNotifierProvider<GamificationService>.value(value: gamif),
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
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
