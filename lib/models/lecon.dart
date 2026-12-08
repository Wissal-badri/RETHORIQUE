import 'exercice.dart';

abstract class BlocContenu {
  final String type;
  BlocContenu({required this.type});

  factory BlocContenu.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'paragraphe';
    switch (type) {
      case 'exemple':
        return BlocExemple.fromJson(json);
      case 'tableau':
        return BlocTableau.fromJson(json);
      case 'schema':
        return BlocSchema.fromJson(json);
      case 'sous_titre':
        return BlocSousTitre.fromJson(json);
      case 'retenir':
        return BlocRetenir.fromJson(json);
      case 'piege':
        return BlocPiege.fromJson(json);
      case 'paragraphe':
      default:
        return BlocParagraphe.fromJson(json);
    }
  }

  Map<String, dynamic> toJson();
}

class BlocParagraphe extends BlocContenu {
  final String texte;

  BlocParagraphe({required this.texte}) : super(type: 'paragraphe');

  factory BlocParagraphe.fromJson(Map<String, dynamic> json) {
    return BlocParagraphe(texte: json['texte'] as String? ?? '');
  }

  @override
  Map<String, dynamic> toJson() => {'type': type, 'texte': texte};
}

class BlocExemple extends BlocContenu {
  final String texte;

  BlocExemple({required this.texte}) : super(type: 'exemple');

  factory BlocExemple.fromJson(Map<String, dynamic> json) {
    return BlocExemple(texte: json['texte'] as String? ?? '');
  }

  @override
  Map<String, dynamic> toJson() => {'type': type, 'texte': texte};
}

class BlocTableau extends BlocContenu {
  final List<String> entetes;
  final List<List<String>> lignes;

  BlocTableau({required this.entetes, required this.lignes})
      : super(type: 'tableau');

  factory BlocTableau.fromJson(Map<String, dynamic> json) {
    return BlocTableau(
      entetes: (json['entetes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      lignes: (json['lignes'] as List<dynamic>?)
              ?.map((row) =>
                  (row as List<dynamic>).map((cell) => cell.toString()).toList())
              .toList() ??
          [],
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'type': type,
        'entetes': entetes,
        'lignes': lignes,
      };
}

class BlocSchema extends BlocContenu {
  final String id;

  BlocSchema({required this.id}) : super(type: 'schema');

  factory BlocSchema.fromJson(Map<String, dynamic> json) {
    return BlocSchema(id: json['id'] as String? ?? '');
  }

  @override
  Map<String, dynamic> toJson() => {'type': type, 'id': id};
}

class BlocSousTitre extends BlocContenu {
  final String texte;

  BlocSousTitre({required this.texte}) : super(type: 'sous_titre');

  factory BlocSousTitre.fromJson(Map<String, dynamic> json) {
    return BlocSousTitre(texte: json['texte'] as String? ?? '');
  }

  @override
  Map<String, dynamic> toJson() => {'type': type, 'texte': texte};
}

class BlocRetenir extends BlocContenu {
  final String texte;

  BlocRetenir({required this.texte}) : super(type: 'retenir');

  factory BlocRetenir.fromJson(Map<String, dynamic> json) {
    return BlocRetenir(texte: json['texte'] as String? ?? '');
  }

  @override
  Map<String, dynamic> toJson() => {'type': type, 'texte': texte};
}

class BlocPiege extends BlocContenu {
  final String texte;

  BlocPiege({required this.texte}) : super(type: 'piege');

  factory BlocPiege.fromJson(Map<String, dynamic> json) {
    return BlocPiege(texte: json['texte'] as String? ?? '');
  }

  @override
  Map<String, dynamic> toJson() => {'type': type, 'texte': texte};
}

class Competences {
  static const String grammaire = 'grammaire';
  static const String conjugaison = 'conjugaison';
  static const String orthographe = 'orthographe';
  static const String lexique = 'lexique';
  static const String productionEcrite = 'production_ecrite';
  static const String lectureComprehension = 'lecture_comprehension';
  static const String litterature = 'litterature';
  static const String style = 'style';

  static const List<String> all = [
    grammaire,
    conjugaison,
    orthographe,
    lexique,
    productionEcrite,
    lectureComprehension,
    litterature,
    style,
  ];

  static String libelle(String code) {
    switch (code) {
      case grammaire:
        return 'Grammaire';
      case conjugaison:
        return 'Conjugaison';
      case orthographe:
        return 'Orthographe';
      case lexique:
        return 'Lexique';
      case productionEcrite:
        return 'Production écrite';
      case lectureComprehension:
        return 'Lecture & Compréhension';
      case litterature:
        return 'Littérature';
      case style:
        return 'Style & Figures';
      default:
        return 'Grammaire';
    }
  }
}

class Lecon {
  final String id;
  final String categorie;
  final String competence;
  final List<String> tags;
  final String titre;
  final String niveau;
  final bool aValider;
  final List<BlocContenu> contenu;
  final List<Exercice> exercices;

  Lecon({
    required this.id,
    required this.categorie,
    this.competence = Competences.grammaire,
    this.tags = const [],
    required this.titre,
    required this.niveau,
    required this.aValider,
    required this.contenu,
    required this.exercices,
  });

  factory Lecon.fromJson(Map<String, dynamic> json) {
    final compRaw = json['competence'] as String?;
    final comp = (compRaw != null && Competences.all.contains(compRaw))
        ? compRaw
        : Competences.grammaire;
    return Lecon(
      id: json['id'] as String? ?? '',
      categorie: json['categorie'] as String? ?? 'gram',
      competence: comp,
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      titre: json['titre'] as String? ?? '',
      niveau: json['niveau'] as String? ?? '',
      aValider: json['aValider'] as bool? ?? false,
      contenu: (json['contenu'] as List<dynamic>?)
              ?.map((b) => BlocContenu.fromJson(b as Map<String, dynamic>))
              .toList() ??
          [],
      exercices: (json['exercices'] as List<dynamic>?)
              ?.map((e) => Exercice.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categorie': categorie,
      'competence': competence,
      if (tags.isNotEmpty) 'tags': tags,
      'titre': titre,
      'niveau': niveau,
      'aValider': aValider,
      'contenu': contenu.map((b) => b.toJson()).toList(),
      'exercices': exercices.map((e) => e.toJson()).toList(),
    };
  }

  String get competenceLibelle => Competences.libelle(competence);

  /// Retourne la compétence effective d'un exercice (propre ou héritée de la leçon)
  String competencePourExercice(Exercice ex) => ex.competence ?? competence;

  String get categorieLibelle {
    switch (categorie) {
      case 'gram':
        return 'Grammaire';
      case 'conj':
        return 'Conjugaison';
      case 'orth':
        return 'Orthographe';
      case 'voc':
        return 'Vocabulaire';
      case 'style':
        return 'Style & Figures';
      case 'lecture':
      case 'analyse':
        return 'Lecture & Analyse';
      case 'recit':
        return 'Récit & Conte';
      case 'theatre':
        return 'Le Théâtre';
      case 'media':
        return 'Médias & Presse';
      case 'poesie':
        return 'Poésie';
      case 'methode':
      case 'ecrit':
        return 'Méthodologie';
      default:
        return 'Général';
    }
  }
}
