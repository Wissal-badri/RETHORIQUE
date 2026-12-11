import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rhetorique/screens/onboarding_level_screen.dart';
import 'package:rhetorique/services/data_service.dart';
import 'package:rhetorique/services/pdf_export_service.dart';
import 'package:rhetorique/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('le niveau 2ème Bac se charge avec ses leçons et exercices', () async {
    final niveau = await DataService().getNiveau('2bac');
    expect(niveau.code, '2bac');
    expect(niveau.lecons.length, greaterThanOrEqualTo(10));
    expect(niveau.lecons.every((l) => l.exercices.isNotEmpty), isTrue);
    expect(DataService.codesNiveaux, contains('2bac'));
  });

  test('le nom de l’élève est enregistré et transmis aux PDF', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    expect(storage.hasUserName, isFalse);
    await storage.setUserName('  Sara Badri ');
    expect(storage.userName, 'Sara Badri');
    expect(PdfExportService.nomEleve, 'Sara Badri');

    final relu = StorageService();
    await relu.init();
    expect(relu.userName, 'Sara Badri');
  });

  testWidgets('le premier lancement exige un nom avant de continuer', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    var fini = false;

    tester.view.physicalSize = const Size(1080, 4200);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ChangeNotifierProvider<StorageService>.value(
      value: storage,
      child: MaterialApp(home: OnboardingLevelScreen(onFinished: () => fini = true)),
    ));

    final passer = find.text('Passer et voir tous les niveaux');
    await tester.tap(passer, warnIfMissed: false);
    await tester.pump();
    expect(fini, isFalse);

    await tester.enterText(find.byKey(const Key('champ_nom_eleve')), 'Karim');
    await tester.pump();
    await tester.tap(passer);
    await tester.pumpAndSettle();
    expect(fini, isTrue);
    expect(storage.userName, 'Karim');
  });
}
