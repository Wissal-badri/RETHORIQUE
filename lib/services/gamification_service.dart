import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/examen_blanc.dart';
import '../models/gamification.dart';
import '../models/niveau.dart';
import 'correction_engine.dart';
import 'error_notebook_service.dart';
import 'exam_generator_service.dart';
import 'storage_service.dart';

class GamificationService extends ChangeNotifier {
  static const String _streakKey = 'v2_streak';
  static const String _dailyDoneKey = 'v2_daily_done';

  final StorageService _storage;
  StreakData _streak = const StreakData();
  final Map<String, int> _dailyScores = {}; // yyyy-MM-dd -> score / 5
  bool _loaded = false;

  GamificationService(this._storage);

  void _ensureLoaded() {
    if (_loaded || !_storage.isInitialized) return;
    _loaded = true;
    final rawStreak = _storage.getRawJson(_streakKey);
    if (rawStreak != null && rawStreak.isNotEmpty) {
      try {
        _streak = StreakData.fromJson(json.decode(rawStreak) as Map<String, dynamic>);
      } catch (_) {}
    }
    final rawDaily = _storage.getRawJson(_dailyDoneKey);
    if (rawDaily != null && rawDaily.isNotEmpty) {
      try {
        final m = json.decode(rawDaily) as Map<String, dynamic>;
        _dailyScores.clear();
        m.forEach((k, v) => _dailyScores[k] = (v as num).toInt());
      } catch (_) {}
    }
  }

  StreakData get streak {
    _ensureLoaded();
    return _streak;
  }

  static String dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Clé de semaine ISO simplifiée (année + numéro de semaine) pour limiter le joker à 1/semaine.
  static String weekKey(DateTime dt) {
    final firstDayOfYear = DateTime(dt.year, 1, 1);
    final dayOfYear = dt.difference(firstDayOfYear).inDays + 1;
    final week = ((dayOfYear - dt.weekday + 10) / 7).floor().clamp(1, 53);
    return '${dt.year}-W${week.toString().padLeft(2, '0')}';
  }

  bool isDailyChallengeDone([DateTime? now]) {
    _ensureLoaded();
    return _dailyScores.containsKey(dateKey(now ?? DateTime.now()));
  }

  int? getDailyChallengeScore([DateTime? now]) {
    _ensureLoaded();
    return _dailyScores[dateKey(now ?? DateTime.now())];
  }

  bool hasWeeklyJokerAvailable([DateTime? now]) {
    _ensureLoaded();
    final wk = weekKey(now ?? DateTime.now());
    return _streak.lastJokerWeekKey != wk;
  }

  /// Enregistre une activité d'étude aujourd'hui et met à jour la série de jours consécutifs.
  /// - Même jour : ne change pas le compteur.
  /// - Jour consécutif (écart 1 jour) : incrémente la série.
  /// - Écart de 2 jours (1 jour manqué) : utilise automatiquement le **joker hebdomadaire**
  ///   si disponible cette semaine pour sauver la série !
  /// - Sinon : repart à 1.
  Future<StreakData> recordActivity({
    DateTime? now,
    bool completedDailyChallenge = false,
    int? dailyScore,
    bool passedExam = false,
  }) async {
    _ensureLoaded();
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final todayKey = dateKey(today);
    final currentWeek = weekKey(today);

    int nextStreak = _streak.currentStreak;
    int nextBest = _streak.bestStreak;
    int nextActiveDays = _streak.totalActiveDays;
    String? nextJokerWeek = _streak.lastJokerWeekKey;

    if (_streak.lastActivityDate == null) {
      nextStreak = 1;
      nextActiveDays = 1;
    } else if (_streak.lastActivityDate == todayKey) {
      // Déjà compté aujourd'hui
    } else {
      final lastDt = DateTime.tryParse(_streak.lastActivityDate!);
      if (lastDt == null) {
        nextStreak = 1;
        nextActiveDays += 1;
      } else {
        final diffDays = today.difference(DateTime(lastDt.year, lastDt.month, lastDt.day)).inDays;
        if (diffDays == 1) {
          nextStreak += 1;
          nextActiveDays += 1;
        } else if (diffDays == 2 && _streak.lastJokerWeekKey != currentWeek) {
          // 1 jour manqué mais joker hebdomadaire disponible : la série est sauvée !
          nextStreak += 1;
          nextActiveDays += 1;
          nextJokerWeek = currentWeek;
        } else if (diffDays > 1) {
          nextStreak = 1;
          nextActiveDays += 1;
        }
      }
    }

    if (nextStreak > nextBest) nextBest = nextStreak;

    int nextDailyCount = _streak.dailyChallengesCompleted;
    if (completedDailyChallenge && !_dailyScores.containsKey(todayKey)) {
      nextDailyCount += 1;
    }
    if (completedDailyChallenge && dailyScore != null) {
      _dailyScores[todayKey] = dailyScore;
    }

    int nextExamsPassed = _streak.examsPassed + (passedExam ? 1 : 0);

    _streak = _streak.copyWith(
      currentStreak: nextStreak,
      bestStreak: nextBest,
      lastActivityDate: todayKey,
      lastJokerWeekKey: nextJokerWeek,
      totalActiveDays: nextActiveDays,
      dailyChallengesCompleted: nextDailyCount,
      examsPassed: nextExamsPassed,
    );

    await _persist();
    return _streak;
  }

