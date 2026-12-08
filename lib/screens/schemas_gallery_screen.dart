import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';
import '../widgets/schemas/schema_dispatcher.dart';

class SchemasGalleryScreen extends StatefulWidget {
  const SchemasGalleryScreen({super.key});

  @override
  State<SchemasGalleryScreen> createState() => _SchemasGalleryScreenState();
}

class _SchemasGalleryScreenState extends State<SchemasGalleryScreen> {
  String _selectedFilter = 'all';

  static const _filters = [
    ('all', 'Tous (14)'),
    ('recit', 'Récit & Théâtre'),
    ('gram', 'Grammaire'),
    ('conj', 'Conjugaison & Orth.'),
    ('style', 'Style & Méthode'),
  ];

  static const _items = [
    ('schema_narratif', 'recit', '1ère AC • Tronc Commun • 1ère Bac'),
    ('schema_actanciel', 'recit', '1ère AC • Tronc Commun • 1ère Bac'),
    ('schema_une_journal', 'recit', '2ème AC — Médias & Presse'),
    ('schema_theatre', 'recit', '2ème AC • Tronc Commun • 1ère Bac'),
    ('carte_classes_mots', 'gram', '1ère AC • 2ème AC • 3ème AC'),
    ('schema_fonctions', 'gram', '1ère AC • 3ème AC • Tronc Commun'),
    ('schema_phrase_complexe', 'gram', '3ème AC • Tronc Commun'),
    ('roue_circonstancielles', 'gram', '3ème AC • Tronc Commun • 1ère Bac'),
    ('schema_voix_passive', 'gram', '2ème AC • 3ème AC'),
    ('discours_direct_indirect', 'gram', '1ère AC • 2ème AC • 3ème AC • 1ère Bac'),
    ('frise_temps', 'conj', '1ère AC • 3ème AC • Tronc Commun'),
    ('arbre_participe_passe', 'conj', '3ème AC — Accord du participe passé'),
    ('cartes_figures_style', 'style', '1ère AC • Tronc Commun • 1ère Bac'),
    ('schema_argumentation', 'style', '2ème AC • Tronc Commun • 1ère Bac'),
  ];

  @override
  Widget build(BuildContext context) {
    final visible = _selectedFilter == 'all'
        ? _items
        : _items.where((it) => it.$2 == _selectedFilter).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Schémas & Diagrammes'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((f) {
                  final sel = _selectedFilter == f.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(f.$2),
                      selected: sel,
                      onSelected: (_) => setState(() => _selectedFilter = f.$1),
                      selectedColor: AppColors.navy,
                      backgroundColor: AppColors.card,
                      labelStyle: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 13,
                        fontWeight: sel ? FontWeight.bold : FontWeight.w500,
                        color: sel ? Colors.white : AppColors.navy,
                      ),
                      side: BorderSide(color: sel ? AppColors.gold : AppColors.border),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'ATELIER VISUEL INTERACTIF',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.4,
                          color: AppColors.gold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Touchez les éléments de chaque schéma pour explorer les règles, exemples et mécanismes visuellement.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: AppColors.ink,
                        ),
                      ),
                      const OrnamentDivider(symbol: '✦', width: 140),
                      ...visible.map((item) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 6, left: 4),
                                child: Text(
                                  item.$3.toUpperCase(),
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.9,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ),
                              SchemaDispatcher(schemaId: item.$1),
                            ],
                          )),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
