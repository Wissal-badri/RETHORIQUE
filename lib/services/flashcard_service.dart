import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/flashcard.dart';
import '../models/lecon.dart';
import '../models/niveau.dart';
import 'storage_service.dart';

class FlashcardService extends ChangeNotifier {
  static const String _storageKey = 'v2_flashcards';

  /// Intervalles de Leitner en jours pour les boîtes 1 à 5.
  static const List<int> leitnerIntervalsDays = [1, 2, 4, 8, 16];

  final StorageService _storage;
  final Map<String, FlashcardProgress> _progress = {};
  List<Flashcard> _deck = [];
  bool _loaded = false;

  FlashcardService(this._storage);

  void _ensureLoaded() {
    if (_loaded || !_storage.isInitialized) return;
    _loaded = true;
    final raw = _storage.getRawJson(_storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final map = json.decode(raw) as Map<String, dynamic>;
      _progress.clear();
      map.forEach((k, v) {
        _progress[k] = FlashcardProgress.fromJson(v as Map<String, dynamic>);
      });
    } catch (_) {}
  }

  /// Construit (ou met à jour) le paquet complet de cartes mémoire à partir de tous les niveaux.
  List<Flashcard> buildDeck(List<Niveau> niveaux, {DateTime? now}) {
    _ensureLoaded();
    final ref = now ?? DateTime.now();
    final defaultDue = DateTime(ref.year, ref.month, ref.day);
    final cards = <Flashcard>[];

    for (final niveau in niveaux) {
      for (final lecon in niveau.lecons) {
        int cardIdx = 0;

        for (final bloc in lecon.contenu) {
          if (bloc is BlocRetenir && bloc.texte.trim().isNotEmpty) {
            final id = 'fc_${lecon.id}_ret_$cardIdx';
            cardIdx++;
            final prog = _progress[id];
            cards.add(
              Flashcard(
                id: id,
                niveauCode: niveau.code,
                niveauLibelle: niveau.nom,
                competence: lecon.competence,
                leconId: lecon.id,
                leconTitre: lecon.titre,
                recto: 'À retenir — ${lecon.titre}',
                verso: _stripMarkdown(bloc.texte),
                box: prog?.box ?? 1,
                nextReviewDate: prog != null
                    ? (DateTime.tryParse(prog.nextReviewIso) ?? defaultDue)
                    : defaultDue,
              ),
            );
          } else if (bloc is BlocTableau && bloc.lignes.isNotEmpty) {
            // Générer jusqu'à 3 cartes ciblées par tableau (terme -> définition / règle / exemple)
            int addedFromTable = 0;
            final h0 = bloc.entetes.isNotEmpty ? bloc.entetes[0] : 'Notion';
            for (final row in bloc.lignes) {
              if (addedFromTable >= 3) break;
              if (row.length < 2) continue;
              final left = _stripMarkdown(row[0]).trim();
              final right = row
                  .skip(1)
                  .map((c) => _stripMarkdown(c).trim())
                  .where((c) => c.isNotEmpty)
                  .join(' — ');
              if (left.length < 3 || right.length < 4) continue;

              final id = 'fc_${lecon.id}_tab_$cardIdx';
              cardIdx++;
              addedFromTable++;
              final prog = _progress[id];
              cards.add(
                Flashcard(
                  id: id,
                  niveauCode: niveau.code,
                  niveauLibelle: niveau.nom,
                  competence: lecon.competence,
                  leconId: lecon.id,
                  leconTitre: lecon.titre,
                  recto: '$h0 : $left\n(${lecon.titre})',
                  verso: right,
                  box: prog?.box ?? 1,
                  nextReviewDate: prog != null
                      ? (DateTime.tryParse(prog.nextReviewIso) ?? defaultDue)
                      : defaultDue,
                ),
              );
            }
          }
        }
      }
    }

    _deck = cards;
    return cards;
  }

  List<Flashcard> get deck => List.unmodifiable(_deck);

  List<Flashcard> getDueCards({
    String niveauCode = 'all',
    String competence = 'all',
    DateTime? now,
  }) {
    return _deck.where((c) {
      if (niveauCode != 'all' && c.niveauCode != niveauCode) return false;
      if (competence != 'all' && c.competence != competence) return false;
      return c.isDue(now);
    }).toList();
  }

  int countDue({String niveauCode = 'all', String competence = 'all', DateTime? now}) {
    return getDueCards(niveauCode: niveauCode, competence: competence, now: now).length;
  }

  Map<int, int> boxDistribution({String niveauCode = 'all'}) {
    final map = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (final c in _deck) {
      if (niveauCode != 'all' && c.niveauCode != niveauCode) continue;
      map[c.box] = (map[c.box] ?? 0) + 1;
    }
    return map;
  }

  /// Calcule la nouvelle boîte et la prochaine date selon l'algorithme de Leitner (5 boîtes).
  static FlashcardProgress computeNextLeitner(
    int currentBox,
    LeitnerRating rating, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    int nextBox;
    int daysToAdd;

    switch (rating) {
      case LeitnerRating.savais:
        nextBox = (currentBox + 1).clamp(1, 5);
        daysToAdd = leitnerIntervalsDays[nextBox - 1];
        break;
      case LeitnerRating.hesitant:
        nextBox = currentBox.clamp(1, 5);
        daysToAdd = 1;
        break;
      case LeitnerRating.neSavaisPas:
        nextBox = 1;
        daysToAdd = 1;
        break;
    }

    final nextDate = today.add(Duration(days: daysToAdd));
    return FlashcardProgress(
      box: nextBox,
      nextReviewIso: nextDate.toIso8601String(),
    );
  }

  Future<Flashcard> reviewCard(
    Flashcard card,
    LeitnerRating rating, {
    DateTime? now,
  }) async {
    _ensureLoaded();
    final next = computeNextLeitner(card.box, rating, now: now);
    _progress[card.id] = next;

    final updated = card.copyWith(
      box: next.box,
      nextReviewDate: DateTime.parse(next.nextReviewIso),
    );

    final idx = _deck.indexWhere((c) => c.id == card.id);
    if (idx != -1) {
      _deck[idx] = updated;
    }

    await _persist();
    return updated;
  }

  Future<void> clearAll() async {
    _progress.clear();
    _loaded = true;
    await _storage.setRawJson(_storageKey, '{}');
    notifyListeners();
  }

  Future<void> _persist() async {
    final encoded = json.encode(
      _progress.map((k, v) => MapEntry(k, v.toJson())),
    );
    await _storage.setRawJson(_storageKey, encoded);
    notifyListeners();
  }

  static String _stripMarkdown(String text) {
    return text.replaceAll('**', '').replaceAll('*', '').trim();
  }
}
