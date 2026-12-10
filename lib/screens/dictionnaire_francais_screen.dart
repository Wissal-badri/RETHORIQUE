import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/dictionnaire_francais_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import 'dictionnaire_screen.dart';

/// Dictionnaire complet de la langue française (hors ligne, Wiktionnaire).
class DictionnaireFrancaisScreen extends StatefulWidget {
  final String? motInitial;
  const DictionnaireFrancaisScreen({super.key, this.motInitial});

  @override
  State<DictionnaireFrancaisScreen> createState() => _DictionnaireFrancaisScreenState();
}

class _DictionnaireFrancaisScreenState extends State<DictionnaireFrancaisScreen> {
  static const _cleHistorique = 'v2_dico_historique';
  static const _motsDuJour = [
    'éloquence', 'rhétorique', 'métaphore', 'plume', 'sagesse', 'éphémère', 'quiétude',
    'flâner', 'courage', 'lumière', 'mélancolie', 'harmonie', 'bienveillance', 'savoir',
  ];

  final _service = DictionnaireFrancaisService.instance;
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();

  bool _indexPret = false;
  bool _recherche = false;
  String _saisie = '';
  String? _motAffiche;
  List<EntreeDico> _entrees = const [];
  List<String> _suggestions = const [];
  List<String> _historique = [];
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _chargerHistorique();
    _service.chargerIndex().then((_) {
      if (!mounted) return;
      setState(() {
        _indexPret = true;
        if (_saisie.isNotEmpty) _suggestions = _service.suggestions(_saisie);
      });
    });
    if (widget.motInitial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ouvrir(widget.motInitial!));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _chargerHistorique() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _historique = prefs.getStringList(_cleHistorique) ?? []);
  }

  Future<void> _ajouterHistorique(String mot) async {
    _historique.remove(mot);
    _historique.insert(0, mot);
    if (_historique.length > 20) _historique = _historique.sublist(0, 20);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_cleHistorique, _historique);
  }

  void _onSaisie(String v) {
    setState(() {
      _saisie = v;
      _motAffiche = null;
    });
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      setState(() => _suggestions = _service.suggestions(v));
    });
  }

  Future<void> _ouvrir(String mot) async {
    final m = mot.trim();
    if (m.isEmpty) return;
    _focus.unfocus();
    _ctrl.text = m;
    setState(() {
      _saisie = m;
      _recherche = true;
      _motAffiche = m;
    });
    final res = await _service.rechercher(m);
    if (!mounted || _motAffiche != m) return;
    setState(() {
      _entrees = res;
      _recherche = false;
    });
    if (res.isNotEmpty) _ajouterHistorique(res.first.mot);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _ecouter(String texte) {
    Provider.of<TtsService>(context, listen: false).speak(texte);
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Dictionnaire'),
        actions: [
          IconButton(
            tooltip: 'Figures de style & lexique',
            icon: Icon(Icons.auto_awesome_outlined, color: rc.goldLight),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DictionnaireScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildBarreRecherche(rc),
          Expanded(child: _buildCorps(rc)),
        ],
      ),
    );
  }

  Widget _buildBarreRecherche(RhetoriqueColors rc) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: rc.card,
        border: Border(bottom: BorderSide(color: rc.border)),
      ),
      child: TextField(
        controller: _ctrl,
        focusNode: _focus,
        onChanged: _onSaisie,
        onSubmitted: (v) {
          final s = _service.suggestions(v, limite: 1);
          _ouvrir(s.isNotEmpty && DictionnaireFrancaisService.normaliser(s.first) == DictionnaireFrancaisService.normaliser(v) ? s.first : v);
        },
        textInputAction: TextInputAction.search,
        style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink, fontSize: 17),
        decoration: InputDecoration(
          hintText: 'Chercher un mot…',
          hintStyle: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink.withValues(alpha: 0.5)),
          prefixIcon: Icon(Icons.search, color: rc.gold),
          suffixIcon: _saisie.isNotEmpty
              ? IconButton(
                  tooltip: 'Effacer',
                  icon: Icon(Icons.clear, size: 20, color: rc.ink),
                  onPressed: () {
                    _ctrl.clear();
                    _onSaisie('');
                    _focus.requestFocus();
                  },
                )
              : null,
          filled: true,
          fillColor: rc.surfaceElevated,
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide(color: rc.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide(color: rc.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide(color: rc.gold, width: 1.6),
          ),
        ),
      ),
    );
  }

  Widget _buildCorps(RhetoriqueColors rc) {
    if (_motAffiche != null) {
      if (_recherche) {
        return Center(child: CircularProgressIndicator(color: rc.gold));
      }
      if (_entrees.isEmpty) return _buildIntrouvable(rc);
      return ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          ..._entrees.map((e) => _buildEntree(rc, e)),
          _buildCredit(rc),
        ],
      );
    }
    if (_saisie.trim().isNotEmpty) return _buildSuggestions(rc);
    return _buildAccueil(rc);
  }

  Widget _buildSuggestions(RhetoriqueColors rc) {
    if (!_indexPret) {
      return Center(child: CircularProgressIndicator(color: rc.gold));
    }
    if (_suggestions.isEmpty) return _buildIntrouvable(rc, saisie: true);
    return ListView.separated(
      itemCount: _suggestions.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: rc.border.withValues(alpha: 0.6)),
      itemBuilder: (context, i) {
        final mot = _suggestions[i];
        return ListTile(
          leading: Icon(Icons.subdirectory_arrow_right_rounded, color: rc.gold, size: 20),
          title: Text(
            mot,
            style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 17, color: rc.primaryText),
          ),
          onTap: () => _ouvrir(mot),
        );
      },
    );
  }

  Widget _buildAccueil(RhetoriqueColors rc) {
    final motDuJour = _motsDuJour[DateTime.now().difference(DateTime(2026)).inDays.abs() % _motsDuJour.length];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Material(
          color: rc.navy,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _ouvrir(motDuJour),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: rc.gold, width: 1.3),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LE MOT DU JOUR',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 11,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                      color: rc.goldLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    motDuJour,
                    style: const TextStyle(fontFamily: AppTheme.fontPinyon, fontSize: 40, color: Colors.white, height: 1.3),
                  ),
                  Text(
                    'Touchez pour découvrir sa définition',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          _indexPret
              ? '${_formatNombre(_service.nombreDeMots)} mots disponibles hors ligne'
              : 'Chargement du dictionnaire…',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, fontStyle: FontStyle.italic, color: rc.ink.withValues(alpha: 0.7)),
        ),
        if (_historique.isNotEmpty) ...[
          const SizedBox(height: 20),
          _titreSection(rc, Icons.history_rounded, 'Recherches récentes'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _historique.map((m) => _puce(rc, m, () => _ouvrir(m))).toList(),
          ),
        ],
        const SizedBox(height: 24),
        _buildCredit(rc),
      ],
    );
  }

  static String _formatNombre(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  Widget _buildIntrouvable(RhetoriqueColors rc, {bool saisie = false}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_outlined, size: 46, color: rc.gold.withValues(alpha: 0.7)),
            const SizedBox(height: 10),
            Text(
              'Aucun mot trouvé pour « ${saisie ? _saisie.trim() : _motAffiche} ».',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 17, fontWeight: FontWeight.bold, color: rc.primaryText),
            ),
            const SizedBox(height: 6),
            Text(
              'Vérifiez l’orthographe, ou essayez la forme de base du mot (infinitif, masculin singulier).',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14, fontStyle: FontStyle.italic, color: rc.ink.withValues(alpha: 0.75)),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────────── Fiche d'un mot ─────────────────────────────

  Widget _buildEntree(RhetoriqueColors rc, EntreeDico e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: rc.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: rc.border),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildEnTete(rc, e),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (e.viaForme != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: rc.gold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, size: 18, color: rc.gold),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            e.viaForme!,
                            style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14, fontStyle: FontStyle.italic, color: rc.ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                if (e.formes.isNotEmpty) ...[
                  _titreSection(rc, Icons.swap_horiz_rounded, 'Formes'),
                  const SizedBox(height: 8),
                  _buildFormes(rc, e),
                  const SizedBox(height: 18),
                ],
                _titreSection(rc, Icons.format_list_numbered_rounded, 'Définitions'),
                const SizedBox(height: 6),
                ...List.generate(e.sens.length, (i) => _buildSens(rc, i + 1, e.sens[i])),
                if (e.synonymes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _titreSection(rc, Icons.join_inner_rounded, 'Synonymes'),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: e.synonymes.map((s) => _puce(rc, s, () => _ouvrir(s))).toList()),
                ],
                if (e.antonymes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _titreSection(rc, Icons.compare_arrows_rounded, 'Contraires'),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: e.antonymes.map((s) => _puce(rc, s, () => _ouvrir(s))).toList()),
                ],
                if (e.etymologie != null) ...[
                  const SizedBox(height: 16),
                  _titreSection(rc, Icons.history_edu_rounded, 'Origine'),
                  const SizedBox(height: 6),
                  Text(
                    e.etymologie!,
                    style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14.5, height: 1.4, color: rc.ink.withValues(alpha: 0.85)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnTete(RhetoriqueColors rc, EntreeDico e) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [rc.navy, Color.lerp(rc.navy, Colors.black, 0.25)!],
        ),
        border: Border(bottom: BorderSide(color: rc.gold, width: 1.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  e.mot,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (e.ipa != null)
                  Text(
                    e.ipa!,
                    style: TextStyle(fontSize: 17, color: rc.goldLight, letterSpacing: 0.4),
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _badgeBlanc(rc, e.nature, plein: true),
                    if (e.genreLibelle != null) _badgeBlanc(rc, e.genreLibelle!),
                  ],
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Écouter la prononciation de ${e.mot}',
            child: IconButton(
              tooltip: 'Écouter',
              iconSize: 30,
              icon: Icon(Icons.volume_up_rounded, color: rc.goldLight),
              onPressed: () => _ecouter(e.mot),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badgeBlanc(RhetoriqueColors rc, String texte, {bool plein = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: plein ? rc.gold : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: rc.gold.withValues(alpha: plein ? 1 : 0.7)),
      ),
      child: Text(
        texte,
        style: TextStyle(
          fontFamily: AppTheme.fontTinos,
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
          color: plein ? rc.navy : Colors.white,
        ),
      ),
    );
  }

  Widget _buildFormes(RhetoriqueColors rc, EntreeDico e) {
    return Container(
      decoration: BoxDecoration(
        color: rc.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rc.border),
      ),
      child: Column(
        children: List.generate(e.formes.length, (i) {
          final f = e.formes[i];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: i == e.formes.length - 1 ? null : Border(bottom: BorderSide(color: rc.border.withValues(alpha: 0.6))),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    f.label,
                    style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, color: rc.ink.withValues(alpha: 0.7)),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        f.forme,
                        style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 16, fontWeight: FontWeight.bold, color: rc.primaryText),
                      ),
                      if (f.ipa != null && f.ipa != e.ipa)
                        Text(f.ipa!, style: TextStyle(fontSize: 13, color: rc.gold)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Écouter',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.volume_up_outlined, size: 18, color: rc.gold),
                  onPressed: () => _ecouter(f.forme),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSens(RhetoriqueColors rc, int numero, SensMot s) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            margin: const EdgeInsets.only(right: 10, top: 1),
            decoration: BoxDecoration(
              color: rc.navy,
              shape: BoxShape.circle,
              border: Border.all(color: rc.gold),
            ),
            child: Text(
              '$numero',
              style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      if (s.labels.isNotEmpty)
                        TextSpan(
                          text: '(${s.labels.join(', ')}) ',
                          style: TextStyle(fontStyle: FontStyle.italic, color: rc.gold, fontWeight: FontWeight.w600),
                        ),
                      TextSpan(text: s.definition),
                    ],
                  ),
                  style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 16, height: 1.4, color: rc.ink),
                ),
                if (s.exemple != null)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    decoration: BoxDecoration(
                      color: rc.surfaceElevated,
                      borderRadius: const BorderRadius.horizontal(right: Radius.circular(10)),
                      border: Border(left: BorderSide(color: rc.gold, width: 3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.exemple!,
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 15,
                            fontStyle: FontStyle.italic,
                            height: 1.4,
                            color: rc.ink.withValues(alpha: 0.9),
                          ),
                        ),
                        if (s.source != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '— ${s.source}',
                              style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 12.5, color: rc.gold),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _titreSection(RhetoriqueColors rc, IconData icone, String titre) {
    return Row(
      children: [
        Icon(icone, size: 18, color: rc.gold),
        const SizedBox(width: 6),
        Text(
          titre.toUpperCase(),
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 12.5,
            letterSpacing: 1.4,
            fontWeight: FontWeight.bold,
            color: rc.primaryText,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 1, color: rc.gold.withValues(alpha: 0.4))),
      ],
    );
  }

  Widget _puce(RhetoriqueColors rc, String texte, VoidCallback onTap) {
    return Material(
      color: rc.surfaceElevated,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: rc.border),
          ),
          child: Text(texte, style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14.5, color: rc.primaryText)),
        ),
      ),
    );
  }

  Widget _buildCredit(RhetoriqueColors rc) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        'Définitions issues du Wiktionnaire (licence CC BY-SA 4.0).',
        textAlign: TextAlign.center,
        style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 11.5, fontStyle: FontStyle.italic, color: rc.ink.withValues(alpha: 0.55)),
      ),
    );
  }
}
