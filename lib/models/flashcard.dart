enum LeitnerRating {
  savais, // Boîte + 1 (max 5)
  hesitant, // Reste dans la boîte actuelle, revue à J+1
  neSavaisPas, // Retour Boîte 1, revue à J+1
}

class Flashcard {
  final String id;
  final String niveauCode;
  final String niveauLibelle;
  final String competence;
  final String leconId;
  final String leconTitre;
  final String recto;
  final String verso;
  final int box; // 1 à 5
  final DateTime nextReviewDate;

  const Flashcard({
    required this.id,
    required this.niveauCode,
    required this.niveauLibelle,
    required this.competence,
    required this.leconId,
    required this.leconTitre,
    required this.recto,
    required this.verso,
    this.box = 1,
    required this.nextReviewDate,
  });

  bool isDue([DateTime? now]) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day, 23, 59, 59);
    return !nextReviewDate.isAfter(today);
  }

  Flashcard copyWith({
    int? box,
    DateTime? nextReviewDate,
  }) {
    return Flashcard(
      id: id,
      niveauCode: niveauCode,
      niveauLibelle: niveauLibelle,
      competence: competence,
      leconId: leconId,
      leconTitre: leconTitre,
      recto: recto,
      verso: verso,
      box: box ?? this.box,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
    );
  }
}

class FlashcardProgress {
  final int box;
  final String nextReviewIso;

  const FlashcardProgress({
    required this.box,
    required this.nextReviewIso,
  });

  factory FlashcardProgress.fromJson(Map<String, dynamic> json) {
    return FlashcardProgress(
      box: ((json['box'] as num?)?.toInt() ?? 1).clamp(1, 5),
      nextReviewIso: json['nextReviewIso'] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() => {
        'box': box,
        'nextReviewIso': nextReviewIso,
      };
}
