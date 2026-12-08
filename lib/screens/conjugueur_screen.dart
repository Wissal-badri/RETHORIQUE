import 'package:flutter/material.dart';
import '../services/conjugueur_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';

class ConjugueurScreen extends StatefulWidget {
  final String? initialVerbe;

  const ConjugueurScreen({super.key, this.initialVerbe});

  @override
  State<ConjugueurScreen> createState() => _ConjugueurScreenState();
}

class _ConjugueurScreenState extends State<ConjugueurScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _ctrl = TextEditingController();
  late TabController _tabCtrl;

  String _query = '';
  ConjugaisonResult? _result;
  List<ReverseLookupMatch> _reverseMatches = [];
  List<String> _suggestions = [];

  static const _verbesRapides = [
    'être',
    'avoir',
    'aller',
    'faire',
    'pouvoir',
    'vouloir',
    'savoir',
    'prendre',
    'venir',
    'finir',
    'manger',
    'se souvenir',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 5, vsync: this);
    final init = widget.initialVerbe ?? 'faire';
    _ctrl.text = init;
    _onSearch(init);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    final q = value.trim();
    final direct = ConjugueurService.conjuguer(q);
    final sugg = ConjugueurService.suggererVerbes(q, limit: 10);
    final rev = direct == null && q.length >= 2
        ? ConjugueurService.rechercherFormeInverse(q)
        : const <ReverseLookupMatch>[];

    setState(() {
      _query = q;
      _result = direct;
      _suggestions = sugg;
      _reverseMatches = rev;
    });
  }

  void _selectVerbe(String verbe) {
    _ctrl.text = verbe;
    _onSearch(verbe);
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Conjugueur hors-ligne'),
        bottom: _result != null
            ? TabBar(
                controller: _tabCtrl,
                isScrollable: true,
                indicatorColor: rc.goldLight,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: const [
                  Tab(text: 'Indicatif'),
                  Tab(text: 'Subjonctif'),
                  Tab(text: 'Conditionnel'),
                  Tab(text: 'Impératif'),
                  Tab(text: 'Participes'),
                ],
              )
            : null,
      ),
      body: Column(
        children: [
          // Barre de recherche + verbes rapides
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            decoration: BoxDecoration(
              color: rc.card,
              border: Border(bottom: BorderSide(color: rc.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _ctrl,
                  onChanged: _onSearch,
                  style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink, fontSize: 15.5),
                  decoration: InputDecoration(
                    hintText: 'Tapez un verbe ou une forme conjuguée (ex. : fassions)…',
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
                              _ctrl.clear();
                              _onSearch('');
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
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: (_query.isEmpty ? _verbesRapides : _suggestions).map((v) {
                      final isCurrent = _result?.infinitif == v;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(v),
                          backgroundColor: isCurrent ? rc.navy : rc.surfaceElevated,
                          labelStyle: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 12.5,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                            color: isCurrent ? Colors.white : rc.primaryText,
                          ),
                          side: BorderSide(color: isCurrent ? rc.gold : rc.border),
                          onPressed: () => _selectVerbe(v),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Corps : soit résultat de conjugaison, soit résultats de recherche inverse
          Expanded(
            child: _result != null
                ? _buildConjugaisonBody(rc, _result!)
                : _buildReverseOrEmpty(rc),
          ),
        ],
      ),
    );
  }

  Widget _buildReverseOrEmpty(RhetoriqueColors rc) {
    if (_reverseMatches.isNotEmpty) {
      return ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            'RECHERCHE INVERSE — « $_query »',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: rc.gold,
            ),
          ),
          const SizedBox(height: 10),
          ..._reverseMatches.map((m) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: rc.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _selectVerbe(m.infinitif),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: rc.gold, width: 1.1),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Verbe : ${m.infinitif}',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: rc.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${m.mode} • ${m.temps}  —  ${m.forme}',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 13.5,
                                    color: rc.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: rc.gold),
                        ],
                      ),
                    ),
                  ),
                ),
              )),
        ],
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_outlined, size: 48, color: rc.gold.withValues(alpha: 0.7)),
            const SizedBox(height: 12),
            Text(
              _query.isEmpty
                  ? 'Plus de ${ConjugueurService.catalogueVerbes.length} verbes disponibles hors-ligne'
                  : 'Aucun verbe trouvé pour « $_query ».',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: rc.primaryText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Essayez un infinitif (ex. : prendre, se souvenir, manger) ou une forme conjuguée (ex. : fassions, vécurent).',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 13.5,
                fontStyle: FontStyle.italic,
                color: rc.ink.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConjugaisonBody(RhetoriqueColors rc, ConjugaisonResult res) {
    return Column(
      children: [
        // Bandeau d'identité du verbe
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: rc.surfaceElevated,
            border: Border(bottom: BorderSide(color: rc.border)),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                res.infinitif.toUpperCase(),
                style: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: rc.primaryText,
                ),
              ),
              _badge(rc, res.groupeLibelle, isPrimary: true),
              _badge(rc, 'Auxiliaire : ${res.auxiliaire}'),
              ...res.particularites.take(1).map((p) => _badge(rc, p)),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              _buildModeTab(rc, res.modes['Indicatif'] ?? const {}),
              _buildModeTab(rc, res.modes['Subjonctif'] ?? const {}),
              _buildModeTab(rc, res.modes['Conditionnel'] ?? const {}),
              _buildModeTab(rc, res.modes['Impératif'] ?? const {}),
              _buildParticipesTab(rc, res),
            ],
          ),
        ),
      ],
    );
  }

  Widget _badge(RhetoriqueColors rc, String text, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isPrimary ? rc.navy : rc.card,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: isPrimary ? rc.gold : rc.border),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppTheme.fontTinos,
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: isPrimary ? Colors.white : rc.primaryText,
        ),
      ),
    );
  }

  Widget _buildModeTab(RhetoriqueColors rc, Map<String, List<String>> tempsMap) {
    final entries = tempsMap.entries.toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final e = entries[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: rc.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: rc.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                e.key.toUpperCase(),
                style: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                  color: rc.gold,
                ),
              ),
              const Divider(height: 14),
              ...e.value.map((line) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.5),
                    child: Text(
                      line,
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 15.5,
                        color: rc.ink,
                      ),
                    ),
                  )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildParticipesTab(RhetoriqueColors rc, ConjugaisonResult res) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoBox(rc, 'PARTICIPE PRÉSENT', res.participePresent),
        _infoBox(rc, 'PARTICIPE PASSÉ', res.participePasse),
        _infoBox(rc, 'GÉRONDIF', res.gerondif),
        if (res.particularites.isNotEmpty) ...[
          const OrnamentDivider(symbol: '✦', width: 140),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: rc.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: rc.gold),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PARTICULARITÉS & RAPPELS',
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: rc.gold,
                  ),
                ),
                const SizedBox(height: 8),
                ...res.particularites.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• $p',
                        style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14.5, color: rc.ink),
                      ),
                    )),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _infoBox(RhetoriqueColors rc, String label, String val) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: rc.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: rc.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: rc.gold,
            ),
          ),
          Text(
            val,
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 16.5,
              fontWeight: FontWeight.bold,
              color: rc.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
