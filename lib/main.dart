import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'services/data_service.dart';
import 'services/error_notebook_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  await storageService.init();

  final errorNotebookService = ErrorNotebookService(storageService);

  runApp(
    RhetoriqueApp(
      storageService: storageService,
      errorNotebookService: errorNotebookService,
    ),
  );
}

class RhetoriqueApp extends StatelessWidget {
  final StorageService? storageService;
  final DataService? dataService;
  final ErrorNotebookService? errorNotebookService;

  const RhetoriqueApp({
    super.key,
    this.storageService,
    this.dataService,
    this.errorNotebookService,
  });

  @override
  Widget build(BuildContext context) {
    final storage = storageService ?? StorageService();
    final data = dataService ?? DataService();
    final errors = errorNotebookService ?? ErrorNotebookService(storage);

    return MultiProvider(
      providers: [
        Provider<DataService>.value(value: data),
        ChangeNotifierProvider<StorageService>.value(value: storage),
        ChangeNotifierProvider<ErrorNotebookService>.value(value: errors),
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
