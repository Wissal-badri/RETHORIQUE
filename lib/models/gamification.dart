import 'examen_blanc.dart';

class BadgeDef {
  final String id;
  final String titre;
  final String description;
  final String icone; // emoji ou symbole classique
  final int objectif;
  final int progression;
  final bool estDebloque;

  const BadgeDef({
    required this.id,
    required this.titre,
    required this.description,
    required this.icone,
    required this.objectif,
    required this.progression,
    required this.estDebloque,
  });

  double get ratio => objectif > 0 ? (progression / objectif).clamp(0.0, 1.0) : 0.0;
}

class StreakData {
  final int currentStreak;
  final int bestStreak;
  final String? lastActivityDate; // yyyy-MM-dd
  final String? lastJokerWeekKey; // yyyy-Www (1 joker par semaine)
  final int totalActiveDays;
  final int dailyChallengesCompleted;
  final int examsPassed;

  const StreakData({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastActivityDate,
    this.lastJokerWeekKey,
    this.totalActiveDays = 0,
    this.dailyChallengesCompleted = 0,
    this.examsPassed = 0,
  });

  factory StreakData.fromJson(Map<String, dynamic> json) {
    return StreakData(
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      bestStreak: (json['bestStreak'] as num?)?.toInt() ?? 0,
      lastActivityDate: json['lastActivityDate'] as String?,
      lastJokerWeekKey: json['lastJokerWeekKey'] as String?,
      totalActiveDays: (json['totalActiveDays'] as num?)?.toInt() ?? 0,
      dailyChallengesCompleted: (json['dailyChallengesCompleted'] as num?)?.toInt() ?? 0,
      examsPassed: (json['examsPassed'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'currentStreak': currentStreak,
        'bestStreak': bestStreak,
        'lastActivityDate': lastActivityDate,
        'lastJokerWeekKey': lastJokerWeekKey,
        'totalActiveDays': totalActiveDays,
        'dailyChallengesCompleted': dailyChallengesCompleted,
        'examsPassed': examsPassed,
      };

  StreakData copyWith({
    int? currentStreak,
    int? bestStreak,
    String? lastActivityDate,
    String? lastJokerWeekKey,
    int? totalActiveDays,
    int? dailyChallengesCompleted,
    int? examsPassed,
  }) {
    return StreakData(
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastActivityDate: lastActivityDate ?? this.lastActivityDate,
      lastJokerWeekKey: lastJokerWeekKey ?? this.lastJokerWeekKey,
      totalActiveDays: totalActiveDays ?? this.totalActiveDays,
      dailyChallengesCompleted: dailyChallengesCompleted ?? this.dailyChallengesCompleted,
      examsPassed: examsPassed ?? this.examsPassed,
    );
  }
}

class DailyChallenge {
  final String dateKey; // yyyy-MM-dd
  final List<ExamenQuestionItem> questions;
  final bool estTermine;
  final int? score;

  const DailyChallenge({
    required this.dateKey,
    required this.questions,
    this.estTermine = false,
    this.score,
  });
}
