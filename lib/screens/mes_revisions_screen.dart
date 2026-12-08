import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lecon.dart';
import '../models/niveau.dart';
import '../services/correction_engine.dart';
import '../services/data_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'lecon_screen.dart';

class MesRevisionsScreen extends StatefulWidget {
  const MesRevisionsScreen({super.key});

  @override
  State<MesRevisionsScreen> createState() => _MesRevisionsScreenState();
}

class _MesRevisionsScreenState extends State<MesRevisionsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<Niveau> _niveaux = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final ds = Provider.of<DataService>(context, listen: false);
    final all = await ds.getTousNiveaux();
    if (mounted) {
      setState(() {
        _niveaux = all;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final storage = Provider.of<StorageService>(context);

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Mes révisions'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: rc.goldLight,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, fontSize: 14),
          tabs: [
            Tab(text: 'Favoris (${storage.favorites.length})'),
            Tab(text: 'Avec notes (${storage.notes.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink, fontSize: 14.5),
              decoration: InputDecoration(
                hintText: 'Filtrer mes favoris et mes notes…',
                hintStyle: TextStyle(color: rc.ink.withValues(alpha: 0.55), fontSize: 13.5),
                prefixIcon: Icon(Icons.search, color: rc.gold),
                filled: true,
                fillColor: rc.surfaceElevated,
                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: rc.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: rc.gold, width: 1.5),
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? Center(child: CircularProgressIndicator(color: rc.gold))
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildGroupedList(context, storage, onlyFavorites: true),
                      _buildGroupedList(context, storage, onlyFavorites: false),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedList(
    BuildContext context,
    StorageService storage, {
    required bool onlyFavorites,
  }) {
    final rc = context.rc;
    final qNorm = CorrectionEngine.normaliserSansAccents(_query.trim());
    final Map<Niveau, List<Lecon>> grouped = {};

    for (final n in _niveaux) {
      final matching = n.lecons.where((l) {
        final ok = onlyFavorites ? storage.isFavorite(l.id) : storage.hasNote(l.id);
        if (!ok) return false;
        if (qNorm.isEmpty) return true;
        final titreN = CorrectionEngine.normaliserSansAccents(l.titre);
        final noteN = CorrectionEngine.normaliserSansAccents(storage.getNote(l.id));
        return titreN.contains(qNorm) || noteN.contains(qNorm);
      }).toList();
      if (matching.isNotEmpty) {
        grouped[n] = matching;
      }
    }

    if (grouped.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                onlyFavorites ? Icons.bookmark_border_rounded : Icons.edit_note_rounded,
                size: 46,
                color: rc.gold.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 12),
              Text(
                onlyFavorites
                    ? 'Aucune leçon épinglée pour le moment.\nTouchez l’icône ruban dans un cours pour l’ajouter ici.'
                    : 'Aucune note personnelle enregistrée.\nRédigez vos notes en bas de n’importe quelle leçon.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                  color: rc.ink.withValues(alpha: 0.7),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: grouped.entries.expand((entry) {
        final niveau = entry.key;
        final lecons = entry.value;
        return [
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Text(
              niveau.nom.toUpperCase(),
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
                color: rc.gold,
              ),
            ),
          ),
          ...lecons.map((lecon) {
            final note = storage.getNote(lecon.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: rc.card,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => LeconScreen(lecon: lecon)),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: rc.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                lecon.titre,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontTinos,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.bold,
                                  color: rc.primaryText,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                storage.isFavorite(lecon.id)
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color: rc.gold,
                                size: 22,
                              ),
                              tooltip: 'Retirer des favoris',
                              onPressed: () => storage.toggleFavorite(lecon.id),
                            ),
                          ],
                        ),
                        if (note.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: rc.surfaceElevated,
                              borderRadius: BorderRadius.circular(8),
                              border: Border(left: BorderSide(color: rc.gold, width: 2.5)),
                            ),
                            child: Text(
                              note,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTheme.fontTinos,
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                                color: rc.ink,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ];
      }).toList(),
    );
  }
}
