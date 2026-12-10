import 'package:flutter_test/flutter_test.dart';
import 'package:rhetorique/services/dictionnaire_francais_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dico = DictionnaireFrancaisService.instance;

  test('normalisation sans accents ni casse', () {
    expect(DictionnaireFrancaisService.normaliser('Pêche'), 'peche');
    expect(DictionnaireFrancaisService.normaliser('Œuvre'), 'oeuvre');
    expect(DictionnaireFrancaisService.cleTranche('a'), 'a_');
  });

  test('un nom commun a genre, pluriel, prononciation et définitions', () async {
    final res = await dico.rechercher('cheval');
    expect(res, isNotEmpty);
    final e = res.first;
    expect(e.mot, 'cheval');
    expect(e.genre, 'm');
    expect(e.ipa, isNotNull);
    expect(e.formes.any((f) => f.forme == 'chevaux'), isTrue);
    expect(e.sens, isNotEmpty);
  });

  test('une forme fléchie renvoie au mot de base', () async {
    final res = await dico.rechercher('chevaux');
    expect(res.first.mot, 'cheval');
    expect(res.first.viaForme, isNotNull);
    final verbe = await dico.rechercher('mangeons');
    expect(verbe.first.mot, 'manger');
  });

  test('suggestions par préfixe', () async {
    await dico.chargerIndex();
    expect(dico.nombreDeMots, greaterThan(300000));
    final s = dico.suggestions('rhéto');
    expect(s, contains('rhétorique'));
  });
}
