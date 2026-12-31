import 'dart:typed_data';

import 'package:printing/printing.dart';

import 'partage_pdf_stub.dart' if (dart.library.js_interop) 'partage_pdf_web.dart';

/// Partage un PDF : feuille de partage du téléphone, ou téléchargement
/// dans un navigateur d'ordinateur.
class PartagePdfService {
  PartagePdfService._();

  static Future<void> partager({required Uint8List bytes, required String filename}) async {
    if (await partagerDansNavigateur(bytes, filename)) return;
    await Printing.sharePdf(bytes: bytes, filename: filename);
  }
}
