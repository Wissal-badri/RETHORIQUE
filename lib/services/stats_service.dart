import '../models/examen_blanc.dart';
import '../models/lecon.dart';
import '../models/niveau.dart';
import 'exam_generator_service.dart';
import 'gamification_service.dart';
import 'storage_service.dart';

class CompetenceStat {
  final String code;
  final String libelle;
  final int score;
  final int total;
  final double pourcentage; // 0..100

  const CompetenceStat({
    required this.code,
    required this.libelle,
    required this.score,
    required this.total,
    required this.pourcentage,
  });
}

class NotionPerformance {
  final Lecon lecon;
  final String niveauCode;
  final double pourcentage;
  final int score;
  final int total;

  const NotionPerformance({
    required this.lecon,
    required this.niveauCode,
    required this.pourcentage,
    required this.score,
    required this.total,
  });
}

class EvolutionPoint {
  final DateTime date;
  final double pourcentage; // 0..100
  final String label;

  const EvolutionPoint({
    required this.date,
    required this.pourcentage,
    required this.label,
  });
}

class NiveauCompletion {
  final Niveau niveau;
  final int leconsValidees;
  final int totalLecons;
  final double pourcentage;

  const NiveauCompletion({
    required this.niveau,
    required this.leconsValidees,
    required this.totalLecons,
    required this.pourcentage,
  });
}

class StatsSnapshot {
  final List<CompetenceStat> parCompetence;
  final List<NotionPerformance> pointsForts; // Top 3
  final List<NotionPerformance> pointsFaibles; // Top 3
  final List<EvolutionPoint> evolution30Jours;
  final List<NiveauCompletion> parNiveau;
  final int totalExercicesFait;
  final int totalLeconsValidees;
  final int totalLecons;
  final double moyenneGlobalePct;
  final int streakActuel;
  final int joursActifsTotal;
  final List<ExamenHistoryEntry> examens;

  const StatsSnapshot({
    required this.parCompetence,
    required this.pointsForts,
    required this.pointsFaibles,
    required this.evolution30Jours,
    required this.parNiveau,
    required this.totalExercicesFait,
    required this.totalLeconsValidees,
    required this.totalLecons,
    required this.moyenneGlobalePct,
    required this.streakActuel,
    required this.joursActifsTotal,
    required this.examens,
  });
}

class StatsService {
  static StatsSnapshot compute({
    required List<Niveau> niveaux,
    required StorageService storage,
    required ExamGeneratorService examService,
    required GamificationService gamification,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final cutoff30 = ref.subtract(const Duration(days: 30));

    final compScore = <String, int>{for (final c in Competences.all) c: 0};
    final compTotal = <String, int>{for (final c in Competences.all) c: 0};

    final notionPerfs = <NotionPerformance>[];
    final niveauCompletions = <NiveauCompletion>[];
    final dailyBuckets = <String, List<double>>{}; // yyyy-MM-dd -> list of pcts

    int totalExDone = 0;
    int totalLeconsVal = 0;
    int totalLeconsAll = 0;
    int globalScore = 0;
    int globalTotal = 0;

    for (final niveau in niveaux) {
      int valideesNiveau = 0;
      totalLeconsAll += niveau.lecons.length;

      for (final lecon in niveau.lecons) {
        int leconScore = 0;
        int leconTotal = 0;
        int leconDone = 0;

        for (final ex in lecon.exercices) {
          final tot = storage.getExerciseTotal(ex.id);
          if (tot > 0) {
            final sc = storage.getBestScore(ex.id);
            totalExDone++;
            leconDone++;
            leconScore += sc;
            leconTotal += tot;
            globalScore += sc;
            globalTotal += tot;

            final comp = lecon.competencePourExercice(ex);
            compScore[comp] = (compScore[comp] ?? 0) + sc;
            compTotal[comp] = (compTotal[comp] ?? 0) + tot;

            final dateIso = storage.getLastAttemptDate(ex.id);
            if (dateIso != null) {
              final dt = DateTime.tryParse(dateIso);
              if (dt != null && !dt.isBefore(cutoff30)) {
                final key = GamificationService.dateKey(dt);
                dailyBuckets.putIfAbsent(key, () => []).add((sc / tot) * 100.0);
              }
            }
          }
        }

        if (leconTotal > 0 && leconDone > 0) {
          final pct = (leconScore / leconTotal) * 100.0;
          notionPerfs.add(
            NotionPerformance(
              lecon: lecon,
              niveauCode: niveau.code,
              pourcentage: pct,
              score: leconScore,
              total: leconTotal,
            ),
          );
          if (leconDone == lecon.exercices.length && pct >= 80.0) {
            valideesNiveau++;
            totalLeconsVal++;
          }
        }
      }

      niveauCompletions.add(
        NiveauCompletion(
          niveau: niveau,
          leconsValidees: valideesNiveau,
          totalLecons: niveau.lecons.length,
          pourcentage: niveau.lecons.isNotEmpty
              ? (valideesNiveau / niveau.lecons.length) * 100.0
              : 0.0,
        ),
      );
    }

    // Ajouter les examens blancs des 30 derniers jours à la courbe
    for (final ex in examService.history) {
      final dt = DateTime.tryParse(ex.dateIso);
      if (dt != null && !dt.isBefore(cutoff30)) {
        final key = GamificationService.dateKey(dt);
        dailyBuckets.putIfAbsent(key, () => []).add((ex.noteSur20 / 20.0) * 100.0);
      }
    }

    final parComp = Competences.all.map((code) {
      final sc = compScore[code] ?? 0;
      final tot = compTotal[code] ?? 0;
      return CompetenceStat(
        code: code,
        libelle: Competences.libelle(code),
        score: sc,
        total: tot,
        pourcentage: tot > 0 ? (sc / tot) * 100.0 : 0.0,
      );
    }).toList();

    // Top 3 points forts & points faibles
    final sortedDesc = List<NotionPerformance>.from(notionPerfs)
      ..sort((a, b) => b.pourcentage.compareTo(a.pourcentage));
    final pointsForts = sortedDesc.where((n) => n.pourcentage >= 70.0).take(3).toList();

    final sortedAsc = List<NotionPerformance>.from(notionPerfs)
      ..sort((a, b) => a.pourcentage.compareTo(b.pourcentage));
    final pointsFaibles = sortedAsc.where((n) => n.pourcentage < 80.0).take(3).toList();

    // Courbe chronologique sur 30 jours
    final sortedDays = dailyBuckets.keys.toList()..sort();
    final evolution = sortedDays.map((k) {
      final vals = dailyBuckets[k]!;
      final avg = vals.reduce((a, b) => a + b) / vals.length;
      final dt = DateTime.parse(k);
      return EvolutionPoint(
        date: dt,
        pourcentage: avg,
        label: '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}',
      );
    }).toList();

    return StatsSnapshot(
      parCompetence: parComp,
      pointsForts: pointsForts,
      pointsFaibles: pointsFaibles,
      evolution30Jours: evolution,
      parNiveau: niveauCompletions,
      totalExercicesFait: totalExDone,
      totalLeconsValidees: totalLeconsVal,
      totalLecons: totalLeconsAll,
      moyenneGlobalePct: globalTotal > 0 ? (globalScore / globalTotal) * 100.0 : 0.0,
      streakActuel: gamification.streak.currentStreak,
      joursActifsTotal: gamification.streak.totalActiveDays,
      examens: examService.history,
    );
  }
}
