import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/erreur_item.dart';
import '../models/exercice.dart';
import '../models/lecon.dart';
import 'correction_engine.dart';
import 'storage_service.dart';

class ErrorNotebookService extends ChangeNotifier {
  static const String _storageKey = 'v2_errors';
  static const int requiredConsecutiveSuccesses = 2;

  final StorageService _storage;
  final Map<String, ErreurItem> _items = {};
  bool _loaded = false;

  ErrorNotebookService(this._storage);

  void _ensureLoaded() {
    if (_loaded || !_storage.isInitialized) return;
    _loaded = true;
    final raw = _storage.getRawJson(_storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = json.decode(raw) as List<dynamic>;
      for (final entry in list) {
        final item = ErreurItem.fromJson(entry as Map<String, dynamic>);
        if (item.key.isNotEmpty) {
          _items[item.key] = item;
        }
      }
    } catch (_) {
      // Ignorer données corrompues
    }
  }

  List<ErreurItem> get allErrors {
    _ensureLoaded();
    final list = _items.values.toList();
    list.sort((a, b) => b.lastDate.compareTo(a.lastDate));
    return list;
  }

  int get count {
    _ensureLoaded();
    return _items.length;
  }

  List<ErreurItem> filter({String niveauCode = 'all', String competence = 'all'}) {
    return allErrors.where((item) {
      if (niveauCode != 'all' && item.niveauCode != niveauCode) return false;
      if (competence != 'all' && item.competence != competence) return false;
      return true;
    }).toList();
  }

  /// Met à jour le carnet après correction d'un exercice :
  /// - Chaque question ratée est ajoutée (ou remise à 0 réussite consécutive).
  /// - Chaque question réussie déjà présente dans le carnet incrémente
  ///   `consecutiveSuccesses`, et sort du carnet dès qu'elle atteint 2.
  Future<void> recordExerciceResult({
    required Lecon lecon,
    required String niveauCode,
    required ExerciceResult result,
  }) async {
    _ensureLoaded();
    final now = DateTime.now().toIso8601String();
    final comp = lecon.competencePourExercice(result.exercice);
    bool changed = false;

    for (int i = 0; i < result.details.length; i++) {
      final detail = result.details[i];
      // Si c'est un exercice synthétique issu du carnet, on retrouve la clé d'origine via l'énoncé
      final String key = result.exercice.id.startsWith('carnet_')
          ? _findKeyByEnonce(detail.question.enonce) ?? '${result.exercice.id}_$i'
          : '${result.exercice.id}_$i';

      if (!detail.estCorrect) {
        _items[key] = ErreurItem(
          key: key,
          leconId: lecon.id,
          leconTitre: lecon.titre,
          niveauCode: niveauCode,
          niveauLibelle: lecon.niveau,
          competence: comp,
          exerciceId: result.exercice.id,
          exerciceType: result.exercice.type,
          questionIndex: i,
          question: detail.question,
          reponseEleve: detail.reponseEleveAffichee,
          bonneReponse: detail.bonneReponseAffichee,
          explication: detail.question.explication,
          consecutiveSuccesses: 0,
          lastDate: now,
        );
        changed = true;
      } else if (_items.containsKey(key)) {
        final existing = _items[key]!;
        final nextCount = existing.consecutiveSuccesses + 1;
        if (nextCount >= requiredConsecutiveSuccesses) {
          _items.remove(key);
        } else {
          _items[key] = existing.copyWith(
            consecutiveSuccesses: nextCount,
            lastDate: now,
          );
        }
        changed = true;
      }
    }

    if (changed) {
      await _persist();
    }
  }

  String? _findKeyByEnonce(String enonce) {
    for (final entry in _items.entries) {
      if (entry.value.question.enonce == enonce) {
        return entry.key;
      }
    }
    return null;
  }

  /// Construit une leçon virtuelle regroupant les erreurs filtrées par type d'exercice
  /// afin de réutiliser directement ExerciceScreen et CorrectionScreen.
  Lecon? buildRevisionLecon(List<ErreurItem> items) {
    if (items.isEmpty) return null;
    final Map<String, List<ErreurItem>> byType = {};
    for (final item in items) {
      byType.putIfAbsent(item.exerciceType, () => []).add(item);
    }

    final exercices = <Exercice>[];
    int idx = 1;
    for (final entry in byType.entries) {
      exercices.add(
        Exercice(
          id: 'carnet_${entry.key}_$idx',
          titre: 'Révision d’erreurs ($idx)',
          consigne: 'Corrige ces questions issues de ton carnet d’erreurs (2 réussites consécutives les valident).',
          type: entry.key,
          questions: entry.value.map((e) => e.question).toList(),
        ),
      );
      idx++;
    }

    return Lecon(
      id: 'carnet-revision',
      categorie: 'methode',
      competence: items.first.competence,
      titre: 'Révision du Carnet d’erreurs',
      niveau: items.first.niveauLibelle,
      aValider: false,
      contenu: const [],
      exercices: exercices,
    );
  }

  Future<void> clearAll() async {
    _items.clear();
    _loaded = true;
    await _persist();
  }

  Future<void> _persist() async {
    final encoded = json.encode(_items.values.map((e) => e.toJson()).toList());
    await _storage.setRawJson(_storageKey, encoded);
    notifyListeners();
  }
}
