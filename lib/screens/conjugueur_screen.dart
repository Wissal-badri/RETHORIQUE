import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/conjugueur_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';

class ConjugueurScreen extends StatefulWidget {
  final String? initialVerbe;

  const ConjugueurScreen({super.key, this.initialVerbe});

  @override
  State<ConjugueurScreen> createState() => _ConjugueurScreenState();
}

class _ConjugueurScreenState extends State<ConjugueurScreen> {
  final TextEditingController _ctrl = TextEditingController();
  int _modeIndex = 0;

  String _query = '';
  VerbeFiltre _filtre = VerbeFiltre.tous;
  ConjugaisonResult? _result;
  List<ReverseLookupMatch> _reverseMatches = [];
  List<String> _suggestions = [];
  int _totalCatalogue = ConjugueurService.tousLesVerbes.length;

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
    final init = widget.initialVerbe ?? 'faire';
    _ctrl.text = init;
    _onSearch(init);
    _chargerBaseComplete();
  }

  Future<void> _chargerBaseComplete() async {
    await ConjugueurService.chargerCatalogueEtendu();
    if (mounted) {
      setState(() {
        _totalCatalogue = ConjugueurService.tousLesVerbes.length;
        _suggestions = ConjugueurService.suggererVerbes(_query, filtre: _filtre, limit: 25);
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    final q = value.trim();
    final direct = ConjugueurService.conjuguer(q);
    final sugg = ConjugueurService.suggererVerbes(q, filtre: _filtre, limit: 25);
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

  void _onFiltreChanged(VerbeFiltre next) {
    setState(() {
      _filtre = next;
      _suggestions = ConjugueurService.suggererVerbes(_query, filtre: next, limit: 25);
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
        title: const Text('Conjugueur'),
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
                // Filtres par groupe et régularité (1er, 2e, 3e, Réguliers, Irréguliers, Pronominaux)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: VerbeFiltre.values.map((f) {
                      final sel = _filtre == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(
                            f == VerbeFiltre.tous ? '${f.label} ($_totalCatalogue)' : f.label,
                          ),
                          selected: sel,
                          onSelected: (_) => _onFiltreChanged(f),
                          selectedColor: rc.navy,
                          backgroundColor: rc.surfaceElevated,
                          labelStyle: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 12,
                            fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                            color: sel ? Colors.white : rc.primaryText,
                          ),
                          side: BorderSide(color: sel ? rc.gold : rc.border),
                          visualDensity: VisualDensity.compact,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: (_query.isEmpty && _filtre == VerbeFiltre.tous ? _verbesRapides : _suggestions).map((v) {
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
                  ? 'Plus de $_totalCatalogue verbes disponibles hors-ligne'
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

  // ───────────────────────── Résultat de conjugaison ─────────────────────────

  static const _modesOrdre = ['Indicatif', 'Subjonctif', 'Conditionnel', 'Impératif', 'Participes'];
  static const _modesIcones = [
    Icons.flag_outlined,
    Icons.psychology_alt_outlined,
    Icons.help_outline_rounded,
    Icons.campaign_outlined,
    Icons.link_rounded,
  ];

  static final RegExp _sujetRe = RegExp(
    r'^((?:que |qu’)?(?:je |j’|tu |il / elle |nous |vous |ils / elles )(?:me |te |se |nous |vous |m’|t’|s’)?)',
  );

  Widget _buildConjugaisonBody(RhetoriqueColors rc, ConjugaisonResult res) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        _buildHeroVerbe(rc, res),
        const SizedBox(height: 14),
        _buildModeSelector(rc),
        const SizedBox(height: 14),
        if (_modeIndex == 4)
          _buildParticipesTab(rc, res)
        else
          _buildTempsGrid(rc, _modesOrdre[_modeIndex], res.modes[_modesOrdre[_modeIndex]] ?? const {}),
      ],
    );
  }

  Widget _buildHeroVerbe(RhetoriqueColors rc, ConjugaisonResult res) {
    final regulier = ConjugueurService.estRegulier(res.infinitif);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [rc.navy, Color.lerp(rc.navy, Colors.black, 0.25)!],
        ),
        border: Border.all(color: rc.gold, width: 1.4),
        boxShadow: [
          BoxShadow(color: rc.navy.withValues(alpha: 0.25), blurRadius: 14, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VERBE',
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 11,
                        letterSpacing: 2.2,
                        fontWeight: FontWeight.bold,
                        color: rc.goldLight,
                      ),
                    ),
                    Text(
                      res.infinitif,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontPinyon,
                        fontSize: 44,
                        height: 1.25,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: 'Écouter l’infinitif',
                child: IconButton(
                  tooltip: 'Écouter',
                  icon: Icon(Icons.volume_up_rounded, color: rc.goldLight),
                  onPressed: () => Provider.of<TtsService>(context, listen: false).speak(res.infinitif),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _heroBadge(rc, res.groupeLibelle, filled: true),
              _heroBadge(rc, regulier ? 'Régulier' : 'Irrégulier'),
              _heroBadge(rc, 'Auxiliaire ${res.auxiliaire}'),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: rc.gold.withValues(alpha: 0.45)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _heroFact(rc, 'Participe présent', res.participePresent)),
              Container(width: 1, height: 34, color: rc.gold.withValues(alpha: 0.45)),
              Expanded(child: _heroFact(rc, 'Participe passé', res.participePasse)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroBadge(RhetoriqueColors rc, String text, {bool filled = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? rc.gold : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: rc.gold.withValues(alpha: filled ? 1 : 0.7)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppTheme.fontTinos,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: filled ? rc.navy : Colors.white,
        ),
      ),
    );
  }

  Widget _heroFact(RhetoriqueColors rc, String label, String value) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 10,
            letterSpacing: 1.2,
            color: rc.goldLight.withValues(alpha: 0.9),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildModeSelector(RhetoriqueColors rc) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_modesOrdre.length, (i) {
          final sel = i == _modeIndex;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: sel ? rc.navy : rc.card,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => setState(() => _modeIndex = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: sel ? rc.gold : rc.border, width: sel ? 1.5 : 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_modesIcones[i], size: 16, color: sel ? rc.goldLight : rc.gold),
                      const SizedBox(width: 6),
                      Text(
                        _modesOrdre[i],
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 14,
                          fontWeight: sel ? FontWeight.bold : FontWeight.w600,
                          color: sel ? Colors.white : rc.primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTempsGrid(RhetoriqueColors rc, String mode, Map<String, List<String>> tempsMap) {
    final entries = tempsMap.entries.toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final deuxColonnes = constraints.maxWidth >= 560;
        final cardWidth = deuxColonnes ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: entries
              .map((e) => SizedBox(width: cardWidth, child: _buildTempsCard(rc, mode, e.key, e.value)))
              .toList(),
        );
      },
    );
  }

  /// Sépare « que je me » / « souviens » pour afficher le sujet en discret.
  (String, String) _decouper(String ligne) {
    final m = _sujetRe.firstMatch(ligne);
    if (m == null) return ('', ligne);
    return (m.group(1)!, ligne.substring(m.group(1)!.length));
  }

  Widget _buildTempsCard(RhetoriqueColors rc, String mode, String temps, List<String> lignes) {
    final parts = lignes.map(_decouper).toList();
    final formes = parts.map((p) => p.$2).toList();
    final simple = formes.every((f) => !f.trim().contains(' ') && f != '—');

    // Radical commun des formes simples → la terminaison est mise en valeur en doré.
    String radical = '';
    if (simple && formes.isNotEmpty) {
      radical = formes.first;
      for (final f in formes.skip(1)) {
        int i = 0;
        while (i < radical.length && i < f.length && radical[i] == f[i]) {
          i++;
        }
        radical = radical.substring(0, i);
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: rc.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: rc.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
            decoration: BoxDecoration(
              color: rc.surfaceElevated,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              border: Border(bottom: BorderSide(color: rc.gold.withValues(alpha: 0.6))),
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(color: rc.gold, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    temps,
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: rc.primaryText,
                    ),
                  ),
                ),
                Text(
                  simple ? 'temps simple' : 'temps composé',
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                    color: rc.ink.withValues(alpha: 0.6),
                  ),
                ),
                IconButton(
                  tooltip: 'Écouter ce temps',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.volume_up_outlined, size: 19, color: rc.gold),
                  onPressed: () => Provider.of<TtsService>(context, listen: false)
                      .speak(lignes.map((l) => l.replaceAll(' / elle', '').replaceAll(' / elles', '')).join('. ')),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(parts.length, (i) {
                final sujet = parts[i].$1;
                final forme = parts[i].$2;
                final hasRadical = simple && radical.isNotEmpty && forme.startsWith(radical);
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    border: i == parts.length - 1
                        ? null
                        : Border(bottom: BorderSide(color: rc.border.withValues(alpha: 0.5))),
                  ),
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 16.5, color: rc.ink),
                      children: [
                        if (sujet.isNotEmpty)
                          TextSpan(
                            text: sujet,
                            style: TextStyle(color: rc.ink.withValues(alpha: 0.62)),
                          ),
                        if (hasRadical) ...[
                          TextSpan(
                            text: radical,
                            style: TextStyle(fontWeight: FontWeight.bold, color: rc.primaryText),
                          ),
                          TextSpan(
                            text: forme.substring(radical.length),
                            style: TextStyle(fontWeight: FontWeight.bold, color: rc.gold),
                          ),
                        ] else
                          TextSpan(
                            text: forme,
                            style: TextStyle(fontWeight: FontWeight.bold, color: rc.primaryText),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipesTab(RhetoriqueColors rc, ConjugaisonResult res) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _infoBox(rc, 'Participe présent', res.participePresent),
        _infoBox(rc, 'Participe passé', res.participePasse),
        _infoBox(rc, 'Gérondif', res.gerondif),
        if (res.particularites.isNotEmpty) ...[
          const OrnamentDivider(symbol: '✦', width: 140),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: rc.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: rc.gold),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_outline_rounded, size: 18, color: rc.gold),
                    const SizedBox(width: 6),
                    Text(
                      'À retenir',
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: rc.primaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...res.particularites.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        '• $p',
                        style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 15, color: rc.ink, height: 1.35),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: rc.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: rc.border),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 30,
            decoration: BoxDecoration(color: rc.gold, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14, color: rc.ink.withValues(alpha: 0.75)),
            ),
          ),
          Flexible(
            child: Text(
              val,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: rc.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
