import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/erreur_item.dart';
import '../models/examen_blanc.dart';
import '../models/exercice.dart';
import '../models/lecon.dart';
import '../models/niveau.dart';
import 'partage_pdf_service.dart';
import 'stats_service.dart';

class PdfExportService {
  /// Nom de l'élève saisi au premier lancement (affiché dans tous les PDF).
  static String? nomEleve;

  static String? get _nom {
    final n = nomEleve?.trim();
    return (n == null || n.isEmpty) ? null : n;
  }

  static pw.Widget _ligneEleve({double fontSize = 11}) => pw.Text(
        _sanitize('Élève : ${_nom ?? ''}'),
        style: pw.TextStyle(font: _tinosBold, fontSize: fontSize, color: _navy),
      );

  // Palette classique Rhétorique (identique à AppColors)
  static const PdfColor _bgParchment = PdfColor.fromInt(0xFFFAF7F0);
  static const PdfColor _cardCream = PdfColor.fromInt(0xFFF1E9DA);
  static const PdfColor _borderSand = PdfColor.fromInt(0xFFD9CBB0);
  static const PdfColor _navy = PdfColor.fromInt(0xFF14284B);
  static const PdfColor _ink = PdfColor.fromInt(0xFF1B2437);
  static const PdfColor _gold = PdfColor.fromInt(0xFFA8873A);
  static const PdfColor _errorBordeaux = PdfColor.fromInt(0xFF8E3B3B);
  static const PdfColor _tintNavy = PdfColor.fromInt(0xFFF0F2F6);
  static const PdfColor _tintBordeaux = PdfColor.fromInt(0xFFF8EFEF);
  static const PdfColor _tintGold = PdfColor.fromInt(0xFFF6F0E4);
  static const PdfColor _rowAlt = PdfColor.fromInt(0xFFF7F2E7);

  static pw.Font? _tinosRegular;
  static pw.Font? _tinosBold;
  static pw.Font? _tinosItalic;
  static pw.Font? _tinosBoldItalic;
  static pw.Font? _pinyonScript;

  static Future<void> _ensureFontsLoaded() async {
    if (_tinosRegular != null) return;

    final results = await Future.wait([
      rootBundle.load('assets/fonts/Tinos-Regular.ttf'),
      rootBundle.load('assets/fonts/Tinos-Bold.ttf'),
      rootBundle.load('assets/fonts/Tinos-Italic.ttf'),
      rootBundle.load('assets/fonts/Tinos-BoldItalic.ttf'),
      rootBundle.load('assets/fonts/PinyonScript-Regular.ttf'),
    ]);

    _tinosRegular = pw.Font.ttf(results[0]);
    _tinosBold = pw.Font.ttf(results[1]);
    _tinosItalic = pw.Font.ttf(results[2]);
    _tinosBoldItalic = pw.Font.ttf(results[3]);
    _pinyonScript = pw.Font.ttf(results[4]);
  }

  /// Génère le PDF stylisé d'une leçon et déclenche le téléchargement / partage.
  /// Le PDF reste toujours en style Parchemin, quel que soit le thème actif.
  static Future<void> exportLeconToPdf(
    Lecon lecon, {
    String? notesPersonnelles,
  }) async {
    await _ensureFontsLoaded();

    final bytes = await _buildLeconPdfBytes(
      lecon,
      notesPersonnelles: notesPersonnelles,
    );
    final filename = '${_slugify(lecon.titre)}.pdf';

    await PartagePdfService.partager(
      bytes: bytes,
      filename: filename,
    );
  }

