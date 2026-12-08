import 'package:flutter/material.dart';
import '../data/dictionnaire_data.dart';
import '../models/dictionnaire.dart';
import '../services/correction_engine.dart';
import '../theme/app_theme.dart';

class DictionnaireScreen extends StatefulWidget {
  const DictionnaireScreen({super.key});

  @override
  State<DictionnaireScreen> createState() => _DictionnaireScreenState();
}

class _DictionnaireScreenState extends State<DictionnaireScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _selectedFamille = 'all';
  String _selectedOeuvre = 'all';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matches(String haystack) {
    if (_query.trim().isEmpty) return true;
    final q = CorrectionEngine.normaliserSansAccents(_query.trim());
    return CorrectionEngine.normaliserSansAccents(haystack).contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Dictionnaire & Figures'),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: rc.goldLight,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Figures de style'),
            Tab(text: 'Lexique 3AC'),
            Tab(text: 'Œuvres 1ère Bac'),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: rc.card,
              border: Border(bottom: BorderSide(color: rc.border)),
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink),
              decoration: InputDecoration(
                hintText: 'Rechercher une figure, un terme grammatical ou un mot d’œuvre…',
                hintStyle: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 13.5,
                  color: rc.ink.withValues(alpha: 0.5),
                ),
                prefixIcon: Icon(Icons.search, color: rc.gold),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, size: 18, color: rc.ink),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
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
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildFiguresTab(rc),
                _buildLexiqueTab(rc, kLexiqueGrammatical3AC, showOeuvreFilter: false),
                _buildLexiqueTab(rc, kVocabulaireOeuvres1Bac, showOeuvreFilter: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiguresTab(RhetoriqueColors rc) {
    final filtered = kFiguresDeStyle.where((f) {
      if (_selectedFamille != 'all' && f.famille != _selectedFamille) return false;
      return _matches('${f.nom} ${f.definition} ${f.exemple} ${f.effet} ${f.source}');
    }).toList();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _chip(rc, 'all', 'Toutes (${kFiguresDeStyle.length})', _selectedFamille == 'all',
                  (k) => setState(() => _selectedFamille = k)),
              ...FamillesFigures.all.map((fam) => _chip(
                    rc,
                    fam,
                    FamillesFigures.libelle(fam),
                    _selectedFamille == fam,
                    (k) => setState(() => _selectedFamille = k),
                  )),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'Aucune figure de style ne correspond.',
                    style: TextStyle(fontFamily: AppTheme.fontTinos, fontStyle: FontStyle.italic, color: rc.ink.withValues(alpha: 0.65)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) => _buildFigureCard(rc, filtered[i]),
                ),
        ),
      ],
    );
  }

  Widget _buildFigureCard(RhetoriqueColors rc, FigureStyle f) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: rc.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rc.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  f.nom,
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 17.5,
                    fontWeight: FontWeight.bold,
                    color: rc.primaryText,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: rc.navy,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  FamillesFigures.libelle(f.famille),
                  style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            f.definition,
            style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14.5, color: rc.ink, height: 1.4),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: rc.card,
              borderRadius: BorderRadius.circular(8),
              border: Border(left: BorderSide(color: rc.gold, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  f.exemple,
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: rc.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '— ${f.source}',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: rc.gold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Effet produit : ${f.effet}',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 13.5,
              color: rc.primaryText,
            ),
          ),
          if (f.proches.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'À rapprocher / distinguer : ${f.proches.join(', ')}',
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
                color: rc.ink.withValues(alpha: 0.72),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLexiqueTab(
    RhetoriqueColors rc,
    List<TermeLexique> source, {
    required bool showOeuvreFilter,
  }) {
    final oeuvres = showOeuvreFilter
        ? source.map((t) => t.oeuvre).whereType<String>().toSet().toList()
        : const <String>[];

    final filtered = source.where((t) {
      if (showOeuvreFilter && _selectedOeuvre != 'all' && t.oeuvre != _selectedOeuvre) {
        return false;
      }
      return _matches('${t.terme} ${t.categorie} ${t.definition} ${t.exemple} ${t.oeuvre ?? ''}');
    }).toList();

    return Column(
      children: [
        if (showOeuvreFilter)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _chip(rc, 'all', 'Toutes les œuvres', _selectedOeuvre == 'all',
                    (k) => setState(() => _selectedOeuvre = k)),
                ...oeuvres.map((o) => _chip(
                      rc,
                      o,
                      o,
                      _selectedOeuvre == o,
                      (k) => setState(() => _selectedOeuvre = k),
                    )),
              ],
            ),
          ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'Aucun terme ne correspond.',
                    style: TextStyle(fontFamily: AppTheme.fontTinos, fontStyle: FontStyle.italic, color: rc.ink.withValues(alpha: 0.65)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final t = filtered[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: rc.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: rc.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  t.terme,
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.bold,
                                    color: rc.primaryText,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: rc.card,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: rc.gold),
                                ),
                                child: Text(
                                  t.oeuvre ?? t.categorie,
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: rc.primaryText),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            t.definition,
                            style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14, color: rc.ink, height: 1.4),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Ex. : ${t.exemple}',
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 13.5,
                              fontStyle: FontStyle.italic,
                              color: rc.gold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _chip(
    RhetoriqueColors rc,
    String key,
    String label,
    bool selected,
    ValueChanged<String> onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(key),
        selectedColor: rc.navy,
        backgroundColor: rc.card,
        labelStyle: TextStyle(
          fontFamily: AppTheme.fontTinos,
          fontSize: 12.5,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          color: selected ? Colors.white : rc.primaryText,
        ),
        side: BorderSide(color: selected ? rc.gold : rc.border),
      ),
    );
  }
}
