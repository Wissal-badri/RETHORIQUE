
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lecon.dart';
import '../services/pdf_export_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/lettrine_text.dart';
import '../widgets/ornament_divider.dart';
import '../widgets/rich_text_parser.dart';
import '../widgets/schemas/schema_dispatcher.dart';
import 'exercice_screen.dart';

class LeconScreen extends StatefulWidget {
  final Lecon lecon;

  const LeconScreen({super.key, required this.lecon});

  @override
  State<LeconScreen> createState() => _LeconScreenState();
}

class _LeconScreenState extends State<LeconScreen> {
  bool _isExportingPdf = false;

  Future<void> _exportPdf() async {
    if (_isExportingPdf) return;
    setState(() => _isExportingPdf = true);
    try {
      await PdfExportService.exportLeconToPdf(widget.lecon);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cours exporté en PDF avec succès.'),
            backgroundColor: AppColors.navy,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l’export PDF : $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExportingPdf = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lecon = widget.lecon;
    final storage = Provider.of<StorageService>(context);
    final double fontScale = storage.fontScale;

    final baseTextStyle = TextStyle(
      fontFamily: AppTheme.fontTinos,
      fontSize: 16.5 * fontScale,
      color: AppColors.ink,
      height: 1.6,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(lecon.categorieLibelle),
        actions: [
          // Exporter la leçon en PDF
          IconButton(
            icon: _isExportingPdf
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.goldLight,
                    ),
                  )
                : const Icon(Icons.picture_as_pdf_outlined, color: AppColors.goldLight),
            tooltip: 'Exporter en PDF',
            onPressed: _isExportingPdf ? null : _exportPdf,
          ),
          // Contrôleur de taille de police A- / A+
          IconButton(
            icon: const Text(
              'A−',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
            ),
            tooltip: 'Réduire le texte',
            onPressed: () => storage.decreaseFontSize(),
          ),
          IconButton(
            icon: const Text(
              'A+',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
            ),
            tooltip: 'Agrandir le texte',
            onPressed: () => storage.increaseFontSize(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
            // Badge catégorie et niveau
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    lecon.categorieLibelle.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.gold),
                  ),
                  child: Text(
                    lecon.niveau,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Grand Titre en petites capitales espacées
            Text(
              lecon.titre.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 22 * fontScale,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: AppColors.navy,
                height: 1.3,
              ),
            ),

            const OrnamentDivider(symbol: '❦', width: 160),
            const SizedBox(height: 12),

            // Blocs de contenu
            ...lecon.contenu.asMap().entries.map((entry) {
              final int index = entry.key;
              final BlocContenu bloc = entry.value;

              if (bloc is BlocParagraphe) {
                // Le tout premier paragraphe reçoit la lettrine dorée comme dans les livres anciens
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: LettrineText(
                      text: bloc.texte,
                      baseStyle: baseTextStyle,
                    ),
                  );
                } else {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: RichTextParser.buildRichText(
                      bloc.texte,
                      baseStyle: baseTextStyle,
                    ),
                  );
                }
              } else if (bloc is BlocSousTitre) {
                return _buildSousTitre(bloc.texte, fontScale);
              } else if (bloc is BlocExemple) {
                return _buildExempleCard(bloc.texte, fontScale);
              } else if (bloc is BlocRetenir) {
                return _buildRetenirCard(bloc.texte, fontScale);
              } else if (bloc is BlocPiege) {
                return _buildPiegeCard(bloc.texte, fontScale);
              } else if (bloc is BlocTableau) {
                return _buildTableau(bloc, fontScale);
              } else if (bloc is BlocSchema) {
                return SchemaDispatcher(schemaId: bloc.id);
              }

              return const SizedBox.shrink();
            }),

            const SizedBox(height: 24),
            const OrnamentDivider(symbol: '✦', width: 180),
            const SizedBox(height: 16),

            // Grand bouton élégant « Faire les exercices »
            if (lecon.exercices.isNotEmpty)
              ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExerciceScreen(
                      lecon: lecon,
                      exerciceIndex: 0,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: AppColors.gold, width: 1.5),
                ),
                elevation: 3,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mode_edit_outline, color: AppColors.gold, size: 20),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      'FAIRE LES EXERCICES (${lecon.exercices.length})',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 16 * fontScale,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Bouton secondaire élégant « Exporter le cours en PDF »
            OutlinedButton.icon(
              onPressed: _isExportingPdf ? null : _exportPdf,
              icon: _isExportingPdf
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.navy,
                      ),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined, color: AppColors.gold, size: 20),
              label: Text(
                _isExportingPdf ? 'GÉNÉRATION DU PDF...' : 'EXPORTER LE COURS EN PDF',
                style: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 14.5 * fontScale,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.9,
                  color: AppColors.navy,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surfaceElevated,
                side: const BorderSide(color: AppColors.gold, width: 1.2),
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExempleCard(String texte, double fontScale) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14.0),
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 14.0, 12.0),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.42),
        border: const Border(
          left: BorderSide(color: AppColors.gold, width: 3.0),
        ),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'EXEMPLES & ILLUSTRATIONS',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 6),
          RichTextParser.buildRichText(
            texte,
            baseStyle: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 15.5 * fontScale,
              fontStyle: FontStyle.italic,
              color: AppColors.navy,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSousTitre(String texte, double fontScale) {
    return Padding(
      padding: const EdgeInsets.only(top: 22.0, bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            texte,
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 18.5 * fontScale,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
              letterSpacing: 0.3,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: 36,
            height: 2,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetenirCard(String texte, double fontScale) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14.0),
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 14.0, 12.0),
      decoration: BoxDecoration(
        color: AppColors.navy.withValues(alpha: 0.035),
        border: const Border(
          left: BorderSide(color: AppColors.navy, width: 3.0),
        ),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'À RETENIR',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 6),
          RichTextParser.buildRichText(
            texte,
            baseStyle: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 15 * fontScale,
              color: AppColors.ink,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPiegeCard(String texte, double fontScale) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14.0),
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 14.0, 12.0),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.035),
        border: const Border(
          left: BorderSide(color: AppColors.error, width: 3.0),
        ),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PIÈGES À ÉVITER',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: 6),
          RichTextParser.buildRichText(
            texte,
            baseStyle: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 15 * fontScale,
              color: AppColors.ink,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableau(BlocTableau bloc, double fontScale) {
    final int colCount = bloc.entetes.isNotEmpty
        ? bloc.entetes.length
        : (bloc.lignes.isNotEmpty ? bloc.lignes.first.length : 0);

    if (colCount == 0) return const SizedBox.shrink();

    // Calcul de la densité moyenne des cellules pour savoir s'il faut passer en fiches sur mobile
    int totalChars = 0;
    int cellCount = 0;
    for (final row in bloc.lignes) {
      for (final cell in row) {
        totalChars += cell.length;
        cellCount++;
      }
    }
    final double avgCellLen = cellCount > 0 ? totalChars / cellCount : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 540;
        final bool useStackedCards = isNarrow && colCount >= 3 && avgCellLen > 18;

        if (useStackedCards) {
          return _buildTableauFiches(bloc, colCount, fontScale);
        }

        // Tableau épuré (2 colonnes, conjugaisons courtes, ou grand écran)
        final Map<int, TableColumnWidth> columnWidths = {};
        if (colCount == 2) {
          columnWidths[0] = const FlexColumnWidth(1.05);
          columnWidths[1] = const FlexColumnWidth(1.95);
        } else if (colCount == 3) {
          columnWidths[0] = const FlexColumnWidth(1.0);
          columnWidths[1] = const FlexColumnWidth(1.5);
          columnWidths[2] = const FlexColumnWidth(1.5);
        } else {
          for (int i = 0; i < colCount; i++) {
            columnWidths[i] = const FlexColumnWidth(1.0);
          }
        }

        final double cellPaddingH = colCount >= 5 ? 4.5 : (colCount >= 4 ? 7.0 : 10.0);
        final double cellPaddingV = colCount >= 5 ? 9.0 : 11.0;
        final double headerFontSize = (colCount >= 5 ? 11.0 : (colCount >= 4 ? 11.5 : 12.0)) * fontScale;
        final double bodyFontSize = (colCount >= 5 ? 11.5 : (colCount >= 4 ? 12.5 : 13.8)) * fontScale;

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 16.0),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.navy.withValues(alpha: 0.25), width: 1.2),
              bottom: BorderSide(color: AppColors.navy.withValues(alpha: 0.25), width: 1.2),
            ),
          ),
          child: Table(
            columnWidths: columnWidths,
            defaultVerticalAlignment: TableCellVerticalAlignment.top,
            border: TableBorder(
              horizontalInside: BorderSide(color: AppColors.border.withValues(alpha: 0.5), width: 0.7),
            ),
            children: [
              if (bloc.entetes.isNotEmpty)
                TableRow(
                  decoration: BoxDecoration(
                    color: AppColors.card.withValues(alpha: 0.45),
                    border: Border(
                      bottom: BorderSide(color: AppColors.gold.withValues(alpha: 0.7), width: 1.1),
                    ),
                  ),
                  children: bloc.entetes.map((h) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: cellPaddingH, vertical: 10),
                      child: Text(
                        h.toUpperCase(),
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                          fontSize: headerFontSize,
                          letterSpacing: 0.4,
                          height: 1.25,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ...bloc.lignes.asMap().entries.map((entry) {
                final int rowIndex = entry.key;
                final List<String> row = entry.value;

                return TableRow(
                  decoration: BoxDecoration(
                    color: rowIndex.isOdd ? AppColors.card.withValues(alpha: 0.22) : Colors.transparent,
                  ),
                  children: List.generate(colCount, (colIdx) {
                    final String cellText = colIdx < row.length ? row[colIdx] : '';
                    final bool isFirstCol = colIdx == 0;

                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: cellPaddingH, vertical: cellPaddingV),
                      child: RichTextParser.buildRichText(
                        cellText,
                        baseStyle: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: bodyFontSize,
                          fontWeight: isFirstCol ? FontWeight.bold : FontWeight.normal,
                          color: isFirstCol ? AppColors.navy : AppColors.ink,
                          height: 1.42,
                        ),
                      ),
                    );
                  }),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  /// Affichage mobile en fiches empilées pour les tableaux riches (3+ colonnes avec phrases) :
  /// aucune coupure de mot, aucun scroll horizontal, lecture fluide et aérée.
  Widget _buildTableauFiches(BlocTableau bloc, int colCount, double fontScale) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: bloc.lignes.map((row) {
          final String titreLigne = row.isNotEmpty ? row[0] : '';

          return Container(
            margin: const EdgeInsets.only(bottom: 10.0),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.75), width: 0.9),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre de la fiche (colonne 0)
                RichTextParser.buildRichText(
                  titreLigne,
                  baseStyle: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 15.5 * fontScale,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                    height: 1.35,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7.0),
                  child: Divider(
                    height: 1,
                    thickness: 0.8,
                    color: AppColors.gold.withValues(alpha: 0.45),
                  ),
                ),
                // Détails des colonnes suivantes
                ...List.generate(colCount - 1, (idx) {
                  final int colIdx = idx + 1;
                  final String label = colIdx < bloc.entetes.length ? bloc.entetes[colIdx] : '';
                  final String value = colIdx < row.length ? row[colIdx] : '';
                  if (value.trim().isEmpty) return const SizedBox.shrink();

                  return Padding(
                    padding: EdgeInsets.only(bottom: colIdx == colCount - 1 ? 0 : 7.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (label.isNotEmpty)
                          Text(
                            label.toUpperCase(),
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 10.5 * fontScale,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              color: AppColors.gold,
                            ),
                          ),
                        const SizedBox(height: 2),
                        RichTextParser.buildRichText(
                          value,
                          baseStyle: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 14.5 * fontScale,
                            color: AppColors.ink,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
