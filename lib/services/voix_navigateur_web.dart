import 'dart:js_interop';

/// Objet défini dans web/voix.js.
@JS('rhetoriqueVoix')
external _Voix? get _voix;

extension type _Voix(JSObject _) implements JSObject {
  external bool disponible();
  external void parler(String texte, double vitesse, JSFunction fini, JSFunction erreur);
  external void arreter();
}

class VoixNavigateur {
  static bool get disponible => _voix?.disponible() ?? false;

  static void parler(String texte, double vitesse, void Function() fini, void Function(String) erreur) {
    _voix!.parler(texte, vitesse, fini.toJS, ((JSString e) => erreur(e.toDart)).toJS);
  }

  static void arreter() => _voix?.arreter();
}
