import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Une forme liée au mot (féminin, pluriel…).
class FormeMot {
  final String label;
  final String forme;
  final String? ipa;
  const FormeMot(this.label, this.forme, this.ipa);
}

/// Un sens du mot, avec un exemple éventuel.
class SensMot {
  final String definition;
  final List<String> labels;
  final String? exemple;
  final String? source;
  const SensMot({required this.definition, this.labels = const [], this.exemple, this.source});
}

/// Une entrée complète du dictionnaire (un mot + une nature grammaticale).
class EntreeDico {
  final String mot;
  final String nature;
  final String? genre; // m, f, mf, inv
  final String? ipa;
  final List<FormeMot> formes;
  final List<SensMot> sens;
  final List<String> synonymes;
  final List<String> antonymes;
  final String? etymologie;

  /// Si la recherche portait sur une forme fléchie (« chevaux »), on garde l'explication.
  final String? viaForme;

  const EntreeDico({
    required this.mot,
    required this.nature,
    this.genre,
    this.ipa,
    this.formes = const [],
    this.sens = const [],
    this.synonymes = const [],
    this.antonymes = const [],
    this.etymologie,
    this.viaForme,
  });

  String? get genreLibelle {
    switch (genre) {
      case 'm':
        return 'masculin';
      case 'f':
        return 'féminin';
      case 'mf':
        return 'masculin et féminin';
      case 'inv':
        return 'invariable';
    }
    return null;
  }

  factory EntreeDico.fromJson(Map<String, dynamic> j, {String? viaForme}) {
    List<String> strs(dynamic v) => v == null ? const [] : (v as List).map((e) => e.toString()).toList();
    return EntreeDico(
      mot: j['w'] as String,
      nature: ((j['p'] ?? '') as String).replaceAll(RegExp(r'\s+\d+$'), ''),
      genre: j['g'] as String?,
      ipa: j['i'] as String?,
      formes: ((j['f'] as List?) ?? const [])
          .map((f) => FormeMot(f[0] as String, f[1] as String, f.length > 2 ? f[2] as String? : null))
          .toList(),
      sens: ((j['s'] as List?) ?? const [])
          .map((s) => SensMot(
                definition: s['d'] as String,
                labels: strs(s['l']),
                exemple: s['x'] as String?,
                source: s['r'] as String?,
              ))
          .toList(),
      synonymes: strs(j['sy']),
      antonymes: strs(j['an']),
      etymologie: j['e'] as String?,
      viaForme: viaForme,
    );
  }
}

/// Dictionnaire complet de la langue française, hors ligne.
///
/// Données : Wiktionnaire (CC BY-SA 4.0) via l'extraction kaikki.org,
/// compactées par `tool/build_dictionnaire.py` dans `assets/dico/`.
class DictionnaireFrancaisService {
  DictionnaireFrancaisService._();
  static final DictionnaireFrancaisService instance = DictionnaireFrancaisService._();

  List<String>? _normIndex;
  List<String>? _motsIndex;
  Future<void>? _chargementIndex;
  final Map<String, Map<String, dynamic>> _tranches = {};

  bool get indexPret => _normIndex != null;
  int get nombreDeMots => _normIndex?.length ?? 0;

  static String normaliser(String s) {
    final lower = s.toLowerCase().replaceAll('œ', 'oe').replaceAll('æ', 'ae').replaceAll('’', "'");
    final buf = StringBuffer();
    for (final rune in lower.runes) {
      final c = String.fromCharCode(rune);
      buf.write(_sansAccent[c] ?? c);
    }
    return buf.toString().trim();
  }

