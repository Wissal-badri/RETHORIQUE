import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lecon.dart';
import '../models/niveau.dart';
import '../services/data_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/circular_progress_gold.dart';
import '../widgets/export_pdf_sheet.dart';
import 'examen_config_screen.dart';
import 'lecon_screen.dart';

class NiveauScreen extends StatefulWidget {
  final Niveau niveau;

  const NiveauScreen({super.key, required this.niveau});

  @override
  State<NiveauScreen> createState() => _NiveauScreenState();
}

class _NiveauScreenState extends State<NiveauScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCat = 'all';
  String _searchQuery = '';

  late final List<(String, String)> _categories;

  @override
  void initState() {
    super.initState();
    final presentCatCodes = widget.niveau.lecons.map((l) => l.categorie).toSet();
    final cats = <(String, String)>[('all', 'Tout')];

    const known = [
      ('recit', 'Récit & Conte'),
      ('media', 'Médias & Presse'),
      ('theatre', 'Théâtre'),
      ('lecture', 'Lecture & Analyse'),
      ('style', 'Style & Figures'),
      ('gram', 'Grammaire'),
      ('conj', 'Conjugaison'),
      ('orth', 'Orthographe'),
      ('voc', 'Vocabulaire'),
      ('poesie', 'Poésie'),
      ('methode', 'Méthodologie'),
    ];

    for (final k in known) {
      if (presentCatCodes.contains(k.$1)) {
        cats.add(k);
      }
    }

    for (final c in presentCatCodes) {
      if (!cats.any((item) => item.$1 == c)) {
        cats.add((c, c));
      }
    }

    _categories = cats;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final dataService = Provider.of<DataService>(context);
    final storage = Provider.of<StorageService>(context);

    final filteredLecons = dataService.filtrerLecons(
      widget.niveau.lecons,
      categorie: _selectedCat,
      requete: _searchQuery,
    );

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: Text(widget.niveau.nom),
        actions: [
          IconButton(
            tooltip: 'Exporter le cahier PDF (${widget.niveau.nom})',
            icon: Icon(Icons.picture_as_pdf_outlined, color: rc.goldLight),
            onPressed: () => ExportPdfSheet.showForNiveau(context, niveau: widget.niveau),
          ),
          IconButton(
            tooltip: 'Examen blanc (${widget.niveau.nom})',
            icon: Icon(Icons.timer_outlined, color: rc.goldLight),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ExamenConfigScreen(initialNiveauCode: widget.niveau.code),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche et filtres de catégorie
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: rc.background,
              border: Border(bottom: BorderSide(color: rc.border, width: 1.0)),
            ),
            child: Column(
              children: [
                // Champ de recherche
                TextField(
                  controller: _searchController,
                  style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink),
                  onChanged: (val) {
                    setState(() => _searchQuery = val);
                  },
                  decoration: InputDecoration(
                    hintText: 'Chercher une leçon (ex. : participe passé, cause)...',
                    hintStyle: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 14,
                      color: rc.ink.withValues(alpha: 0.5),
                    ),
                    prefixIcon: Icon(Icons.search, color: rc.gold, size: 22),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, size: 18, color: rc.ink),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: rc.surfaceElevated,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: rc.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: rc.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: rc.gold, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Chips de catégorie
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((c) {
                      final isSelected = _selectedCat == c.$1;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6.0),
                        child: ChoiceChip(
                          label: Text(c.$2),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedCat = c.$1);
                            }
                          },
                          selectedColor: rc.navy,
                          backgroundColor: rc.card,
                          labelStyle: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? Colors.white : rc.primaryText,
                          ),
                          side: BorderSide(
                            color: isSelected ? rc.gold : rc.border,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Liste des leçons
          Expanded(
            child: filteredLecons.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        'Aucune leçon ne correspond à votre recherche.\nEssayez un autre mot.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: rc.ink.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    itemCount: filteredLecons.length,
                    itemBuilder: (context, index) {
                      final lecon = filteredLecons[index];
                      final exIds = lecon.exercices.map((e) => e.id).toList();
                      final progress = storage.getLeconProgress(lecon.id, exIds);
                      final double pct = (progress['pct'] as double?) ?? 0.0;
                      final bool completed = (progress['completed'] as bool?) ?? false;

                      return _buildLeconTile(context, rc, lecon, pct, completed, storage.isFavorite(lecon.id));
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeconTile(
    BuildContext context,
    RhetoriqueColors rc,
    Lecon lecon,
    double pct,
    bool isCompleted,
    bool isFav,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      child: Material(
        color: rc.card,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LeconScreen(lecon: lecon),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isCompleted ? rc.success.withValues(alpha: 0.6) : rc.border,
                width: isCompleted ? 1.4 : 1.0,
              ),
            ),
            child: Row(
              children: [
                // Indicateur de réussite ou progression
                if (isCompleted)
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: rc.success.withValues(alpha: 0.15),
                      border: Border.all(color: rc.success, width: 1.5),
                    ),
                    child: Icon(
                      Icons.check,
                      color: rc.success,
                      size: 24,
                    ),
                  )
                else
                  CircularProgressGold(
                    percentage: pct,
                    size: 44,
                    strokeWidth: 3.5,
                  ),
                const SizedBox(width: 14),

                // Titre et badges
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Badge catégorie
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: rc.navy,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              lecon.categorieLibelle,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          // Badge compétence
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: rc.border,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              lecon.competenceLibelle,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: rc.primaryText,
                              ),
                            ),
                          ),
                          if (isFav) ...[
                            const SizedBox(width: 6),
                            Icon(Icons.bookmark_rounded, size: 15, color: rc.gold),
                          ],
                          if (lecon.aValider) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: rc.warning.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: rc.warning, width: 0.8),
                              ),
                              child: Text(
                                'À valider',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: rc.warning,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        lecon.titre,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: rc.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${lecon.exercices.length} exercices d’application',
                        style: TextStyle(
                          fontSize: 12,
                          color: rc.ink.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  Icons.chevron_right,
                  color: rc.gold,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
