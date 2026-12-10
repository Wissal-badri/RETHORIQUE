import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/examen_blanc.dart';
import '../models/exercice.dart';
import '../models/niveau.dart';
import 'correction_engine.dart';
import 'storage_service.dart';

class ExamGeneratorService extends ChangeNotifier {
  static const String _historyKey = 'v2_exam_history';

  final StorageService _storage;
  final List<ExamenHistoryEntry> _history = [];
  bool _loaded = false;

  ExamGeneratorService(this._storage);

  void _ensureLoaded() {
    if (_loaded || !_storage.isInitialized) return;
    _loaded = true;
    final raw = _storage.getRawJson(_historyKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = json.decode(raw) as List<dynamic>;
      _history.clear();
      for (final e in list) {
        _history.add(ExamenHistoryEntry.fromJson(e as Map<String, dynamic>));
      }
    } catch (_) {}
  }

  List<ExamenHistoryEntry> get history {
    _ensureLoaded();
    return List.unmodifiable(_history);
  }

  int get examsPassedCount {
    _ensureLoaded();
    return _history.where((e) => e.noteSur20 >= 10.0).length;
  }

  Future<void> saveResult(ExamenResult result) async {
    _ensureLoaded();
    _history.insert(
      0,
      ExamenHistoryEntry(
        titre: result.config.titre,
        niveauCode: result.config.niveauCode,
        noteSur20: result.noteSur20,
        scoreBrut: result.scoreBrut,
        totalQuestions: result.totalQuestions,
        dateIso: result.date.toIso8601String(),
      ),
    );
    if (_history.length > 30) {
      _history.removeRange(30, _history.length);
    }
    await _storage.setRawJson(
      _historyKey,
      json.encode(_history.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _history.clear();
    _loaded = true;
    await _storage.setRawJson(_historyKey, '[]');
    notifyListeners();
  }

  /// Estime la difficulté d'une question (1 = facile, 2 = moyen, 3 = difficile)
  /// à partir de son type d'exercice.
  static int estimerDifficulte(String exerciceType) {
    switch (exerciceType) {
      case 'vrai_faux':
      case 'qcm':
      case 'choix_dans_phrase':
        return 1;
      case 'trous':
      case 'association':
        return 2;
      case 'transformation':
      case 'remise_en_ordre':
        return 3;
      default:
        return 2;
    }
  }

  /// Génère une liste de questions équilibrée entre les compétences,
  /// sans doublons, avec une répartition de difficulté proche de 30% / 50% / 20%.
  static List<ExamenQuestionItem> genererQuestions({
    required Niveau niveau,
    required ExamenConfig config,
    int? seed,
  }) {
    final rng = seed != null ? Random(seed) : Random();
    final seenEnonces = <String>{};
    final poolByComp = <String, List<ExamenQuestionItem>>{};

    for (final lecon in niveau.lecons) {
      for (final ex in lecon.exercices) {
        final comp = lecon.competencePourExercice(ex);
        if (config.competences.isNotEmpty && !config.competences.contains(comp)) {
          continue;
        }
        final diff = estimerDifficulte(ex.type);
        for (int i = 0; i < ex.questions.length; i++) {
          final rawQ = ex.questions[i];
          // Sécurité : masquer tout [mot] éventuel dans les énoncés à trous
          final sanitizedEnonce = ex.type == 'trous'
              ? rawQ.enonce.replaceAll(RegExp(r'\[(?!\.\.\.\])[^\]]+\]'), '___')
              : rawQ.enonce;
          final q = sanitizedEnonce == rawQ.enonce
              ? rawQ
              : Question(
                  enonce: sanitizedEnonce,
                  options: rawQ.options,
                  reponse: rawQ.reponse,
                  acceptees: rawQ.acceptees,
                  paires: rawQ.paires,
                  elements: rawQ.elements,
                  explication: rawQ.explication,
                );
          final normKey = CorrectionEngine.normaliserSansAccents(q.enonce);
          if (normKey.isEmpty || seenEnonces.contains(normKey)) continue;
          seenEnonces.add(normKey);

          poolByComp.putIfAbsent(comp, () => []).add(
                ExamenQuestionItem(
                  id: '${ex.id}_$i',
                  leconId: lecon.id,
                  leconTitre: lecon.titre,
                  competence: comp,
                  exerciceType: ex.type,
                  consigne: ex.consigne,
                  question: q,
                  difficulte: diff,
                ),
              );
        }
      }
    }

    if (poolByComp.isEmpty) return [];

    // Mélanger chaque compétence en donnant la priorité à une répartition 30/50/20
    final targetCount = config.nbQuestions;
    final desiredDiff = <int, int>{
      1: (targetCount * 0.30).round(),
      2: (targetCount * 0.50).round(),
      3: targetCount - (targetCount * 0.30).round() - (targetCount * 0.50).round(),
    };

    for (final list in poolByComp.values) {
      list.shuffle(rng);
    }

    final selected = <ExamenQuestionItem>[];
    final selectedIds = <String>{};
    final usedDiff = <int, int>{1: 0, 2: 0, 3: 0};

    final compKeys = poolByComp.keys.toList()..shuffle(rng);

    // Tour 1 : distribution round-robin équilibrée entre les compétences
    bool progress = true;
    while (selected.length < targetCount && progress) {
      progress = false;
      for (final comp in compKeys) {
        if (selected.length >= targetCount) break;
        final candidates = poolByComp[comp]!;
        if (candidates.isEmpty) continue;

        // Chercher d'abord une question dont le quota de difficulté n'est pas encore atteint
        int pickIdx = candidates.indexWhere(
          (item) => (usedDiff[item.difficulte] ?? 0) < (desiredDiff[item.difficulte] ?? targetCount),
        );
        if (pickIdx == -1) pickIdx = 0;

        final picked = candidates.removeAt(pickIdx);
        if (selectedIds.add(picked.id)) {
          selected.add(picked);
          usedDiff[picked.difficulte] = (usedDiff[picked.difficulte] ?? 0) + 1;
          progress = true;
        }
      }
    }

    selected.shuffle(rng);
    return selected;
  }

  /// Corrige un examen complet et calcule la note sur 20 ainsi que le détail par compétence.
  static ExamenResult corrigerExamen({
    required ExamenConfig config,
    required List<ExamenQuestionItem> items,
    required Map<int, dynamic> reponses,
    required int dureeUtiliseeSecondes,
  }) {
    int scoreBrut = 0;
    final compCorrect = <String, int>{};
    final compTotal = <String, int>{};
    final details = <ExamenQuestionFeedback>[];

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final fakeEx = Exercice(
        id: item.id,
        titre: item.leconTitre,
        type: item.exerciceType,
        consigne: item.consigne,
        questions: [item.question],
      );
      final singleRes = CorrectionEngine.corrigerExercice(
        fakeEx,
        reponses.containsKey(i) ? {0: reponses[i]} : {},
      );
      final qRes = singleRes.details.first;
      if (qRes.estCorrect) {
        scoreBrut++;
        compCorrect[item.competence] = (compCorrect[item.competence] ?? 0) + 1;
      }
      compTotal[item.competence] = (compTotal[item.competence] ?? 0) + 1;

      details.add(
        ExamenQuestionFeedback(
          item: item,
          estCorrect: qRes.estCorrect,
          reponseEleveAffichee: qRes.reponseEleveAffichee,
          bonneReponseAffichee: qRes.bonneReponseAffichee,
        ),
      );
    }

    final total = items.length;
    final rawNote = total > 0 ? (scoreBrut / total) * 20.0 : 0.0;
    final noteSur20 = (rawNote * 2).round() / 2.0; // Arrondi au 0,5 point près (barème scolaire)

    final parComp = <String, CompetenceScore>{};
    for (final entry in compTotal.entries) {
      parComp[entry.key] = CompetenceScore(
        competence: entry.key,
        correct: compCorrect[entry.key] ?? 0,
        total: entry.value,
      );
    }

    return ExamenResult(
      config: config,
      date: DateTime.now(),
      dureeUtiliseeSecondes: dureeUtiliseeSecondes,
      scoreBrut: scoreBrut,
      totalQuestions: total,
      noteSur20: noteSur20,
      parCompetence: parComp,
      details: details,
    );
  }
}
