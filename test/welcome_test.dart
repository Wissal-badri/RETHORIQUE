import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rhetorique/screens/onboarding_level_screen.dart';
import 'package:rhetorique/screens/welcome_screen.dart';
import 'package:rhetorique/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Le bouton Commencer ouvre le choix du niveau au premier lancement', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();

    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ChangeNotifierProvider<StorageService>.value(
        value: storage,
        child: const MaterialApp(home: WelcomeScreen()),
      ),
    );

    expect(find.byKey(const Key('bouton_commencer')), findsOneWidget);
    await tester.tap(find.byKey(const Key('bouton_commencer')));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.byType(OnboardingLevelScreen), findsOneWidget);
  });
}
