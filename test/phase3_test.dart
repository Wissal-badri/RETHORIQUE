import 'package:flutter_test/flutter_test.dart';
import 'package:rhetorique/data/dictees_data.dart';
import 'package:rhetorique/data/dictionnaire_data.dart';
import 'package:rhetorique/services/conjugueur_service.dart';
import 'package:rhetorique/services/dictee_engine.dart';
import 'package:rhetorique/services/tts_service.dart';

void main() {
  group('Phase 3.1 — ConjugueurService (hors-ligne & recherche inverse)', () {
    test('Catalogue contient plus de 300 verbes', () {
      expect(ConjugueurService.catalogueVerbes.length, greaterThanOrEqualTo(300));
    });

    test('Verbes réguliers 1er et 2e groupes et particularités orthographiques', () {
      final chanter = ConjugueurService.conjuguer('chanter')!;
      expect(chanter.groupe, 1);
      expect(chanter.modes['Indicatif']!['Présent']![0], 'je chante');
      expect(chanter.modes['Indicatif']!['Passé simple']![5], 'ils / elles chantèrent');
      expect(chanter.modes['Impératif']!['Présent']![0], 'chante');

      final manger = ConjugueurService.conjuguer('manger')!;
      expect(manger.modes['Indicatif']!['Présent']![3], 'nous mangeons');
      expect(manger.modes['Indicatif']!['Imparfait']![3], 'nous mangions');

      final commencer = ConjugueurService.conjuguer('commencer')!;
      expect(commencer.modes['Indicatif']!['Présent']![3], 'nous commençons');

      final appeler = ConjugueurService.conjuguer('appeler')!;
      expect(appeler.modes['Indicatif']!['Présent']![0], 'j’appelle');

      final finir = ConjugueurService.conjuguer('finir')!;
      expect(finir.groupe, 2);
      expect(finir.modes['Indicatif']!['Présent']![3], 'nous finissons');
      expect(finir.participePresent, 'finissant');
    });

    test('Verbes irréguliers, dérivés et pronominaux', () {
      final faire = ConjugueurService.conjuguer('faire')!;
      expect(faire.modes['Indicatif']!['Présent']![4], 'vous faites');
      expect(faire.modes['Subjonctif']!['Présent']![3], 'que nous fassions');
      expect(faire.modes['Indicatif']!['Futur simple']![0], 'je ferai');

      final aller = ConjugueurService.conjuguer('aller')!;
      expect(aller.groupe, 3);
      expect(aller.auxiliaire, 'être');
      expect(aller.modes['Indicatif']!['Passé composé']![3], 'nous sommes allés');

      final comprendre = ConjugueurService.conjuguer('comprendre')!;
      expect(comprendre.modes['Indicatif']!['Présent']![5], 'ils / elles comprennent');
      expect(comprendre.participePasse, 'compris');

      final seLever = ConjugueurService.conjuguer('se lever')!;
      expect(seLever.auxiliaire, 'être');
      expect(seLever.modes['Indicatif']!['Présent']![0], 'je me lève');
    });

    test('Recherche inverse retrouve l’infinitif depuis une forme conjuguée', () {
      final matchesFassions = ConjugueurService.rechercherFormeInverse('fassions');
      expect(matchesFassions.any((m) => m.infinitif == 'faire' && m.mode == 'Subjonctif'), isTrue);

      final matchesVecurent = ConjugueurService.rechercherFormeInverse('vécurent');
      expect(matchesVecurent.any((m) => m.infinitif == 'vivre' && m.temps == 'Passé simple'), isTrue);
    });
  });

  group('Phase 3.2 — Données du Dictionnaire et Dictées', () {
    test('Figures de style, lexique 3AC, vocabulaire 1ère Bac et dictées sont complets', () {
      expect(kFiguresDeStyle.length, greaterThanOrEqualTo(25));
      expect(kLexiqueGrammatical3AC.length, greaterThanOrEqualTo(25));
      expect(kVocabulaireOeuvres1Bac.length, greaterThanOrEqualTo(30));
      expect(kDicteesPreparees.length, greaterThanOrEqualTo(10));
    });
  });

  group('Phase 3.3 — DicteeEngine & TtsService', () {
    test('Dictée parfaite obtient 20/20', () {
      final res = DicteeEngine.corriger(
        texteAttendu: 'Les élèves révisent leurs leçons avec sérieux.',
        texteEleve: 'Les élèves révisent leurs leçons avec sérieux.',
      );
      expect(res.noteSur20, 20.0);
      expect(res.totalFautes, 0);
      expect(res.nbMotsJustes, res.nbMotsAttendus);
    });

    test('Classe correctement fautes d’accent (-0,5), homophones (-1) et accord (-1)', () {
      final res = DicteeEngine.corriger(
        texteAttendu: 'Il va à l’école avec des fleurs rouges.',
        texteEleve: 'Il va a l’ecole avec des fleur rouges.',
      );

      // 'a' vs 'à' -> homophone (-1)
      // 'l’ecole' vs 'l’école' -> accent (-0.5)
      // 'fleur' vs 'fleurs' -> accord (-1)
      expect(res.compteursFautes[TypeFauteDictee.homophone], 1);
      expect(res.compteursFautes[TypeFauteDictee.accent], 1);
      expect(res.compteursFautes[TypeFauteDictee.accord], 1);
      expect(res.noteSur20, 17.5);
    });

    test('Préparation vocale annonce la ponctuation et découpe en phrases', () {
      final spoken = TtsService.preparerTextePourDictee('Bonjour, comment allez-vous ? Très bien.');
      expect(spoken, contains('virgule'));
      expect(spoken, contains('point d’interrogation'));
      expect(spoken, contains('point'));

      final phrases = TtsService.decouperEnPhrases('Première phrase. Deuxième phrase ! Troisième ?');
      expect(phrases.length, 3);
    });
  });
}
