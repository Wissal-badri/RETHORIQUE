import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rhetorique/models/exercice.dart';
import 'package:rhetorique/screens/generation_exercices_screen.dart';
import 'package:rhetorique/services/correction_engine.dart';
import 'package:rhetorique/services/data_service.dart';
import 'package:rhetorique/services/generateur_exercices_service.dart';
import 'package:rhetorique/services/pdf_export_service.dart';
import 'package:rhetorique/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final code in DataService.codesNiveaux) {
    test('200 séries de 8 exercices pour le niveau $code', () async {
      final niveaux = await DataService().getTousNiveaux();
      final series = GenerateurExercicesService.genererSeries(
        niveaux,
        ConfigGeneration(niveaux: [code], nbSeries: 200, exercicesParSerie: 8, graine: 42),
      );
      expect(series.length, 200);
      final signatures = <String>{};
      for (final s in series) {
        expect(s.exercices.length, 8, reason: 'série ${s.numero}');
        for (final e in s.exercices) {
          expect(e.questions, isNotEmpty, reason: '${e.id} vide');
        }
        // Pas deux fois la même question dans une série
        final enonces = s.exercices
            .where((e) => e.type != 'association')
            .expand((e) => e.questions.map((q) => '${e.type}|${q.enonce}'))
            .toList();
        expect(enonces.toSet().length, enonces.length, reason: 'doublon dans la série ${s.numero}');
        // La réponse ne doit jamais apparaître entre crochets dans la question
        for (final e in s.exercices.where((e) => e.type == 'trous' || e.type == 'transformation')) {
          for (final q in e.questions) {
            final rep = q.reponse.toString().toLowerCase();
            for (final m in RegExp(r'\[([^\]]+)\]').allMatches(q.enonce.toLowerCase())) {
              expect(m.group(1)!.trim() == rep, isFalse, reason: 'réponse visible : ${q.enonce}');
            }
          }
        }
        signatures.add(s.exercices.expand((e) => e.questions.map((q) => q.enonce)).join('|'));
      }
      expect(signatures.length, 200, reason: 'toutes les séries doivent être différentes');
    });
  }

  test('même tirage → mêmes séries ; plusieurs niveaux et compétences', () async {
    final niveaux = await DataService().getTousNiveaux();
    const cfg = ConfigGeneration(niveaux: ['1ac', '2ac', '3ac'], competences: {'conjugaison', 'grammaire'}, graine: 7);
    final a = GenerateurExercicesService.genererSeries(niveaux, cfg);
    final b = GenerateurExercicesService.genererSeries(niveaux, cfg);
    expect(a[57].exercices.map((e) => e.questions.first.enonce), b[57].exercices.map((e) => e.questions.first.enonce));
    expect(a.first.lecon.niveau, contains('1ère AC'));
  });

  test('les questions de conjugaison générées sont justes', () async {
    final niveaux = await DataService().getTousNiveaux();
    final series = GenerateurExercicesService.genererSeries(
      niveaux,
      const ConfigGeneration(niveaux: ['1bac'], competences: {'conjugaison'}, nbSeries: 30, graine: 3),
    );
    final conj = series.expand((s) => s.exercices).where((e) => e.consigne.startsWith('Conjuguez')).toList();
    expect(conj, isNotEmpty);
    for (final e in conj) {
      for (int i = 0; i < e.questions.length; i++) {
        final q = e.questions[i];
        expect(q.enonce, contains('____'));
        final res = CorrectionEngine.corrigerExercice(
          Exercice(id: 'x', titre: 't', consigne: 'c', type: 'trous', questions: [q]),
          {0: q.reponse.toString()},
        );
        expect(res.score, res.total, reason: q.enonce);
      }
    }
  });

  testWidgets('PDF de 200 séries de 8 exercices avec corrigé', (tester) async {
    // Les polices ne sont pas servies par le banc de test : on lit les fichiers du projet.
    tester.binding.defaultBinaryMessenger.setMockMessageHandler('flutter/assets', (message) async {
      final chemin = utf8.decode(message!.buffer.asUint8List(message.offsetInBytes, message.lengthInBytes));
      final f = File(Uri.decodeFull(chemin));
      if (!f.existsSync()) return null;
      final b = f.readAsBytesSync();
      return ByteData.sublistView(b);
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMessageHandler('flutter/assets', null));
    await tester.runAsync(() async {
    final niveaux = await DataService().getTousNiveaux();
    final series = GenerateurExercicesService.genererSeries(
      niveaux,
      const ConfigGeneration(niveaux: ['1ac', '1bac'], nbSeries: 200, graine: 11),
    );
    final sw = Stopwatch()..start();
    final bytes = await PdfExportService.buildSeriesExercicesPdf(
      series: series.map((s) => s.lecon).toList(),
      titre: 'Séries',
    );
    final pages = RegExp(r'/Type\s*/Page[^s]').allMatches(String.fromCharCodes(bytes)).length;
    // ignore: avoid_print
    print('PDF 200 séries : ${(bytes.length / 1024 / 1024).toStringAsFixed(1)} Mo, $pages pages, ${sw.elapsedMilliseconds} ms');
    expect(pages, greaterThanOrEqualTo(200));
    });
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('écran de génération : 200 séries de 8 exercices', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    await storage.setPreferredLevel('2bac');
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final data = DataService();
    await tester.runAsync(() => data.getTousNiveaux()); // remplit le cache
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<StorageService>.value(value: storage),
        Provider<DataService>.value(value: data),
      ],
      child: const MaterialApp(home: GenerationExercicesScreen()),
    ));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('bouton_generer')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Générer 200 séries de 8 exercices'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('bouton_generer')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bouton_generer')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('resume_generation')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('200 séries • 1600 exercices'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Série n° 3'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Série n° 3'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Exercice 8 —'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
