import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'voix_navigateur_stub.dart' if (dart.library.js_interop) 'voix_navigateur_web.dart';

enum TtsSpeed {
  lente(0.40, 0.75, 'Lente'),
  normale(0.52, 1.0, 'Normale');

  final double rate;

  /// Dans un navigateur, la vitesse normale vaut 1 (et non 0,5).
  final double rateNavigateur;
  final String label;
  const TtsSpeed(this.rate, this.rateNavigateur, this.label);
}

/// Service de synthèse vocale hors-ligne (wrapper sécurisé autour de flutter_tts).
/// Ne plante jamais même si le moteur TTS ou la voix fr-FR est indisponible.
class TtsService extends ChangeNotifier {
  late final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool _available = false;
  bool _isSpeaking = false;
  TtsSpeed _speed = TtsSpeed.normale;
  String? _statusMessage;
  VoidCallback? _onCompleteCallback;

  bool get isAvailable => _available;
  bool get isSpeaking => _isSpeaking;
  TtsSpeed get speed => _speed;
  String? get statusMessage => _statusMessage;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    if (kIsWeb) {
      _available = VoixNavigateur.disponible;
      if (!_available) {
        _statusMessage = 'Ce navigateur ne propose pas la lecture à voix haute.';
      }
      notifyListeners();
      return;
    }
    try {
      final langResult = await _tts.setLanguage('fr-FR');
      await _tts.setSpeechRate(_speed.rate);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);

      _tts.setStartHandler(() {
        _isSpeaking = true;
        notifyListeners();
      });
      _tts.setCompletionHandler(() {
        _isSpeaking = false;
        notifyListeners();
        final cb = _onCompleteCallback;
        _onCompleteCallback = null;
        cb?.call();
      });
      _tts.setCancelHandler(() {
        _isSpeaking = false;
        _onCompleteCallback = null;
        notifyListeners();
      });
      _tts.setErrorHandler((msg) {
        _isSpeaking = false;
        _statusMessage = 'Synthèse vocale indisponible : $msg';
        _onCompleteCallback = null;
        notifyListeners();
      });

      // Sur certains navigateurs/appareils, setLanguage renvoie 1 ou true ou null.
      _available = langResult != 0 && langResult != false;
      if (!_available) {
        _statusMessage =
            'Aucune voix française (fr-FR) n’a été détectée sur cet appareil. Vérifiez les paramètres de synthèse vocale de votre système.';
      }
    } catch (e) {
      _available = false;
      _statusMessage =
          'La synthèse vocale n’est pas disponible sur cet appareil. Vous pouvez néanmoins lire le texte ou vous entraîner à l’écrit.';
    }
    notifyListeners();
  }

  Future<void> setSpeed(TtsSpeed newSpeed) async {
    _speed = newSpeed;
    if (kIsWeb) {
      notifyListeners();
      return;
    }
    try {
      await _tts.setSpeechRate(newSpeed.rate);
    } catch (_) {}
    notifyListeners();
  }

  /// Convertit un texte en version « dictée » en annonçant la ponctuation à voix haute.
  static String preparerTextePourDictee(String texte) {
    return texte
        .replaceAll('...', ' points de suspension ')
        .replaceAll('…', ' points de suspension ')
        .replaceAll(';', ' point-virgule ')
        .replaceAll(':', ' deux-points ')
        .replaceAll('?', ' point d’interrogation ')
        .replaceAll('!', ' point d’exclamation ')
        .replaceAll(',', ' virgule ')
        .replaceAll('.', ' point ')
        .replaceAll('«', ' ouvrez les guillemets ')
        .replaceAll('»', ' fermez les guillemets ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Découpe un texte en phrases pour la lecture progressive.
  static List<String> decouperEnPhrases(String texte) {
    final matches = RegExp(r'[^.!?…]+[.!?…]?').allMatches(texte.trim());
    return matches
        .map((m) => m.group(0)?.trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
  }

  Future<bool> speak(String text, {VoidCallback? onComplete}) async {
    if (!_initialized) await init();
    if (!_available) {
      notifyListeners();
      return false;
    }
    final cleaned = text.replaceAll('**', '').replaceAll('*', '').trim();
    if (cleaned.isEmpty) return false;

    if (kIsWeb) {
      _isSpeaking = true;
      VoixNavigateur.parler(cleaned, _speed.rateNavigateur, () {
        _isSpeaking = false;
        notifyListeners();
        onComplete?.call();
      }, (erreur) {
        _isSpeaking = false;
        _statusMessage = 'Synthèse vocale indisponible : $erreur';
        notifyListeners();
      });
      notifyListeners();
      return true;
    }

    try {
      await _tts.stop();
      _onCompleteCallback = onComplete;
      _isSpeaking = true;
      notifyListeners();
      await _tts.setSpeechRate(_speed.rate);
      await _tts.speak(cleaned);
      return true;
    } catch (e) {
      _isSpeaking = false;
      _statusMessage = 'Impossible de lire l’audio sur cet appareil.';
      _onCompleteCallback = null;
      notifyListeners();
      return false;
    }
  }

  Future<void> stop() async {
    _onCompleteCallback = null;
    _isSpeaking = false;
    if (kIsWeb) {
      VoixNavigateur.arreter();
      notifyListeners();
      return;
    }
    try {
      await _tts.stop();
    } catch (_) {}
    notifyListeners();
  }
}
