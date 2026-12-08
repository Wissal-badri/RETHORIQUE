import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/niveau.dart';
import '../services/correction_engine.dart';
import '../services/data_service.dart';
import '../services/global_search_service.dart';
import '../theme/app_theme.dart';
import 'lecon_screen.dart';

class GlobalSearchScreen extends StatefulWidget {
  final String initialQuery;

  const GlobalSearchScreen({super.key, this.initialQuery = ''});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  late final TextEditingController _controller;
  List<Niveau> _niveaux = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _controller = TextEditingController(text: widget.initialQuery);
    _loadNiveaux();
  }

  Future<void> _loadNiveaux() async {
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
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final results = _loading ? <Niveau, List<SearchMatch>>{} : GlobalSearchService.searchAll(_niveaux, _query);
    final totalMatches = results.values.fold<int>(0, (sum, list) => sum + list.length);

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Recherche globale'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: rc.background,
              border: Border(bottom: BorderSide(color: rc.border)),
            ),
            child: TextField(
              controller: _controller,
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink, fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Chercher dans tous les niveaux (ex. participe passe, metaphore…)',
                hintStyle: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 13.5,
                  color: rc.ink.withValues(alpha: 0.55),
                ),
                prefixIcon: Icon(Icons.search, color: rc.gold),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: rc.ink),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: rc.surfaceElevated,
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
                : _query.trim().length < 2
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Text(
                            'Saisissez au moins 2 caractères pour rechercher dans les 5 niveaux (titres, cours, tableaux, figures de style, schémas).',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 15,
                              fontStyle: FontStyle.italic,
                              color: rc.ink.withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                      )
                    : results.isEmpty
                        ? Center(
                            child: Text(
                              'Aucun résultat pour « $_query ».',
                              style: TextStyle(
                                fontFamily: AppTheme.fontTinos,
                                fontSize: 16,
                                fontStyle: FontStyle.italic,
                                color: rc.ink.withValues(alpha: 0.7),
                              ),
                            ),
                          )
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  '$totalMatches résultat${totalMatches > 1 ? 's' : ''} trouvé${totalMatches > 1 ? 's' : ''}',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: rc.gold,
                                  ),
                                ),
                              ),
                              ...results.entries.expand((entry) {
                                final niveau = entry.key;
                                final matches = entry.value;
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
                                        color: rc.primaryText,
                                      ),
                                    ),
                                  ),
                                  ...matches.map((m) => _buildResultCard(context, m, rc)),
                                  const SizedBox(height: 8),
                                ];
                              }),
                            ],
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(BuildContext context, SearchMatch m, RhetoriqueColors rc) {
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
              MaterialPageRoute(
                builder: (_) => LeconScreen(
                  lecon: m.lecon,
                  initialBlockIndex: m.blockIndex >= 0 ? m.blockIndex : null,
                ),
              ),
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
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: rc.buttonBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        m.matchSource,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        m.lecon.titre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: rc.primaryText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _buildHighlightedSnippet(m.snippet, _query, rc),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedSnippet(String snippet, String query, RhetoriqueColors rc) {
    final qNorm = CorrectionEngine.normaliserSansAccents(query.trim());
    final sNorm = CorrectionEngine.normaliserSansAccents(snippet);
    final idx = qNorm.isEmpty ? -1 : sNorm.indexOf(qNorm);

    final baseStyle = TextStyle(
      fontFamily: AppTheme.fontTinos,
      fontSize: 13.5,
      color: rc.ink,
      height: 1.4,
    );

    if (idx < 0 || idx + qNorm.length > snippet.length) {
      return Text(snippet, style: baseStyle);
    }

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: snippet.substring(0, idx), style: baseStyle),
          TextSpan(
            text: snippet.substring(idx, idx + qNorm.length),
            style: baseStyle.copyWith(
              fontWeight: FontWeight.bold,
              backgroundColor: rc.gold.withValues(alpha: 0.28),
              color: rc.primaryText,
            ),
          ),
          TextSpan(text: snippet.substring(idx + qNorm.length), style: baseStyle),
        ],
      ),
    );
  }
}
