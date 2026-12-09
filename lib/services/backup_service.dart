import 'dart:convert';
import 'storage_service.dart';

class BackupPreview {
  final int version;
  final String exportedAtIso;
  final int nbScores;
  final int nbFavoris;
  final int nbNotes;
  final int nbErreurs;
  final int nbExamens;
  final Map<String, dynamic> rawPrefs;

  const BackupPreview({
    required this.version,
    required this.exportedAtIso,
    required this.nbScores,
    required this.nbFavoris,
    required this.nbNotes,
    required this.nbErreurs,
    required this.nbExamens,
    required this.rawPrefs,
  });
}

class BackupService {
  static const int currentSchemaVersion = 2;

  /// Exporte toute la progression locale en chaîne JSON formatée et versionnée.
  static String exportBackupJson(StorageService storage) {
    final prefs = storage.exportAllPrefs();
    final payload = {
      'app': 'Rhétorique',
      'schemaVersion': currentSchemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'prefs': prefs,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Valide un JSON de sauvegarde et retourne un aperçu lisible avant confirmation.
  /// Retourne `null` si le JSON est invalide ou incompatible.
  static BackupPreview? parseAndPreview(String jsonStr) {
    try {
      final decoded = json.decode(jsonStr.trim());
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['app'] != 'Rhétorique') return null;
      final version = (decoded['schemaVersion'] as num?)?.toInt() ?? 0;
      if (version < 1 || version > currentSchemaVersion) return null;

      final prefs = decoded['prefs'];
      if (prefs is! Map<String, dynamic>) return null;

      int scores = 0;
      for (final k in prefs.keys) {
        if (k.startsWith('best_score_')) scores++;
      }

      int favs = 0;
      if (prefs['v2_favorites'] is List) {
        favs = (prefs['v2_favorites'] as List).length;
      }

      int notes = 0;
      if (prefs['v2_notes'] is String) {
        try {
          notes = (json.decode(prefs['v2_notes'] as String) as Map).length;
        } catch (_) {}
      }

      int erreurs = 0;
      if (prefs['v2_errors'] is String) {
        try {
          erreurs = (json.decode(prefs['v2_errors'] as String) as List).length;
        } catch (_) {}
      }

      int examens = 0;
      if (prefs['v2_exam_history'] is String) {
        try {
          examens = (json.decode(prefs['v2_exam_history'] as String) as List).length;
        } catch (_) {}
      }

      return BackupPreview(
        version: version,
        exportedAtIso: decoded['exportedAt'] as String? ?? '',
        nbScores: scores,
        nbFavoris: favs,
        nbNotes: notes,
        nbErreurs: erreurs,
        nbExamens: examens,
        rawPrefs: prefs,
      );
    } catch (_) {
      return null;
    }
  }

  /// Restaure effectivement les préférences validées dans `StorageService`.
  static Future<void> applyRestore(
    StorageService storage,
    BackupPreview preview,
  ) async {
    await storage.importAllPrefs(preview.rawPrefs);
  }
}
