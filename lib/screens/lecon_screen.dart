import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lecon.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/lettrine_text.dart';
import '../widgets/ornament_divider.dart';
import '../widgets/rich_text_parser.dart';
import '../widgets/schemas/schema_dispatcher.dart';
import 'exercice_screen.dart';

class LeconScreen extends StatelessWidget {
  final Lecon lecon;

  const LeconScreen({super.key, required this.lecon});

  @override
  Widget build(BuildContext context) {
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
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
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
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildExempleCard(String texte, double fontScale) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.menu_book, size: 16, color: AppColors.gold),
              SizedBox(width: 6),
              Text(
                'EXEMPLES & ILLUSTRATIONS',
                style: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RichTextParser.buildRichText(
            texte,
            baseStyle: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 15.5 * fontScale,
              fontStyle: FontStyle.italic,
              color: AppColors.navy,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSousTitre(String texte, double fontScale) {
    return Padding(
      padding: const EdgeInsets.only(top: 14.0, bottom: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 4,
            height: 20 * fontScale,
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texte,
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 18 * fontScale,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
                letterSpacing: 0.4,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetenirCard(String texte, double fontScale) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.navy.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.navy.withValues(alpha: 0.25), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.auto_awesome, size: 16, color: AppColors.navy),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'À RETENIR — ESSENTIEL DU COURS',
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
      margin: const EdgeInsets.symmetric(vertical: 12.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.35), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.warning_amber_rounded, size: 17, color: AppColors.error),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'PIÈGES À ÉVITER & ASTUCES',
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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

    // Poids proportionnels intelligents pour que chaque colonne respire sans jamais scroller horizontalement
    final Map<int, TableColumnWidth> columnWidths = {};
    if (colCount == 2) {
      columnWidths[0] = const FlexColumnWidth(1.1);
      columnWidths[1] = const FlexColumnWidth(1.9);
    } else if (colCount == 3) {
      columnWidths[0] = const FlexColumnWidth(1.05);
      columnWidths[1] = const FlexColumnWidth(1.55);
      columnWidths[2] = const FlexColumnWidth(1.4);
    } else {
      for (int i = 0; i < colCount; i++) {
        columnWidths[i] = const FlexColumnWidth(1.0);
      }
    }

    final double cellPaddingH = colCount >= 5 ? 5.0 : (colCount >= 4 ? 7.0 : 10.0);
    final double cellPaddingV = colCount >= 5 ? 8.0 : 10.0;
    final double headerFontSize = (colCount >= 5 ? 11.5 : (colCount >= 4 ? 12.5 : 13.5)) * fontScale;
    final double bodyFontSize = (colCount >= 5 ? 11.5 : (colCount >= 4 ? 12.5 : 13.5)) * fontScale;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        columnWidths: columnWidths,
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder(
          horizontalInside: BorderSide(color: AppColors.border.withValues(alpha: 0.7), width: 0.9),
          verticalInside: BorderSide(color: AppColors.border.withValues(alpha: 0.55), width: 0.8),
        ),
        children: [
          if (bloc.entetes.isNotEmpty)
            TableRow(
              decoration: const BoxDecoration(
                color: AppColors.navy,
              ),
              children: bloc.entetes.map((h) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: cellPaddingH, vertical: 11),
                  child: Text(
                    h,
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: headerFontSize,
                      height: 1.3,
                    ),
                  ),
                );
              }).toList(),
            ),
          ...bloc.lignes.asMap().entries.map((entry) {
            final int rowIndex = entry.key;
            final List<String> row = entry.value;
            final bool isEven = rowIndex.isEven;

            return TableRow(
              decoration: BoxDecoration(
                color: isEven ? AppColors.surfaceElevated : AppColors.card.withValues(alpha: 0.45),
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
                      height: 1.4,
                    ),
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}
