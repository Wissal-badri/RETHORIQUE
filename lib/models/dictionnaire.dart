/// Familles de figures de style.
class FamillesFigures {
  static const String analogie = 'analogie';
  static const String opposition = 'opposition';
  static const String insistance = 'insistance';
  static const String attenuation = 'attenuation';
  static const String substitution = 'substitution';
  static const String construction = 'construction';
  static const String sonorite = 'sonorite';

  static const List<String> all = [
    analogie,
    opposition,
    insistance,
    attenuation,
    substitution,
    construction,
    sonorite,
  ];

  static String libelle(String code) {
    switch (code) {
      case analogie:
        return 'Analogie';
      case opposition:
        return 'Opposition';
      case insistance:
        return 'Insistance & amplification';
      case attenuation:
        return 'Atténuation';
      case substitution:
        return 'Substitution';
      case construction:
        return 'Construction';
      case sonorite:
        return 'Sonorités';
      default:
        return code;
    }
  }
}

class FigureStyle {
  final String id;
  final String nom;
  final String famille;
  final String definition;
  final String exemple;
  final String source; // auteur / œuvre de l'exemple
  final String effet;
  final List<String> proches; // noms des figures proches ou à ne pas confondre

  const FigureStyle({
    required this.id,
    required this.nom,
    required this.famille,
    required this.definition,
    required this.exemple,
    required this.source,
    required this.effet,
    this.proches = const [],
  });
}

class TermeLexique {
  final String terme;
  final String categorie; // ex. « Grammaire », « Conjugaison », « Narration », « Théâtre »…
  final String definition;
  final String exemple;
  final String niveau; // '3AC' ou '1BAC'
  final String? oeuvre; // pour le vocabulaire des œuvres de 1ère Bac

  const TermeLexique({
    required this.terme,
    required this.categorie,
    required this.definition,
    required this.exemple,
    required this.niveau,
    this.oeuvre,
  });
}

class Dictee {
  final String id;
  final String titre;
  final String niveauCode; // '1ac', '2ac', '3ac', 'tc', '1bac'
  final String niveauLibelle;
  final int difficulte; // 1 à 3
  final String texte;
  final List<String> notions; // points d'orthographe travaillés
  final String? source;

  const Dictee({
    required this.id,
    required this.titre,
    required this.niveauCode,
    required this.niveauLibelle,
    required this.difficulte,
    required this.texte,
    this.notions = const [],
    this.source,
  });
}
