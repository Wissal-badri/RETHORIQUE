import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/theme_palette.dart';
import 'pdf_export_service.dart';

class StorageService extends ChangeNotifier {
  late SharedPreferences _prefs;
  bool _isInitialized = false;
  double _fontScale = 1.0;
  AppReadingTheme _readingTheme = AppReadingTheme.parchemin;

  Set<String> _favorites = {};
  Map<String, String> _notes = {};
  Map<String, double> _bookmarks = {};
  Map<String, List<int>> _highlights = {};
  String? _lastLeconId;
  String? _preferredLevelCode;
  bool _hasCompletedOnboarding = false;
  String? _userName;

  bool get isInitialized => _isInitialized;
  double get fontScale => _fontScale;
  AppReadingTheme get readingTheme => _readingTheme;
  Set<String> get favorites => Set.unmodifiable(_favorites);
  Map<String, String> get notes => Map.unmodifiable(_notes);
  String? get lastLeconId => _lastLeconId;
  String? get preferredLevelCode => _preferredLevelCode;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  String? get userName => _userName;
  bool get hasUserName => (_userName ?? '').trim().isNotEmpty;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _fontScale = _prefs.getDouble('font_scale') ?? 1.0;
    _readingTheme = AppReadingTheme.fromKey(_prefs.getString('v2_theme_mode'));
    _lastLeconId = _prefs.getString('v2_last_lecon_id');
    _preferredLevelCode = _prefs.getString('v2_preferred_level');
    _hasCompletedOnboarding = _prefs.getBool('v2_onboarding_done') ?? false;
    _userName = _prefs.getString('v2_user_name');
    PdfExportService.nomEleve = _userName;

    final favList = _prefs.getStringList('v2_favorites') ?? [];
    _favorites = favList.toSet();

    _notes = _decodeStringMap(_prefs.getString('v2_notes'));
    _bookmarks = _decodeDoubleMap(_prefs.getString('v2_bookmarks'));
    _highlights = _decodeIntListMap(_prefs.getString('v2_highlights'));

