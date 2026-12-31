import 'dart:js_interop';
import 'dart:typed_data';

/// Fonction définie dans web/partage.js.
@JS('rhetoriquePartagerPdf')
external JSPromise<JSString> _partagerPdf(JSUint8Array octets, String nom);

/// Renvoie `false` si le navigateur ne sait pas partager un fichier.
Future<bool> partagerDansNavigateur(Uint8List bytes, String filename) async {
  try {
    final resultat = await _partagerPdf(bytes.toJS, filename).toDart;
    return resultat.toDart != 'indisponible';
  } catch (_) {
    return false;
  }
}