  /// Génère le Défi du jour (5 questions) en priorisant :
  /// 1) Les erreurs du Carnet d'erreurs
  /// 2) Des questions du niveau principal ou de l'ensemble des niveaux
  DailyChallenge buildDailyChallenge({
    required List<Niveau> niveaux,
    required ErrorNotebookService errorNotebook,
    String? preferredNiveauCode,
    DateTime? now,
  }) {
    _ensureLoaded();
    final ref = now ?? DateTime.now();
    final key = dateKey(ref);
    final seed = key.hashCode;
    final rng = Random(seed);

    final questions = <ExamenQuestionItem>[];
    final seen = <String>{};

    // 1. Priorité au Carnet d'erreurs (jusqu'à 3 questions)
    final errors = List.of(errorNotebook.allErrors)..shuffle(rng);
    for (final err in errors) {
      if (questions.length >= 3) break;
      final norm = CorrectionEngine.normaliserSansAccents(err.question.enonce);
      if (seen.add(norm)) {
        questions.add(
          ExamenQuestionItem(
            id: err.key,
            leconId: err.leconId,
            leconTitre: err.leconTitre,
            competence: err.competence,
            exerciceType: err.exerciceType,
            consigne: 'Défi du jour — Révision ciblée',
            question: err.question,
            difficulte: ExamGeneratorService.estimerDifficulte(err.exerciceType),
          ),
        );
      }
    }

    // 2. Compléter jusqu'à 5 questions avec le niveau choisi ou tous les niveaux
    final targetNiveaux = preferredNiveauCode != null
        ? niveaux.where((n) => n.code == preferredNiveauCode).toList()
        : niveaux;
    final poolNiveaux = targetNiveaux.isNotEmpty ? targetNiveaux : niveaux;

    final pool = <ExamenQuestionItem>[];
    for (final n in poolNiveaux) {
      for (final l in n.lecons) {
        for (final ex in l.exercices) {
          final comp = l.competencePourExercice(ex);
          for (int i = 0; i < ex.questions.length; i++) {
            final q = ex.questions[i];
            final norm = CorrectionEngine.normaliserSansAccents(q.enonce);
            if (seen.contains(norm)) continue;
            pool.add(
              ExamenQuestionItem(
                id: '${ex.id}_$i',
                leconId: l.id,
                leconTitre: l.titre,
                competence: comp,
                exerciceType: ex.type,
                consigne: ex.consigne,
                question: q,
                difficulte: ExamGeneratorService.estimerDifficulte(ex.type),
              ),
            );
          }
        }
      }
    }

    pool.shuffle(rng);
    for (final item in pool) {
      if (questions.length >= 5) break;
      final norm = CorrectionEngine.normaliserSansAccents(item.question.enonce);
      if (seen.add(norm)) {
        questions.add(item);
      }
    }

    return DailyChallenge(
      dateKey: key,
      questions: questions,
      estTermine: _dailyScores.containsKey(key),
      score: _dailyScores[key],
    );
  }