    _isInitialized = true;
    notifyListeners();
  }

  // --- Accès bas niveau pour services v2 (carnet d'erreurs, flashcards, etc.) ---
  String? getRawJson(String key) => _isInitialized ? _prefs.getString(key) : null;

  Future<void> setRawJson(String key, String value) async {
    if (!_isInitialized) await init();
    await _prefs.setString(key, value);
    notifyListeners();
  }

  // --- Niveau principal & premier lancement (Phase 5) ---
  Future<void> setPreferredLevel(String? levelCode, {bool markOnboardingDone = true}) async {
    if (!_isInitialized) await init();
    _preferredLevelCode = levelCode;
    if (levelCode == null || levelCode.isEmpty) {
      await _prefs.remove('v2_preferred_level');
    } else {
      await _prefs.setString('v2_preferred_level', levelCode);
    }
    if (markOnboardingDone) {
      _hasCompletedOnboarding = true;
      await _prefs.setBool('v2_onboarding_done', true);
    }
    notifyListeners();
  }

  // --- Nom de l'élève (affiché dans les PDF) ---
  Future<void> setUserName(String name) async {
    if (!_isInitialized) await init();
    final n = name.trim();
    _userName = n.isEmpty ? null : n;
    if (_userName == null) {
      await _prefs.remove('v2_user_name');
    } else {
      await _prefs.setString('v2_user_name', _userName!);
    }
    PdfExportService.nomEleve = _userName;
    notifyListeners();
  }

  // --- Thème de lecture ---
  Future<void> setReadingTheme(AppReadingTheme theme) async {
    if (!_isInitialized) await init();
    _readingTheme = theme;
    await _prefs.setString('v2_theme_mode', theme.storageKey);
    notifyListeners();
  }

  // --- Favoris ---
  bool isFavorite(String leconId) => _favorites.contains(leconId);

  Future<void> toggleFavorite(String leconId) async {
    if (!_isInitialized) await init();
    if (_favorites.contains(leconId)) {
      _favorites.remove(leconId);
    } else {
      _favorites.add(leconId);
    }
    await _prefs.setStringList('v2_favorites', _favorites.toList());
    notifyListeners();
  }

  // --- Notes personnelles ---
  String getNote(String leconId) => _notes[leconId] ?? '';

  bool hasNote(String leconId) => (_notes[leconId] ?? '').trim().isNotEmpty;

  Future<void> saveNote(String leconId, String text) async {
    if (!_isInitialized) await init();
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      _notes.remove(leconId);
    } else {
      _notes[leconId] = text;
    }
    await _prefs.setString('v2_notes', json.encode(_notes));
    notifyListeners();
  }

  // --- Marque-page de position (scroll offset) ---
  double? getBookmarkOffset(String leconId) => _bookmarks[leconId];

  Future<void> saveBookmarkOffset(String leconId, double offset) async {
    if (!_isInitialized) await init();
    if (offset < 80) {
      _bookmarks.remove(leconId);
    } else {
      _bookmarks[leconId] = offset;
    }
    await _prefs.setString('v2_bookmarks', json.encode(_bookmarks));
  }

  Future<void> setLastLeconId(String leconId) async {
    if (!_isInitialized) await init();
    _lastLeconId = leconId;
    await _prefs.setString('v2_last_lecon_id', leconId);
    notifyListeners();
  }

  // --- Surlignage de paragraphes ---
  Set<int> getHighlights(String leconId) => (_highlights[leconId] ?? const []).toSet();

  Future<void> toggleHighlight(String leconId, int blockIndex) async {
    if (!_isInitialized) await init();
    final set = getHighlights(leconId);
    if (set.contains(blockIndex)) {
      set.remove(blockIndex);
    } else {
      set.add(blockIndex);
    }
    if (set.isEmpty) {
      _highlights.remove(leconId);
    } else {
      _highlights[leconId] = set.toList()..sort();
    }
    await _prefs.setString('v2_highlights', json.encode(_highlights));
    notifyListeners();
  }

  // --- Sauvegarde des scores ---
  int getBestScore(String exerciceId) {
    if (!_isInitialized) return 0;
    return _prefs.getInt('best_score_$exerciceId') ?? 0;
  }

  int getExerciseTotal(String exerciceId) {
    if (!_isInitialized) return 0;
    return _prefs.getInt('total_$exerciceId') ?? 0;
  }

  String? getLastAttemptDate(String exerciceId) {
    if (!_isInitialized) return null;
    return _prefs.getString('last_date_$exerciceId');
  }

  Future<void> saveScore({
    required String exerciceId,
    required String leconId,
    required int score,
    required int total,
  }) async {
    if (!_isInitialized) await init();

    final int currentBest = getBestScore(exerciceId);
    if (score > currentBest || !_prefs.containsKey('best_score_$exerciceId')) {
      await _prefs.setInt('best_score_$exerciceId', score);
      await _prefs.setInt('total_$exerciceId', total);
    }

    await _prefs.setString('last_date_$exerciceId', DateTime.now().toIso8601String());
    notifyListeners();
  }

  // Calcul du score global d'une leçon (somme des meilleurs scores de ses exercices)
  Map<String, dynamic> getLeconProgress(String leconId, List<String> exerciceIds) {
    if (exerciceIds.isEmpty) {
      return {'score': 0, 'total': 0, 'pct': 0.0, 'completed': false};
    }

    int totalScore = 0;
    int maxPossible = 0;
    int doneCount = 0;

    for (final exId in exerciceIds) {
      if (_prefs.containsKey('best_score_$exId')) {
        doneCount++;
        totalScore += getBestScore(exId);
        maxPossible += getExerciseTotal(exId);
      }
    }

    final double pct = maxPossible > 0 ? (totalScore / maxPossible) * 100.0 : 0.0;
    final bool completed = doneCount == exerciceIds.length && pct >= 80.0;

    return {
      'score': totalScore,
      'total': maxPossible,
      'pct': pct,
      'completed': completed,
      'attempted': doneCount > 0,
    };
  }

  // --- Réglage de taille de police (A- / A+) ---
  Future<void> setFontScale(double scale) async {
    _fontScale = scale.clamp(0.85, 1.35);
    await _prefs.setDouble('font_scale', _fontScale);
    notifyListeners();
  }

  Future<void> increaseFontSize() async {
    await setFontScale(_fontScale + 0.1);
  }

  Future<void> decreaseFontSize() async {
    await setFontScale(_fontScale - 0.1);
  }

  // --- Export / Import brut pour la sauvegarde locale (Phase 4.3) ---
  Map<String, dynamic> exportAllPrefs() {
    if (!_isInitialized) return {};
    final map = <String, dynamic>{};
    for (final k in _prefs.getKeys()) {
      final val = _prefs.get(k);
      if (val is String || val is int || val is double || val is bool) {
        map[k] = val;
      } else if (val is List<String>) {
        map[k] = val;
      }
    }
    return map;
  }

  Future<void> importAllPrefs(Map<String, dynamic> data) async {
    if (!_isInitialized) await init();
    await _prefs.clear();
    for (final entry in data.entries) {
      final v = entry.value;
      if (v is String) {
        await _prefs.setString(entry.key, v);
      } else if (v is int) {
        await _prefs.setInt(entry.key, v);
      } else if (v is double) {
        await _prefs.setDouble(entry.key, v);
      } else if (v is bool) {
        await _prefs.setBool(entry.key, v);
      } else if (v is List) {
        await _prefs.setStringList(entry.key, v.map((e) => e.toString()).toList());
      }
    }
    // Recharger l'état en mémoire
    _isInitialized = false;
    await init();
  }

  // --- Réinitialisation de la progression ---
  Future<void> resetAllProgress() async {
    if (!_isInitialized) await init();
    final keys = _prefs.getKeys().toList();
    for (final k in keys) {
      if (k.startsWith('best_score_') ||
          k.startsWith('total_') ||
          k.startsWith('last_date_') ||
          k == 'v2_errors' ||
          k == 'v2_bookmarks' ||
          k == 'v2_last_lecon_id') {
        await _prefs.remove(k);
      }
    }
    _bookmarks.clear();
    _lastLeconId = null;
    notifyListeners();
  }

  Map<String, String> _decodeStringMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = json.decode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return {};
    }
  }

  Map<String, double> _decodeDoubleMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = json.decode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toDouble()));
    } catch (_) {
      return {};
    }
  }

  Map<String, List<int>> _decodeIntListMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = json.decode(raw) as Map<String, dynamic>;
      return decoded.map(
        (k, v) => MapEntry(k, (v as List<dynamic>).map((e) => (e as num).toInt()).toList()),
      );
    } catch (_) {
      return {};
    }
  }
}
