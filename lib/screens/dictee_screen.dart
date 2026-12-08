import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/dictees_data.dart';
import '../models/dictionnaire.dart';
import '../services/dictee_engine.dart';
import '../services/gamification_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';

class DicteeScreen extends StatefulWidget {
  const DicteeScreen({super.key});

  @override
  State<DicteeScreen> createState() => _DicteeScreenState();
}

class _DicteeScreenState extends State<DicteeScreen> {
  String _niveauFilter = 'all';
  Dictee? _activeDictee;
  int _phraseIndex = 0;
  bool _annoncePonctuation = true;
  final TextEditingController _inputCtrl = TextEditingController();
  DicteeResult? _result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TtsService>(context, listen: false).init();
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _openDictee(Dictee d) {
    Provider.of<TtsService>(context, listen: false).stop();
    setState(() {
      _activeDictee = d;
      _phraseIndex = 0;
      _inputCtrl.clear();
      _result = null;
    });
  }

  Future<void> _lireTexte(String text) async {
    final tts = Provider.of<TtsService>(context, listen: false);
    final spoken = _annoncePonctuation ? TtsService.preparerTextePourDictee(text) : text;
    final ok = await tts.speak(spoken);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tts.statusMessage ?? 'Synthèse vocale française indisponible sur cet appareil.',
          ),
        ),
      );
    }
  }

  Future<void> _corriger() async {
    final d = _activeDictee;
    if (d == null) return;
    await Provider.of<TtsService>(context, listen: false).stop();
    final res = DicteeEngine.corriger(
      texteAttendu: d.texte,
      texteEleve: _inputCtrl.text,
    );
    if (mounted) {
      await Provider.of<GamificationService>(context, listen: false).recordActivity();
      setState(() => _result = res);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final tts = Provider.of<TtsService>(context);

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: Text(_activeDictee?.titre ?? 'Dictée audio interactive'),
        leading: _activeDictee != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  tts.stop();
                  setState(() {
                    _activeDictee = null;
                    _result = null;
                  });
                },
              )
            : null,
      ),
      body: _activeDictee == null
          ? _buildCatalog(rc, tts)
          : _buildPracticeView(rc, tts, _activeDictee!),
    );
  }

  Widget _buildCatalog(RhetoriqueColors rc, TtsService tts) {
    final filtered = _niveauFilter == 'all'
        ? kDicteesPreparees
        : kDicteesPreparees.where((d) => d.niveauCode == _niveauFilter).toList();

    return Column(
      children: [
        if (!tts.isAvailable && tts.statusMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: rc.warning.withValues(alpha: 0.16),
            child: Text(
              '⚠️ ${tts.statusMessage}',
              style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 12.5, color: rc.ink),
            ),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              for (final item in const [
                ('all', 'Tous'),
                ('1ac', '1AC'),
                ('2ac', '2AC'),
                ('3ac', '3AC'),
                ('tc', 'Tronc Commun'),
                ('1bac', '1ère Bac'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(item.$2),
                    selected: _niveauFilter == item.$1,
                    onSelected: (_) => setState(() => _niveauFilter = item.$1),
                    selectedColor: rc.navy,
                    backgroundColor: rc.card,
                    labelStyle: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontWeight: _niveauFilter == item.$1 ? FontWeight.bold : FontWeight.normal,
                      color: _niveauFilter == item.$1 ? Colors.white : rc.primaryText,
                    ),
                    side: BorderSide(color: _niveauFilter == item.$1 ? rc.gold : rc.border),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: filtered.length,
            itemBuilder: (context, i) {
              final d = filtered[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: rc.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _openDictee(d),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: rc.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: rc.navy,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: rc.gold),
                            ),
                            child: Icon(Icons.headphones_outlined, color: rc.goldLight),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.titre,
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: rc.primaryText,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${d.niveauLibelle} • ${d.notions.join(' · ')}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12, color: rc.ink.withValues(alpha: 0.75)),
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
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPracticeView(RhetoriqueColors rc, TtsService tts, Dictee d) {
    final phrases = TtsService.decouperEnPhrases(d.texte);
    final currentPhrase = phrases.isNotEmpty ? phrases[_phraseIndex.clamp(0, phrases.length - 1)] : d.texte;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Panneau de contrôle audio
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: rc.navy,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: rc.gold, width: 1.3),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Phrase ${_phraseIndex + 1} / ${phrases.length}',
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontWeight: FontWeight.bold,
                            color: rc.goldLight,
                          ),
                        ),
                        SegmentedButton<TtsSpeed>(
                          segments: const [
                            ButtonSegment(value: TtsSpeed.lente, label: Text('Lente', style: TextStyle(fontSize: 11.5))),
                            ButtonSegment(value: TtsSpeed.normale, label: Text('Normale', style: TextStyle(fontSize: 11.5))),
                          ],
                          selected: {tts.speed},
                          onSelectionChanged: (s) => tts.setSpeed(s.first),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _lireTexte(currentPhrase),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Lire cette phrase'),
                          style: ElevatedButton.styleFrom(backgroundColor: rc.gold, foregroundColor: Colors.white),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _lireTexte(d.texte),
                          icon: Icon(Icons.volume_up_outlined, color: rc.goldLight),
                          label: const Text('Tout lire', style: TextStyle(color: Colors.white)),
                          style: OutlinedButton.styleFrom(side: BorderSide(color: rc.goldLight)),
                        ),
                        if (tts.isSpeaking)
                          OutlinedButton.icon(
                            onPressed: () => tts.stop(),
                            icon: const Icon(Icons.stop, color: Colors.white),
                            label: const Text('Stop', style: TextStyle(color: Colors.white)),
                            style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white54)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: _phraseIndex > 0 ? () => setState(() => _phraseIndex--) : null,
                          icon: const Icon(Icons.skip_previous, color: Colors.white70),
                          label: const Text('Précédente', style: TextStyle(color: Colors.white70)),
                        ),
                        TextButton.icon(
                          onPressed: _phraseIndex < phrases.length - 1 ? () => setState(() => _phraseIndex++) : null,
                          icon: const Icon(Icons.skip_next, color: Colors.white70),
                          label: const Text('Suivante', style: TextStyle(color: Colors.white70)),
                        ),
                      ],
                    ),
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: rc.gold,
                      value: _annoncePonctuation,
                      onChanged: (v) => setState(() => _annoncePonctuation = v ?? true),
                      title: const Text(
                        'Annoncer la ponctuation à voix haute (virgule, point…)',
                        style: TextStyle(fontSize: 12.5, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Zone de saisie de la dictée
              Text(
                'VOTRE DICTÉE',
                style: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: rc.gold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _inputCtrl,
                maxLines: 6,
                style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 16, color: rc.ink, height: 1.5),
                decoration: InputDecoration(
                  hintText: 'Écrivez la dictée ici en soignant les accents et les accords…',
                  hintStyle: TextStyle(color: rc.ink.withValues(alpha: 0.45)),
                  filled: true,
                  fillColor: rc.surfaceElevated,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: rc.gold, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              ElevatedButton.icon(
                onPressed: _corriger,
                icon: Icon(Icons.spellcheck_rounded, color: rc.goldLight),
                label: const Text(
                  'CORRIGER MA DICTÉE (MOT PAR MOT)',
                  style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: rc.navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),

              if (_result != null) ...[
                const OrnamentDivider(symbol: '❦', width: 160),
                _buildCorrectionPanel(rc, _result!, d),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCorrectionPanel(RhetoriqueColors rc, DicteeResult res, Dictee d) {
    final scoreColor = res.noteSur20 >= 14
        ? rc.success
        : (res.noteSur20 >= 10 ? rc.warning : rc.error);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: rc.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scoreColor, width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Note : ${res.noteSur20.toStringAsFixed(1)} / 20',
                style: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: scoreColor,
                ),
              ),
              Text(
                '${res.nbMotsJustes}/${res.nbMotsAttendus} mots justes',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: rc.primaryText),
              ),
            ],
          ),
          if (res.compteursFautes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: res.compteursFautes.entries
                  .map((e) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: rc.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: rc.error.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          '${e.key.libelle} : ${e.value}',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: rc.error),
                        ),
                      ))
                  .toList(),
            ),
          ],
          const Divider(height: 22),
          Wrap(
            spacing: 6,
            runSpacing: 8,
            children: res.mots.map((m) {
              if (m.estCorrect) {
                return Text(
                  m.attendu ?? '',
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 15.5,
                    color: rc.success,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: rc.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: rc.error.withValues(alpha: 0.55)),
                ),
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14.5),
                    children: [
                      if (m.saisi != null)
                        TextSpan(
                          text: '${m.saisi} ',
                          style: TextStyle(
                            color: rc.error,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      if (m.attendu != null)
                        TextSpan(
                          text: m.attendu!,
                          style: TextStyle(
                            color: rc.primaryText,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Text(
            'Texte original : ${d.texte}',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 13.5,
              fontStyle: FontStyle.italic,
              color: rc.ink.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }
}