  /// Évalue tous les médaillons dorés à partir de la progression réelle de l'élève.
  List<BadgeDef> evaluateBadges({
    required List<Niveau> niveaux,
    required StorageService storage,
    required ExamGeneratorService examService,
  }) {
    _ensureLoaded();

    int exercicesReussis = 0;
    int leconsValidees = 0;
    int niveauxCompletes = 0;
    bool maitrePP = false;

    for (final n in niveaux) {
      int leconsValideesNiveau = 0;
      for (final l in n.lecons) {
        final exIds = l.exercices.map((e) => e.id).toList();
        for (final ex in l.exercices) {
          final tot = storage.getExerciseTotal(ex.id);
          if (tot > 0 && storage.getBestScore(ex.id) / tot >= 0.8) {
            exercicesReussis++;
          }
        }
        final prog = storage.getLeconProgress(l.id, exIds);
        if (prog['completed'] == true) {
          leconsValidees++;
          leconsValideesNiveau++;
          if (l.id.contains('participe-passe') || l.id == '3ac-l12') {
            maitrePP = true;
          }
        }
      }
      if (n.lecons.isNotEmpty && leconsValideesNiveau == n.lecons.length) {
        niveauxCompletes++;
      }
    }

    final examsPassed = max(_streak.examsPassed, examService.examsPassedCount);

    return [
      BadgeDef(
        id: 'premier_pas',
        titre: 'Premier pas',
        description: 'Réussir son tout premier exercice (≥ 80 %).',
        icone: '✒️',
        objectif: 1,
        progression: min(exercicesReussis, 1),
        estDebloque: exercicesReussis >= 1,
      ),
      BadgeDef(
        id: 'lecteur_assidu',
        titre: 'Lecteur assidu',
        description: 'Maintenir une série de 7 jours d’étude consécutifs.',
        icone: '🔥',
        objectif: 7,
        progression: min(_streak.bestStreak, 7),
        estDebloque: _streak.bestStreak >= 7,
      ),
      BadgeDef(
        id: 'maitre_pp',
        titre: 'Maître du participe passé',
        description: 'Valider une leçon sur l’accord du participe passé.',
        icone: '📜',
        objectif: 1,
        progression: maitrePP ? 1 : 0,
        estDebloque: maitrePP,
      ),
      BadgeDef(
        id: 'defi_regulier',
        titre: 'Esprit vif',
        description: 'Terminer 5 défis quotidiens.',
        icone: '⚡',
        objectif: 5,
        progression: min(_streak.dailyChallengesCompleted, 5),
        estDebloque: _streak.dailyChallengesCompleted >= 5,
      ),
      BadgeDef(
        id: 'examen_reussi',
        titre: 'Examen réussi',
        description: 'Obtenir au moins 10/20 à un Examen blanc chronométré.',
        icone: '🎓',
        objectif: 1,
        progression: min(examsPassed, 1),
        estDebloque: examsPassed >= 1,
      ),
      BadgeDef(
        id: 'erudit_10',
        titre: 'Érudit des Lettres',
        description: 'Valider 10 leçons complètes dans l’application.',
        icone: '🏛️',
        objectif: 10,
        progression: min(leconsValidees, 10),
        estDebloque: leconsValidees >= 10,
      ),
      BadgeDef(
        id: 'niveau_complete',
        titre: 'Lauréat du Niveau',
        description: 'Valider toutes les leçons d’un niveau entier.',
        icone: '👑',
        objectif: 1,
        progression: min(niveauxCompletes, 1),
        estDebloque: niveauxCompletes >= 1,
      ),
    ];
  }

  Future<void> clearAll() async {
    _streak = const StreakData();
    _dailyScores.clear();
    _loaded = true;
    await _storage.setRawJson(_streakKey, '{}');
    await _storage.setRawJson(_dailyDoneKey, '{}');
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.setRawJson(_streakKey, json.encode(_streak.toJson()));
    await _storage.setRawJson(_dailyDoneKey, json.encode(_dailyScores));
    notifyListeners();
  }
}