  static Future<Uint8List> _buildLeconPdfBytes(
    Lecon lecon, {
    String? notesPersonnelles,
  }) async {
    final doc = pw.Document(
      title: lecon.titre,
      author: 'BADRI Chakib — Professeur de français',
      subject: '${lecon.categorieLibelle} — ${lecon.niveau}',
      creator: 'Rhétorique — L’art de Molière',
    );

    final theme = pw.ThemeData.withFont(
      base: _tinosRegular!,
      bold: _tinosBold!,
      italic: _tinosItalic!,
      boldItalic: _tinosBoldItalic!,
    );

    final baseBodyStyle = pw.TextStyle(
      font: _tinosRegular,
      fontSize: 11.2,
      color: _ink,
      lineSpacing: 3.4,
    );

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          theme: theme,
          margin: const pw.EdgeInsets.fromLTRB(44, 54, 44, 52),
          buildBackground: (context) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Container(
              color: _bgParchment,
              padding: const pw.EdgeInsets.all(18),
              child: pw.Container(
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _borderSand, width: 0.6),
                ),
              ),
            ),
          ),
        ),
        header: (context) => _buildRunningHeader(lecon, context),
        footer: (context) => _buildRunningFooter(context),
        build: (context) {
          final widgets = <pw.Widget>[
            _buildTitleBanner(lecon),
            pw.SizedBox(height: 14),
          ];

          for (int i = 0; i < lecon.contenu.length; i++) {
            final bloc = lecon.contenu[i];
            if (bloc is BlocParagraphe) {
              if (i == 0) {
                widgets.add(_buildLettrineParagraph(bloc.texte, baseBodyStyle));
              } else {
                widgets.add(
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 10),
                    child: _buildRichText(bloc.texte, baseBodyStyle),
                  ),
                );
              }
            } else if (bloc is BlocSousTitre) {
              widgets.add(_buildSousTitre(bloc.texte));
            } else if (bloc is BlocExemple) {
              widgets.add(
                _buildCallout(
                  label: 'EXEMPLES & ILLUSTRATIONS',
                  texte: bloc.texte,
                  accentColor: _gold,
                  bgColor: _tintGold,
                  textStyle: baseBodyStyle.copyWith(
                    font: _tinosItalic,
                    fontStyle: pw.FontStyle.italic,
                    color: _navy,
                    fontSize: 10.6,
                  ),
                ),
              );
            } else if (bloc is BlocRetenir) {
              widgets.add(
                _buildCallout(
                  label: 'À RETENIR',
                  texte: bloc.texte,
                  accentColor: _navy,
                  bgColor: _tintNavy,
                  textStyle: baseBodyStyle.copyWith(fontSize: 10.6),
                ),
              );
            } else if (bloc is BlocPiege) {
              widgets.add(
                _buildCallout(
                  label: 'PIÈGES À ÉVITER',
                  texte: bloc.texte,
                  accentColor: _errorBordeaux,
                  bgColor: _tintBordeaux,
                  textStyle: baseBodyStyle.copyWith(fontSize: 10.6),
                ),
              );
            } else if (bloc is BlocTableau) {
              widgets.add(_buildTableau(bloc));
            } else if (bloc is BlocSchema) {
              widgets.add(_buildSchemaNote(bloc.id));
            }
          }

          if (notesPersonnelles != null && notesPersonnelles.trim().isNotEmpty) {
            widgets.add(pw.SizedBox(height: 10));
            widgets.add(
              _buildCallout(
                label: 'MES NOTES PERSONNELLES',
                texte: notesPersonnelles.trim(),
                accentColor: _gold,
                bgColor: _tintGold,
                textStyle: baseBodyStyle.copyWith(fontSize: 10.6),
              ),
            );
          }

          return widgets;
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildRunningHeader(Lecon lecon, pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      padding: const pw.EdgeInsets.only(bottom: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: _gold, width: 0.8),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(
            'Rhétorique',
            style: pw.TextStyle(
              font: _pinyonScript,
              fontSize: 22,
              color: _navy,
            ),
          ),
          pw.Text(
            _sanitize('${lecon.categorieLibelle.toUpperCase()}  •  ${lecon.niveau.toUpperCase()}'),
            style: pw.TextStyle(
              font: _tinosBold,
              fontSize: 8.5,
              letterSpacing: 1.0,
              color: _gold,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildRunningFooter(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 12),
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: _borderSand, width: 0.7),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            '© BADRI Chakib · Professeur de français',
            style: pw.TextStyle(
              font: _tinosItalic,
              fontSize: 8,
              color: _ink,
            ),
          ),
          if (_nom != null)
            pw.Text(
              _sanitize('Élève : $_nom'),
              style: pw.TextStyle(font: _tinosBold, fontSize: 8.5, color: _gold),
            ),
          pw.Text(
            'Page ${context.pageNumber} / ${context.pagesCount}',
            style: pw.TextStyle(
              font: _tinosBold,
              fontSize: 8.5,
              color: _navy,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildTitleBanner(Lecon lecon) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: const pw.BoxDecoration(
                color: _navy,
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(12)),
              ),
              child: pw.Text(
                _sanitize(lecon.categorieLibelle.toUpperCase()),
                style: pw.TextStyle(
                  font: _tinosBold,
                  fontSize: 8.5,
                  letterSpacing: 0.9,
                  color: PdfColors.white,
                ),
              ),
            ),
            pw.SizedBox(width: 8),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: pw.BoxDecoration(
                color: _cardCream,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
                border: pw.Border.all(color: _gold, width: 0.8),
              ),
              child: pw.Text(
                _sanitize(lecon.niveau),
                style: pw.TextStyle(
                  font: _tinosBold,
                  fontSize: 8.5,
                  color: _navy,
                ),
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          _sanitize(lecon.titre.toUpperCase()),
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            font: _tinosBold,
            fontSize: 16.5,
            letterSpacing: 1.0,
            color: _navy,
            lineSpacing: 2.5,
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Container(width: 65, height: 0.8, color: _gold),
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(horizontal: 8),
              child: pw.Container(
                width: 5,
                height: 5,
                decoration: const pw.BoxDecoration(
                  color: _gold,
                  shape: pw.BoxShape.circle,
                ),
              ),
            ),
            pw.Container(width: 65, height: 0.8, color: _gold),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildLettrineParagraph(String rawText, pw.TextStyle baseStyle) {
    final cleaned = _sanitize(rawText).trim();
    if (cleaned.isEmpty) return pw.SizedBox.shrink();

    final firstChar = cleaned[0];
    final rest = cleaned.substring(1);

    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 12),
      child: pw.RichText(
        textAlign: pw.TextAlign.justify,
        text: pw.TextSpan(
          children: [
            pw.TextSpan(
              text: firstChar,
              style: pw.TextStyle(
                font: _tinosBold,
                fontSize: 22,
                color: _gold,
              ),
            ),
            ..._parseSpans(rest, baseStyle),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildSousTitre(String texte) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 14, bottom: 7),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            _sanitize(texte),
            style: pw.TextStyle(
              font: _tinosBold,
              fontSize: 13.2,
              color: _navy,
              letterSpacing: 0.3,
            ),
          ),
          pw.SizedBox(height: 3),
          pw.Container(
            width: 34,
            height: 1.5,
            color: _gold,
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildCallout({
    required String label,
    required String texte,
    required PdfColor accentColor,
    required PdfColor bgColor,
    required pw.TextStyle textStyle,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 8),
      padding: const pw.EdgeInsets.fromLTRB(12, 9, 11, 9),
      decoration: pw.BoxDecoration(
        color: bgColor,
        border: pw.Border(
          left: pw.BorderSide(color: accentColor, width: 2.6),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              font: _tinosBold,
              fontSize: 8.5,
              letterSpacing: 1.0,
              color: accentColor,
            ),
          ),
          pw.SizedBox(height: 4),
          _buildRichText(texte, textStyle, textAlign: pw.TextAlign.left),
        ],
      ),
    );
  }

  static pw.Widget _buildTableau(BlocTableau bloc) {
    final int colCount = bloc.entetes.isNotEmpty
        ? bloc.entetes.length
        : (bloc.lignes.isNotEmpty ? bloc.lignes.first.length : 0);

    if (colCount == 0) return pw.SizedBox.shrink();

    final Map<int, pw.TableColumnWidth> columnWidths = {};
    if (colCount == 2) {
      columnWidths[0] = const pw.FlexColumnWidth(1.05);
      columnWidths[1] = const pw.FlexColumnWidth(1.95);
    } else if (colCount == 3) {
      columnWidths[0] = const pw.FlexColumnWidth(1.0);
      columnWidths[1] = const pw.FlexColumnWidth(1.55);
      columnWidths[2] = const pw.FlexColumnWidth(1.45);
    } else {
      for (int i = 0; i < colCount; i++) {
        columnWidths[i] = const pw.FlexColumnWidth(1.0);
      }
    }

    final double fontSize = colCount >= 5 ? 8.8 : (colCount >= 4 ? 9.4 : 9.8);
    final double padH = colCount >= 5 ? 5.0 : 7.0;
    final double padV = 6.5;

    final rows = <pw.TableRow>[];

    if (bloc.entetes.isNotEmpty) {
      rows.add(
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(
            color: _cardCream,
            border: pw.Border(
              top: pw.BorderSide(color: _navy, width: 1.0),
              bottom: pw.BorderSide(color: _gold, width: 1.0),
            ),
          ),
          children: bloc.entetes.map((h) {
            return pw.Padding(
              padding: pw.EdgeInsets.symmetric(horizontal: padH, vertical: 7),
              child: pw.Text(
                _sanitize(h.toUpperCase()),
                style: pw.TextStyle(
                  font: _tinosBold,
                  fontSize: fontSize - 0.5,
                  letterSpacing: 0.4,
                  color: _navy,
                ),
              ),
            );
          }).toList(),
        ),
      );
    }

    for (int r = 0; r < bloc.lignes.length; r++) {
      final row = bloc.lignes[r];
      final bool isLast = r == bloc.lignes.length - 1;
      rows.add(
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: r.isOdd ? _rowAlt : null,
            border: pw.Border(
              bottom: pw.BorderSide(
                color: isLast ? _navy : _borderSand,
                width: isLast ? 1.0 : 0.5,
              ),
            ),
          ),
          children: List.generate(colCount, (c) {
            final cell = c < row.length ? row[c] : '';
            final isFirstCol = c == 0;
            return pw.Padding(
              padding: pw.EdgeInsets.symmetric(horizontal: padH, vertical: padV),
              child: _buildRichText(
                cell,
                pw.TextStyle(
                  font: isFirstCol ? _tinosBold : _tinosRegular,
                  fontSize: fontSize,
                  color: isFirstCol ? _navy : _ink,
                  lineSpacing: 2.0,
                ),
                textAlign: pw.TextAlign.left,
              ),
            );
          }),
        ),
      );
    }

    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 10),
      child: pw.Table(
        columnWidths: columnWidths,
        defaultVerticalAlignment: pw.TableCellVerticalAlignment.top,
        children: rows,
      ),
    );
  }

  static pw.Widget _buildSchemaNote(String schemaId) {
    const labels = {
      'frise_temps': 'Frise chronologique interactive des temps de l’indicatif',
      'arbre_participe_passe': 'Arbre de décision interactif : Accord du participe passé',
      'carte_classes_mots': 'Carte mentale des 10 classes grammaticales',
      'schema_phrase_complexe': 'Schéma de structure de la phrase complexe',
      'roue_circonstancielles': 'Roue interactive des subordonnées circonstancielles',
      'schema_fonctions': 'Schéma d’analyse syntaxique des fonctions',
      'cartes_figures_style': 'Cartes interactives des figures de style',
      'discours_direct_indirect': 'Tableau interactif de transposition au discours indirect',
      'schema_narratif': 'Courbe interactive du schéma narratif (5 étapes)',
      'schema_actanciel': 'Diagramme du schéma actanciel (6 pôles)',
      'schema_une_journal': 'Maquette interactive de la Une d’un journal',
      'schema_theatre': 'Architecture dramatique d’une pièce de théâtre',
      'schema_voix_passive': 'Mécanisme interactif Voix active / Voix passive',
      'schema_argumentation': 'Architecture interactive du texte argumentatif et de la dissertation',
    };
    final titre = labels[schemaId] ?? 'Schéma interactif du cours';

    return pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 8),
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: pw.BoxDecoration(
        color: _cardCream,
        border: pw.Border.all(color: _borderSand, width: 0.7),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Text(
        'Schéma interactif disponible dans l’application Rhétorique : $titre.',
        style: pw.TextStyle(
          font: _tinosItalic,
          fontSize: 9.5,
          color: _navy,
        ),
      ),
    );
  }

  static pw.Widget _buildRichText(
    String rawText,
    pw.TextStyle baseStyle, {
    pw.TextAlign textAlign = pw.TextAlign.justify,
  }) {
    final cleaned = _sanitize(rawText);
    return pw.RichText(
      textAlign: textAlign,
      text: pw.TextSpan(children: _parseSpans(cleaned, baseStyle)),
    );
  }

  static List<pw.InlineSpan> _parseSpans(String text, pw.TextStyle baseStyle) {
    final spans = <pw.InlineSpan>[];
    final regex = RegExp(r'(\*\*[^*]+\*\*|\*[^*]+\*)');
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(pw.TextSpan(text: text.substring(lastEnd, match.start), style: baseStyle));
      }

      final token = match.group(0)!;
      if (token.startsWith('**') && token.endsWith('**')) {
        spans.add(
          pw.TextSpan(
            text: token.substring(2, token.length - 2),
            style: baseStyle.copyWith(
              font: baseStyle.fontStyle == pw.FontStyle.italic ? _tinosBoldItalic : _tinosBold,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
        );
      } else if (token.startsWith('*') && token.endsWith('*')) {
        spans.add(
          pw.TextSpan(
            text: token.substring(1, token.length - 1),
            style: baseStyle.copyWith(
              font: baseStyle.fontWeight == pw.FontWeight.bold ? _tinosBoldItalic : _tinosItalic,
              fontStyle: pw.FontStyle.italic,
            ),
          ),
        );
      }
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(pw.TextSpan(text: text.substring(lastEnd), style: baseStyle));
    }
    return spans;
  }

  /// Exporte le sujet et le corrigé d'un Examen blanc en PDF (style Parchemin).
  static Future<void> exportExamenToPdf(ExamenResult result) async {
    await _ensureFontsLoaded();

    final doc = pw.Document(
      title: result.config.titre,
      author: 'BADRI Chakib — Professeur de français',
      creator: 'Rhétorique — L’art de Molière',
    );

    final baseStyle = pw.TextStyle(font: _tinosRegular, fontSize: 10.5, color: _ink, lineSpacing: 3);
    final boldStyle = pw.TextStyle(font: _tinosBold, fontSize: 10.5, color: _navy);
    final italicStyle = pw.TextStyle(font: _tinosItalic, fontSize: 10, color: _ink);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(40, 44, 40, 44),
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(40, 44, 40, 44),
          buildBackground: (_) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Container(color: _bgParchment),
          ),
        ),
        header: (ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 8),
          margin: const pw.EdgeInsets.only(bottom: 12),
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: _borderSand, width: 0.8)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Rhétorique — Examen blanc',
                style: pw.TextStyle(font: _tinosBold, fontSize: 10, color: _gold),
              ),
              pw.Text(
                _nom != null ? _sanitize('${result.config.niveauLibelle}  •  $_nom') : result.config.niveauLibelle,
                style: pw.TextStyle(font: _tinosItalic, fontSize: 9.5, color: _navy),
              ),
            ],
          ),
        ),
        footer: (ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: const pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: _borderSand, width: 0.8)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '© BADRI Chakib — Professeur de français',
                style: pw.TextStyle(font: _tinosItalic, fontSize: 8.5, color: _navy),
              ),
              pw.Text(
                'Page ${ctx.pageNumber} / ${ctx.pagesCount}',
                style: pw.TextStyle(font: _tinosBold, fontSize: 8.5, color: _gold),
              ),
            ],
          ),
        ),
        build: (ctx) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: _cardCream,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: _gold, width: 1.2),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  _sanitize(result.config.titre),
                  style: pw.TextStyle(font: _tinosBold, fontSize: 16, color: _navy),
                ),
                if (_nom != null) ...[pw.SizedBox(height: 4), _ligneEleve()],
                pw.SizedBox(height: 6),
                pw.Text(
                  'Note obtenue : ${result.noteSur20.toStringAsFixed(1)} / 20  (${result.mention})  —  ${result.scoreBrut} / ${result.totalQuestions} bonnes réponses',
                  style: pw.TextStyle(font: _tinosBold, fontSize: 11.5, color: _gold),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'I. SUJET ET CORRIGÉ DÉTAILLÉ',
            style: pw.TextStyle(font: _tinosBold, fontSize: 12.5, color: _navy),
          ),
          pw.SizedBox(height: 8),
          ...result.details.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final d = entry.value;
            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 9),
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: d.estCorrect ? _tintNavy : _tintBordeaux,
                borderRadius: pw.BorderRadius.circular(6),
                border: pw.Border.all(color: _borderSand, width: 0.7),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '$idx. ${_sanitize(d.item.question.enonce)}',
                    style: boldStyle,
                  ),
                  pw.SizedBox(height: 4),
                  if (!d.estCorrect)
                    pw.Text(
                      'Votre réponse : ${_sanitize(d.reponseEleveAffichee)}',
                      style: pw.TextStyle(font: _tinosItalic, fontSize: 9.8, color: _errorBordeaux),
                    ),
                  pw.Text(
                    'Bonne réponse : ${_sanitize(d.bonneReponseAffichee)}',
                    style: pw.TextStyle(font: _tinosBold, fontSize: 9.8, color: _navy),
                  ),
                  if (d.item.question.explication.isNotEmpty) ...[
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Explication : ${_sanitize(d.item.question.explication)}',
                      style: baseStyle,
                    ),
                  ],
                ],
              ),
            );
          }),
          if (result.config.includeProductionEcrite && result.config.sujetProductionEcrite != null) ...[
            pw.SizedBox(height: 12),
            pw.Text(
              'II. SUJET DE PRODUCTION ÉCRITE',
              style: pw.TextStyle(font: _tinosBold, fontSize: 12.5, color: _navy),
            ),
            pw.SizedBox(height: 6),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: _tintGold,
                borderRadius: pw.BorderRadius.circular(6),
                border: pw.Border.all(color: _gold, width: 0.9),
              ),
              child: pw.Text(
                _sanitize(result.config.sujetProductionEcrite!),
                style: italicStyle,
              ),
            ),
          ],
        ],
      ),
    );

    final bytes = await doc.save();
    await PartagePdfService.partager(
      bytes: bytes,
      filename: '${_slugify(result.config.titre)}.pdf',
    );
  }

  /// Exporte une leçon complète : cours + exercices + corrigé en fin (optionnel).
  static Future<void> exportLeconCompleteToPdf(
    Lecon lecon, {
    String? notesPersonnelles,
    bool includeExercices = true,
    bool includeCorrige = true,
  }) async {
    await _ensureFontsLoaded();
    final doc = pw.Document(
      title: lecon.titre,
      author: 'BADRI Chakib — Professeur de français',
      creator: 'Rhétorique — L’art de Molière',
    );
    final baseBodyStyle = pw.TextStyle(font: _tinosRegular, fontSize: 11, color: _ink, lineSpacing: 3.2);

    doc.addPage(
      pw.MultiPage(
        pageTheme: _parcheminPageTheme(),
        header: (ctx) => _buildRunningHeader(lecon, ctx),
        footer: (ctx) => _buildRunningFooter(ctx),
        build: (ctx) {
          final widgets = <pw.Widget>[
            _buildTitleBanner(lecon),
            pw.SizedBox(height: 12),
            ..._buildLeconContentWidgets(lecon, baseBodyStyle, notesPersonnelles),
          ];
          if (includeExercices && lecon.exercices.isNotEmpty) {
            widgets.add(pw.SizedBox(height: 14));
            widgets.addAll(_buildExercicesWidgets(lecon.exercices, includeCorrige: false));
            if (includeCorrige) {
              widgets.add(pw.NewPage());
              widgets.addAll(_buildCorrigesWidgets(lecon.exercices));
            }
          }
          return widgets;
        },
      ),
    );

    final bytes = await doc.save();
    await PartagePdfService.partager(bytes: bytes, filename: '${_slugify(lecon.titre)}_complet.pdf');
  }

  /// Exporte une fiche d'exercices vierge (sans corrigé) prête à imprimer pour la classe.
  static Future<void> exportFicheExercicesViergeToPdf(Lecon lecon) async {
    await _ensureFontsLoaded();
    final doc = pw.Document(
      title: 'Fiche d’exercices — ${lecon.titre}',
      author: 'BADRI Chakib — Professeur de français',
      creator: 'Rhétorique — L’art de Molière',
    );

    doc.addPage(
      pw.MultiPage(
        pageTheme: _parcheminPageTheme(),
        header: (ctx) => _buildRunningHeader(lecon, ctx),
        footer: (ctx) => _buildRunningFooter(ctx),
        build: (ctx) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: _cardCream,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: _gold, width: 1.1),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('FICHE D’EXERCICES — ${lecon.niveau.toUpperCase()}', style: pw.TextStyle(font: _tinosBold, fontSize: 10, color: _gold)),
                pw.SizedBox(height: 4),
                pw.Text(_sanitize(lecon.titre), style: pw.TextStyle(font: _tinosBold, fontSize: 16, color: _navy)),
                pw.SizedBox(height: 8),
                pw.Text(_nom != null ? _sanitize('Nom & Prénom : $_nom      Classe : __________   Date : ____________') : 'Nom & Prénom : _______________________________   Classe : __________   Date : ____________', style: pw.TextStyle(font: _tinosRegular, fontSize: 10, color: _ink)),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          ..._buildExercicesWidgets(lecon.exercices, includeCorrige: false),
        ],
      ),
    );

    final bytes = await doc.save();
    await PartagePdfService.partager(bytes: bytes, filename: '${_slugify(lecon.titre)}_fiche_vierge.pdf');
  }

  /// Exporte le Cahier complet d'un niveau (page de garde, sommaire, leçons choisies, exercices, corrigés)
  /// avec mise à jour asynchrone de la progression pour ne pas bloquer l'interface.
  static Future<void> exportCahierNiveauToPdf({
    required Niveau niveau,
    required List<Lecon> selectedLecons,
    bool includeExercices = true,
    bool includeCorrige = true,
    void Function(double progress, String status)? onProgress,
  }) async {
    await _ensureFontsLoaded();
    final doc = pw.Document(
      title: 'Cahier Rhétorique — ${niveau.nom}',
      author: 'BADRI Chakib — Professeur de français',
      creator: 'Rhétorique — L’art de Molière',
    );
    final baseBodyStyle = pw.TextStyle(font: _tinosRegular, fontSize: 10.6, color: _ink, lineSpacing: 3.0);

    // 1. Page de garde
    doc.addPage(
      pw.Page(
        pageTheme: _parcheminPageTheme(),
        build: (ctx) => pw.Center(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(28),
            decoration: pw.BoxDecoration(
              color: _cardCream,
              borderRadius: pw.BorderRadius.circular(12),
              border: pw.Border.all(color: _gold, width: 1.8),
            ),
            child: pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.Text('Rhétorique', style: pw.TextStyle(font: _pinyonScript, fontSize: 52, color: _navy)),
                pw.SizedBox(height: 6),
                pw.Text('« L’art de Molière »', style: pw.TextStyle(font: _tinosItalic, fontSize: 16, color: _gold)),
                pw.SizedBox(height: 20),
                pw.Text('CAHIER COMPLET DE COURS & EXERCICES', style: pw.TextStyle(font: _tinosBold, fontSize: 12, color: _gold)),
                pw.SizedBox(height: 8),
                pw.Text(_sanitize(niveau.nom), style: pw.TextStyle(font: _tinosBold, fontSize: 22, color: _navy)),
                pw.SizedBox(height: 6),
                pw.Text('${selectedLecons.length} leçons sélectionnées', style: pw.TextStyle(font: _tinosRegular, fontSize: 12, color: _ink)),
                pw.SizedBox(height: 24),
                pw.Text('BADRI Chakib — Professeur de français', style: pw.TextStyle(font: _tinosBold, fontSize: 12, color: _navy)),
              ],
            ),
          ),
        ),
      ),
    );

    // 2. Sommaire
    doc.addPage(
      pw.MultiPage(
        pageTheme: _parcheminPageTheme(),
        footer: (ctx) => _buildRunningFooter(ctx),
        build: (ctx) => [
          pw.Text('SOMMAIRE — ${niveau.nom.toUpperCase()}', style: pw.TextStyle(font: _tinosBold, fontSize: 15, color: _navy)),
          pw.SizedBox(height: 10),
          ...selectedLecons.asMap().entries.map((e) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 5),
                child: pw.Row(
                  children: [
                    pw.Text('${e.key + 1}. ', style: pw.TextStyle(font: _tinosBold, fontSize: 10.5, color: _gold)),
                    pw.Expanded(child: pw.Text(_sanitize(e.value.titre), style: pw.TextStyle(font: _tinosRegular, fontSize: 10.5, color: _ink))),
                    pw.Text(e.value.competenceLibelle, style: pw.TextStyle(font: _tinosItalic, fontSize: 9.5, color: _navy)),
                  ],
                ),
              )),
        ],
      ),
    );

    // 3. Leçons une par une avec yield pour la barre de progression
    for (int i = 0; i < selectedLecons.length; i++) {
      final lecon = selectedLecons[i];
      onProgress?.call(0.1 + 0.75 * ((i + 1) / selectedLecons.length), 'Mise en page (${i + 1}/${selectedLecons.length}) : ${lecon.titre}');
      await Future<void>.delayed(Duration.zero);

      doc.addPage(
        pw.MultiPage(
          pageTheme: _parcheminPageTheme(),
          header: (ctx) => _buildRunningHeader(lecon, ctx),
          footer: (ctx) => _buildRunningFooter(ctx),
          build: (ctx) {
            final widgets = <pw.Widget>[
              _buildTitleBanner(lecon),
              pw.SizedBox(height: 10),
              ..._buildLeconContentWidgets(lecon, baseBodyStyle, null),
            ];
            if (includeExercices && lecon.exercices.isNotEmpty) {
              widgets.add(pw.SizedBox(height: 12));
              widgets.addAll(_buildExercicesWidgets(lecon.exercices, includeCorrige: false));
              if (includeCorrige) {
                widgets.add(pw.SizedBox(height: 10));
                widgets.addAll(_buildCorrigesWidgets(lecon.exercices));
              }
            }
            return widgets;
          },
        ),
      );
    }

    onProgress?.call(0.92, 'Finalisation du fichier PDF…');
    await Future<void>.delayed(Duration.zero);
    final bytes = await doc.save();
    onProgress?.call(1.0, 'Prêt !');
    await PartagePdfService.partager(bytes: bytes, filename: 'rhetorique_cahier_${niveau.code}.pdf');
  }

  /// Exporte des séries d'exercices générées (une série par page minimum),
  /// avec en option le corrigé de toutes les séries à la fin du document.
  static Future<void> exportSeriesExercicesToPdf({
    required List<Lecon> series,
    required String titre,
    bool includeCorrige = true,
    void Function(double progress, String message)? onProgress,
  }) async {
    final bytes = await buildSeriesExercicesPdf(
      series: series,
      titre: titre,
      includeCorrige: includeCorrige,
      onProgress: onProgress,
    );
    onProgress?.call(1.0, 'Prêt !');
    await PartagePdfService.partager(bytes: bytes, filename: '${_slugify(titre)}.pdf');
  }

  static Future<Uint8List> buildSeriesExercicesPdf({
    required List<Lecon> series,
    required String titre,
    bool includeCorrige = true,
    void Function(double progress, String message)? onProgress,
  }) async {
    await _ensureFontsLoaded();
    final doc = pw.Document(
      title: titre,
      author: 'BADRI Chakib — Professeur de français',
      creator: 'Rhétorique — L’art de Molière',
    );

    for (int i = 0; i < series.length; i++) {
      final serie = series[i];
      if (i % 5 == 0) {
        onProgress?.call(0.05 + 0.6 * (i / series.length), 'Mise en page des séries (${i + 1}/${series.length})…');
        await Future<void>.delayed(Duration.zero);
      }
      doc.addPage(
        pw.MultiPage(
          pageTheme: _parcheminPageTheme(),
          header: (ctx) => _buildRunningHeader(serie, ctx),
          footer: (ctx) => _buildRunningFooter(ctx),
          build: (ctx) => [
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: _cardCream,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: _gold, width: 1.1),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(_sanitize('SÉRIE D’EXERCICES — ${serie.niveau.toUpperCase()}'), style: pw.TextStyle(font: _tinosBold, fontSize: 9.5, color: _gold)),
                  pw.SizedBox(height: 3),
                  pw.Text(_sanitize(serie.titre), style: pw.TextStyle(font: _tinosBold, fontSize: 16, color: _navy)),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    _sanitize(_nom != null
                        ? 'Nom & Prénom : $_nom      Classe : __________   Date : ____________   Note : ____ / 20'
                        : 'Nom & Prénom : ________________________   Classe : ________   Date : __________   Note : ____ / 20'),
                    style: pw.TextStyle(font: _tinosRegular, fontSize: 9.5, color: _ink),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
            ..._buildSerieExercicesWidgets(serie),
          ],
        ),
      );
    }

    if (includeCorrige) {
      onProgress?.call(0.68, 'Rédaction des corrigés…');
      await Future<void>.delayed(Duration.zero);
      doc.addPage(
        pw.MultiPage(
          pageTheme: _parcheminPageTheme(),
          header: (ctx) => _buildRunningHeader(series.first, ctx),
          footer: (ctx) => _buildRunningFooter(ctx),
          build: (ctx) {
            final widgets = <pw.Widget>[
              pw.Text('CORRIGÉS', style: pw.TextStyle(font: _tinosBold, fontSize: 15, color: _navy)),
              pw.SizedBox(height: 8),
            ];
            for (final serie in series) {
              widgets.add(pw.Container(
                margin: const pw.EdgeInsets.only(top: 6, bottom: 4),
                padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                color: _tintGold,
                child: pw.Text(_sanitize(serie.titre), style: pw.TextStyle(font: _tinosBold, fontSize: 11, color: _navy)),
              ));
              widgets.addAll(_buildSerieCorrigeWidgets(serie));
            }
            return widgets;
          },
        ),
      );
    }

    onProgress?.call(0.75, 'Création du fichier PDF (cela peut prendre un moment)…');
    await Future<void>.delayed(Duration.zero);
    return doc.save();
  }

  /// Ordre « mélangé » mais stable d'une liste (même série → même PDF).
  static List<int> _ordreMelange(int n, String graine) {
    final idx = List<int>.generate(n, (i) => i);
    idx.shuffle(math.Random(graine.hashCode));
    return idx;
  }

  static String _texteReponse(Question q) {
    if (q.reponse is int && q.options != null) {
      final i = q.reponse as int;
      if (i >= 0 && i < q.options!.length) return q.options![i];
    }
    if (q.reponse is bool) return (q.reponse as bool) ? 'Vrai' : 'Faux';
    if (q.reponse is List) return (q.reponse as List).join(' / ');
    return q.reponse?.toString() ?? '';
  }

  static List<pw.Widget> _buildSerieExercicesWidgets(Lecon serie) {
    final petit = pw.TextStyle(font: _tinosRegular, fontSize: 10, color: _ink);
    final widgets = <pw.Widget>[];
    for (int e = 0; e < serie.exercices.length; e++) {
      final ex = serie.exercices[e];
      widgets.add(pw.Padding(
        padding: const pw.EdgeInsets.only(top: 4),
        child: pw.Text(_sanitize(ex.titre), style: pw.TextStyle(font: _tinosBold, fontSize: 11, color: _gold)),
      ));
      widgets.add(pw.Text(_sanitize(ex.consigne), style: pw.TextStyle(font: _tinosItalic, fontSize: 9.5, color: _ink)));
      widgets.add(pw.SizedBox(height: 3));
      for (int qIdx = 0; qIdx < ex.questions.length; qIdx++) {
        final q = ex.questions[qIdx];
        final num = ex.questions.length > 1 ? '${qIdx + 1}. ' : '';
        switch (ex.type) {
          case 'association':
            final paires = q.paires ?? const [];
            final ordre = _ordreMelange(paires.length, '${ex.id}/$qIdx');
            if (q.enonce.trim().isNotEmpty) widgets.add(pw.Text('$num${_sanitize(q.enonce)}', style: petit));
            widgets.add(pw.Padding(
              padding: const pw.EdgeInsets.only(left: 10, top: 2, bottom: 4),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < paires.length; i++)
                          pw.Padding(
                            padding: const pw.EdgeInsets.only(bottom: 2),
                            child: pw.Text('${i + 1}. ${_sanitize(paires[i].gauche)}', style: petit),
                          ),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < ordre.length; i++)
                          pw.Padding(
                            padding: const pw.EdgeInsets.only(bottom: 2),
                            child: pw.Text('${String.fromCharCode(97 + i)}. ${_sanitize(paires[ordre[i]].droite)}', style: petit),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ));
            widgets.add(pw.Padding(
              padding: const pw.EdgeInsets.only(left: 10, bottom: 4),
              child: pw.Text(
                List.generate(paires.length, (i) => '${i + 1} → ___').join('    '),
                style: pw.TextStyle(font: _tinosRegular, fontSize: 9.5, color: _navy),
              ),
            ));
            break;
          case 'remise_en_ordre':
            final elements = q.elements ?? const [];
            widgets.add(pw.Text('$num${_sanitize(q.enonce)}', style: petit));
            for (int i = 0; i < elements.length; i++) {
              widgets.add(pw.Padding(
                padding: const pw.EdgeInsets.only(left: 12, top: 1),
                child: pw.Text('${String.fromCharCode(97 + i)}. ${_sanitize(elements[i])}', style: petit),
              ));
            }
            widgets.add(pw.Padding(
              padding: const pw.EdgeInsets.only(left: 12, top: 2, bottom: 4),
              child: pw.Text('Ordre : ______________________', style: pw.TextStyle(font: _tinosRegular, fontSize: 9.5, color: _navy)),
            ));
            break;
          case 'vrai_faux':
            widgets.add(pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Text('$num${_sanitize(q.enonce)}   [ ] Vrai   [ ] Faux', style: petit),
            ));
            break;
          case 'qcm':
            widgets.add(pw.Text('$num${_sanitize(q.enonce)}', style: petit));
            widgets.add(pw.Padding(
              padding: const pw.EdgeInsets.only(left: 12, top: 1, bottom: 3),
              child: pw.Text(
                (q.options ?? const []).map((o) => '[ ] ${_sanitize(o)}').join('     '),
                style: pw.TextStyle(font: _tinosRegular, fontSize: 9.5, color: _navy),
              ),
            ));
            break;
          default:
            final enonce = _sanitize(q.enonce);
            final aUnBlanc = enonce.contains('___') || enonce.contains('…');
            widgets.add(pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Text(aUnBlanc ? '$num$enonce' : '$num$enonce\n    → ____________________________________________', style: petit),
            ));
        }
      }
      widgets.add(pw.SizedBox(height: 6));
    }
    return widgets;
  }

  static List<pw.Widget> _buildSerieCorrigeWidgets(Lecon serie) {
    final style = pw.TextStyle(font: _tinosRegular, fontSize: 9, color: _ink);
    final widgets = <pw.Widget>[];
    for (final ex in serie.exercices) {
      final lignes = <String>[];
      for (int qIdx = 0; qIdx < ex.questions.length; qIdx++) {
        final q = ex.questions[qIdx];
        final num = ex.questions.length > 1 ? '${qIdx + 1}. ' : '';
        if (ex.type == 'association') {
          final paires = q.paires ?? const [];
          final ordre = _ordreMelange(paires.length, '${ex.id}/$qIdx');
          lignes.add(num +
              List.generate(paires.length, (i) => '${i + 1} → ${String.fromCharCode(97 + ordre.indexOf(i))}').join(', '));
        } else if (ex.type == 'remise_en_ordre') {
          final elements = q.elements ?? const [];
          final attendu = (q.reponse is List) ? (q.reponse as List).map((e) => e.toString()).toList() : <String>[];
          lignes.add(num +
              attendu.map((a) {
                final i = elements.indexOf(a);
                return i >= 0 ? String.fromCharCode(97 + i) : a;
              }).join(' – '));
        } else {
          lignes.add('$num${_texteReponse(q)}');
        }
      }
      widgets.add(pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 3),
        child: pw.RichText(
          text: pw.TextSpan(children: [
            pw.TextSpan(text: '${_sanitize(ex.titre)} : ', style: pw.TextStyle(font: _tinosBold, fontSize: 9, color: _gold)),
            pw.TextSpan(text: _sanitize(lignes.join('   ')), style: style),
          ]),
        ),
      ));
    }
    return widgets;
  }

  /// Exporte le Bilan complet de l'élève (statistiques par compétence + carnet d'erreurs).
  static Future<void> exportBilanEleveToPdf({
    required StatsSnapshot stats,
    required List<ErreurItem> erreurs,
  }) async {
    await _ensureFontsLoaded();
    final doc = pw.Document(
      title: 'Bilan de progression — Rhétorique',
      author: 'BADRI Chakib — Professeur de français',
      creator: 'Rhétorique — L’art de Molière',
    );

    doc.addPage(
      pw.MultiPage(
        pageTheme: _parcheminPageTheme(),
        footer: (ctx) => _buildRunningFooter(ctx),
        build: (ctx) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: _cardCream,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: _gold, width: 1.3),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('BILAN DE PROGRESSION DE L’ÉLÈVE', style: pw.TextStyle(font: _tinosBold, fontSize: 15, color: _navy)),
                if (_nom != null) ...[pw.SizedBox(height: 4), _ligneEleve()],
                pw.SizedBox(height: 6),
                pw.Text(
                  'Réussite globale : ${stats.moyenneGlobalePct.toInt()} %  •  Leçons validées : ${stats.totalLeconsValidees}/${stats.totalLecons}  •  Série : ${stats.streakActuel} jours',
                  style: pw.TextStyle(font: _tinosBold, fontSize: 10.5, color: _gold),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Text('I. RÉSULTATS PAR COMPÉTENCE', style: pw.TextStyle(font: _tinosBold, fontSize: 12.5, color: _navy)),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: const ['Compétence', 'Score', 'Réussite'],
            data: stats.parCompetence
                .map((c) => [c.libelle, '${c.score} / ${c.total}', '${c.pourcentage.toInt()} %'])
                .toList(),
            headerStyle: pw.TextStyle(font: _tinosBold, fontSize: 10, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: _navy),
            cellStyle: pw.TextStyle(font: _tinosRegular, fontSize: 10, color: _ink),
            oddRowDecoration: const pw.BoxDecoration(color: _rowAlt),
          ),
          if (erreurs.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text('II. CARNET D’ERREURS À RETRAVAILLER (${erreurs.length})', style: pw.TextStyle(font: _tinosBold, fontSize: 12.5, color: _navy)),
            pw.SizedBox(height: 6),
            ...erreurs.take(20).map((e) => pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 7),
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    color: _tintBordeaux,
                    borderRadius: pw.BorderRadius.circular(5),
                    border: pw.Border.all(color: _borderSand, width: 0.6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(_sanitize('${e.leconTitre} — ${e.question.enonce}'), style: pw.TextStyle(font: _tinosBold, fontSize: 9.8, color: _navy)),
                      pw.Text(_sanitize('Bonne réponse : ${e.bonneReponse}'), style: pw.TextStyle(font: _tinosRegular, fontSize: 9.5, color: _ink)),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );

    final bytes = await doc.save();
    await PartagePdfService.partager(bytes: bytes, filename: 'rhetorique_bilan_eleve.pdf');
  }

  static pw.PageTheme _parcheminPageTheme() {
    final theme = pw.ThemeData.withFont(
      base: _tinosRegular!,
      bold: _tinosBold!,
      italic: _tinosItalic!,
      boldItalic: _tinosBoldItalic!,
    );
    return pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      theme: theme,
      margin: const pw.EdgeInsets.fromLTRB(44, 54, 44, 52),
      buildBackground: (context) => pw.FullPage(
        ignoreMargins: true,
        child: pw.Container(
          color: _bgParchment,
          padding: const pw.EdgeInsets.all(18),
          child: pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: _borderSand, width: 0.6),
            ),
          ),
        ),
      ),
    );
  }

  static List<pw.Widget> _buildLeconContentWidgets(
    Lecon lecon,
    pw.TextStyle baseBodyStyle,
    String? notesPersonnelles,
  ) {
    final widgets = <pw.Widget>[];
    for (int i = 0; i < lecon.contenu.length; i++) {
      final bloc = lecon.contenu[i];
      if (bloc is BlocParagraphe) {
        if (i == 0) {
          widgets.add(_buildLettrineParagraph(bloc.texte, baseBodyStyle));
        } else {
          widgets.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 10),
              child: _buildRichText(bloc.texte, baseBodyStyle),
            ),
          );
        }
      } else if (bloc is BlocSousTitre) {
        widgets.add(_buildSousTitre(bloc.texte));
      } else if (bloc is BlocExemple) {
        widgets.add(
          _buildCallout(
            label: 'EXEMPLES & ILLUSTRATIONS',
            texte: bloc.texte,
            accentColor: _gold,
            bgColor: _tintGold,
            textStyle: baseBodyStyle.copyWith(
              font: _tinosItalic,
              fontStyle: pw.FontStyle.italic,
              color: _navy,
              fontSize: 10.6,
            ),
          ),
        );
      } else if (bloc is BlocRetenir) {
        widgets.add(
          _buildCallout(
            label: 'À RETENIR',
            texte: bloc.texte,
            accentColor: _navy,
            bgColor: _tintNavy,
            textStyle: baseBodyStyle.copyWith(fontSize: 10.6),
          ),
        );
      } else if (bloc is BlocPiege) {
        widgets.add(
          _buildCallout(
            label: 'PIÈGES À ÉVITER',
            texte: bloc.texte,
            accentColor: _errorBordeaux,
            bgColor: _tintBordeaux,
            textStyle: baseBodyStyle.copyWith(fontSize: 10.6),
          ),
        );
      } else if (bloc is BlocTableau) {
        widgets.add(_buildTableau(bloc));
      } else if (bloc is BlocSchema) {
        widgets.add(
          _buildCallout(
            label: 'SCHÉMA INTERACTIF DANS L’APPLICATION',
            texte: 'Retrouvez le diagramme cliquable « ${bloc.id} » dans l’application Rhétorique.',
            accentColor: _gold,
            bgColor: _tintGold,
            textStyle: baseBodyStyle.copyWith(fontSize: 10, font: _tinosItalic),
          ),
        );
      }
    }
    if (notesPersonnelles != null && notesPersonnelles.trim().isNotEmpty) {
      widgets.add(pw.SizedBox(height: 10));
      widgets.add(
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: _tintGold,
            borderRadius: pw.BorderRadius.circular(6),
            border: pw.Border.all(color: _gold, width: 0.8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('MES NOTES PERSONNELLES', style: pw.TextStyle(font: _tinosBold, fontSize: 10, color: _gold)),
              pw.SizedBox(height: 4),
              pw.Text(_sanitize(notesPersonnelles), style: baseBodyStyle),
            ],
          ),
        ),
      );
    }
    return widgets;
  }

  static List<pw.Widget> _buildExercicesWidgets(List<Exercice> exercices, {required bool includeCorrige}) {
    final widgets = <pw.Widget>[
      pw.Text('EXERCICES D’APPLICATION', style: pw.TextStyle(font: _tinosBold, fontSize: 13, color: _navy)),
      pw.SizedBox(height: 8),
    ];
    for (int e = 0; e < exercices.length; e++) {
      final ex = exercices[e];
      widgets.add(pw.Text('Exercice ${e + 1} — ${_sanitize(ex.titre)}', style: pw.TextStyle(font: _tinosBold, fontSize: 11, color: _gold)));
      widgets.add(pw.Text(_sanitize(ex.consigne), style: pw.TextStyle(font: _tinosItalic, fontSize: 10, color: _ink)));
      widgets.add(pw.SizedBox(height: 4));
      for (int qIdx = 0; qIdx < ex.questions.length; qIdx++) {
        final q = ex.questions[qIdx];
        widgets.add(pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 4),
          child: pw.Text('${qIdx + 1}. ${_sanitize(q.enonce)}', style: pw.TextStyle(font: _tinosRegular, fontSize: 10, color: _ink)),
        ));
        if (q.options != null && q.options!.isNotEmpty) {
          widgets.add(pw.Padding(
            padding: const pw.EdgeInsets.only(left: 12, bottom: 4),
            child: pw.Text(
              q.options!.map((o) => '[ ] ${_sanitize(o)}').join('   '),
              style: pw.TextStyle(font: _tinosRegular, fontSize: 9.5, color: _navy),
            ),
          ));
        }
      }
      widgets.add(pw.SizedBox(height: 8));
    }
    return widgets;
  }

  static List<pw.Widget> _buildCorrigesWidgets(List<Exercice> exercices) {
    final widgets = <pw.Widget>[
      pw.Text('CORRIGÉS DES EXERCICES', style: pw.TextStyle(font: _tinosBold, fontSize: 13, color: _navy)),
      pw.SizedBox(height: 8),
    ];
    for (int e = 0; e < exercices.length; e++) {
      final ex = exercices[e];
      widgets.add(pw.Text('Exercice ${e + 1} — ${_sanitize(ex.titre)}', style: pw.TextStyle(font: _tinosBold, fontSize: 10.5, color: _gold)));
      for (int qIdx = 0; qIdx < ex.questions.length; qIdx++) {
        final q = ex.questions[qIdx];
        String repStr = q.reponse?.toString() ?? '';
        if (q.reponse is int && q.options != null) {
          final idx = q.reponse as int;
          if (idx >= 0 && idx < q.options!.length) repStr = q.options![idx];
        } else if (q.reponse is bool) {
          repStr = (q.reponse as bool) ? 'Vrai' : 'Faux';
        }
        widgets.add(pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 3),
          child: pw.Text(
            '${qIdx + 1}. ${_sanitize(repStr)}${q.explication.isNotEmpty ? ' — ${_sanitize(q.explication)}' : ''}',
            style: pw.TextStyle(font: _tinosRegular, fontSize: 9.5, color: _ink),
          ),
        ));
      }
      widgets.add(pw.SizedBox(height: 6));
    }
    return widgets;
  }

  /// Remplace les caractères décoratifs/emojis non présents dans Tinos
  /// afin d'éviter tout carré manquant dans le PDF généré.
  static String _sanitize(String input) {
    return input
        .replaceAll('➔', '->')
        .replaceAll('→', '->')
        .replaceAll('↔', '<->')
        .replaceAll('✦', '•')
        .replaceAll('◆', '•')
        .replaceAll('❧', '•')
        .replaceAll('✿', '•')
        .replaceAll('■', '•')
        .replaceAll('❦', '*')
        .replaceAll('①', '1.')
        .replaceAll('②', '2.')
        .replaceAll('③', '3.')
        .replaceAll('④', '4.')
        .replaceAll('⑤', '5.')
        .replaceAll('💡', '')
        .replaceAll('✅', '[OK]')
        .replaceAll('❌', '[X]')
        .replaceAll('≠', '!=')
        .replaceAll('ᵉ', 'e')
        .replaceAll('ʳᵉ', 're')
        .replaceAll('ʳ', 'r');
  }

  static String _slugify(String input) {
    const withAccents = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿÀÁÂÃÄÅÇÈÉÊËÌÍÎÏÑÒÓÔÕÖÙÚÛÜÝ';
    const withoutAccents = 'aaaaaaceeeeiiiinooooouuuuyyAAAAAACEEEEIIIINOOOOOUUUUY';
    String s = input;
    for (int i = 0; i < withAccents.length; i++) {
      s = s.replaceAll(withAccents[i], withoutAccents[i]);
    }
    s = s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    s = s.replaceAll(RegExp(r'^_+|_+$'), '');
    return s.isEmpty ? 'lecon_rhetorique' : 'rhetorique_$s';
  }
}