  static const Map<String, String> _sansAccent = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a',
    'ç': 'c',
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
    'ñ': 'n',
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o',
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
    'ý': 'y', 'ÿ': 'y',
  };

  static String cleTranche(String norm) {
    final buf = StringBuffer();
    for (final c in norm.split('')) {
      if (c.compareTo('a') >= 0 && c.compareTo('z') <= 0 && c.length == 1) buf.write(c);
      if (buf.length == 2) break;
    }
    final k = buf.toString();
    if (k.isEmpty) return '__';
    return k.padRight(2, '_');
  }

  static String _gunzip(Uint8List bytes) =>
      utf8.decode(GZipDecoder().decodeBytes(bytes));

  static List<List<String>> _parseIndex(Uint8List bytes) {
    final texte = _gunzip(bytes);
    final norms = <String>[];
    final mots = <String>[];
    for (final ligne in const LineSplitter().convert(texte)) {
      final tab = ligne.indexOf('\t');
      if (tab <= 0) continue;
      norms.add(ligne.substring(0, tab));
      mots.add(ligne.substring(tab + 1));
    }
    return [norms, mots];
  }

  static Map<String, dynamic> _parseTranche(Uint8List bytes) =>
      jsonDecode(_gunzip(bytes)) as Map<String, dynamic>;

  /// Charge la liste des mots (pour les suggestions pendant la frappe).
  Future<void> chargerIndex() {
    return _chargementIndex ??= () async {
      final data = await rootBundle.load('assets/dico/index.txt.gz');
      final res = await compute(_parseIndex, data.buffer.asUint8List());
      _normIndex = res[0];
      _motsIndex = res[1];
    }();
  }

  Future<Map<String, dynamic>> _tranche(String cle) async {
    final cached = _tranches[cle];
    if (cached != null) return cached;
    Map<String, dynamic> contenu;
    try {
      final data = await rootBundle.load('assets/dico/$cle.json.gz');
      contenu = await compute(_parseTranche, data.buffer.asUint8List());
    } catch (_) {
      contenu = const {};
    }
    if (_tranches.length > 40) _tranches.remove(_tranches.keys.first);
    _tranches[cle] = contenu;
    return contenu;
  }

  /// Mots commençant par [prefixe] (sans tenir compte des accents ni de la casse).
  List<String> suggestions(String prefixe, {int limite = 30}) {
    final norms = _normIndex;
    final mots = _motsIndex;
    final p = normaliser(prefixe);
    if (norms == null || mots == null || p.isEmpty) return const [];
    int lo = 0, hi = norms.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (norms[mid].compareTo(p) < 0) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    // On collecte largement, puis on classe : mots courants (minuscules) et
    // courts d'abord, noms propres / gentilés (majuscule initiale) ensuite.
    final candidats = <String>[];
    for (int i = lo; i < norms.length && candidats.length < 3000; i++) {
      if (!norms[i].startsWith(p)) break;
      candidats.add(mots[i]);
    }
    bool majuscule(String w) => w.isNotEmpty && w[0] != w[0].toLowerCase();
    candidats.sort((a, b) {
      final ma = majuscule(a) ? 1 : 0, mb = majuscule(b) ? 1 : 0;
      if (ma != mb) return ma - mb;
      if (a.length != b.length) return a.length - b.length;
      return a.compareTo(b);
    });
    return candidats.take(limite).toList();
  }

  /// Toutes les entrées d'un mot. Une forme fléchie (« chevaux », « belle »)
  /// renvoie l'entrée du mot de base, avec une note explicative.
  Future<List<EntreeDico>> rechercher(String mot) async {
    final norm = normaliser(mot);
    if (norm.isEmpty) return const [];
    final tranche = await _tranche(cleTranche(norm));
    final brut = (tranche[norm] as List?) ?? const [];

    // Préférer l'orthographe exacte tapée (« pêche » avant « péché »).
    final exactes = brut.where((e) => e['w'] == mot.trim()).toList();
    final items = exactes.isNotEmpty ? [...exactes, ...brut.where((e) => e['w'] != mot.trim() && e['v'] == null)] : brut;

    final out = <EntreeDico>[];
    final dejaVus = <String>{};
    for (final e in items) {
      final map = e as Map<String, dynamic>;
      if (map['v'] != null) {
        final lemme = map['v'] as String;
        if (!dejaVus.add('v:$lemme')) continue;
        final lemmeNorm = normaliser(lemme);
        final t2 = await _tranche(cleTranche(lemmeNorm));
        for (final l in (t2[lemmeNorm] as List?) ?? const []) {
          final lm = l as Map<String, dynamic>;
          if (lm['v'] == null && lm['w'] == lemme) {
            out.add(EntreeDico.fromJson(lm, viaForme: '« ${map['w']} » : ${map['n']}'));
          }
        }
      } else {
        out.add(EntreeDico.fromJson(map));
      }
    }
    return out;
  }
}
