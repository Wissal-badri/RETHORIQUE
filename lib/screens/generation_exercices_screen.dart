import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/lecon.dart';
import '../models/niveau.dart';
import '../services/data_service.dart';
import '../services/generateur_exercices_service.dart';
import '../services/pdf_export_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'exercice_screen.dart';

/// Génération de séries d'exercices (pour le professeur) : choix des niveaux,
/// des compétences, du nombre de séries et d'exercices par série, puis
/// export PDF (avec corrigé) ou réalisation directe dans l'application.
class GenerationExercicesScreen extends StatefulWidget {
  const GenerationExercicesScreen({super.key});

  @override
  State<GenerationExercicesScreen> createState() => _GenerationExercicesScreenState();
}

class _GenerationExercicesScreenState extends State<GenerationExercicesScreen> {
  static const _competencesProposees = [
    Competences.grammaire,
    Competences.conjugaison,
    Competences.orthographe,
    Competences.lexique,
    Competences.lectureComprehension,
    Competences.litterature,
    Competences.style,
    Competences.productionEcrite,
  ];

  List<Niveau>? _niveaux;
  final Set<String> _niveauxChoisis = {};
  final Set<String> _competences = {};
  int _nbSeries = 200;
  int _exercicesParSerie = 8;
  int _questionsParExercice = 4;
  bool _conjugaison = true;
  bool _corrige = true;
  int _graine = Random().nextInt(900000) + 100000;
  List<SerieExercices>? _series;
  bool _enCours = false;
  late final TextEditingController _seriesCtrl = TextEditingController(text: '$_nbSeries');

  @override
  void initState() {
    super.initState();
    final pref = Provider.of<StorageService>(context, listen: false).preferredLevelCode;
    if (pref != null) _niveauxChoisis.add(pref);
    _charger();
  }

  @override
  void dispose() {
    _seriesCtrl.dispose();
    super.dispose();
  }

  Future<void> _charger() async {
    final ds = Provider.of<DataService>(context, listen: false);
    final niveaux = await ds.getTousNiveaux();
    if (!mounted) return;
    setState(() {
      _niveaux = niveaux;
      if (_niveauxChoisis.isEmpty && niveaux.isNotEmpty) _niveauxChoisis.add(niveaux.first.code);
    });
  }

  int get _banque => _niveaux == null
      ? 0
      : GenerateurExercicesService.tailleBanque(_niveaux!, _niveauxChoisis.toList(), _competences);

  Future<void> _generer({bool nouveauTirage = false}) async {
    if (_niveaux == null || _niveauxChoisis.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _enCours = true;
      if (nouveauTirage) _graine = Random().nextInt(900000) + 100000;
    });
    await Future<void>.delayed(const Duration(milliseconds: 30));
    final series = GenerateurExercicesService.genererSeries(
      _niveaux!,
      ConfigGeneration(
        niveaux: DataService.codesNiveaux.where(_niveauxChoisis.contains).toList(),
        competences: _competences,
        nbSeries: _nbSeries,
        exercicesParSerie: _exercicesParSerie,
        questionsParExercice: _questionsParExercice,
        inclureConjugaison: _conjugaison,
        graine: _graine,
      ),
    );
    if (!mounted) return;
    setState(() {
      _series = series;
      _enCours = false;
    });
    if (series.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Aucun exercice ne correspond à ces critères. Ajoutez un niveau ou une compétence.'),
      ));
    }
  }

  Future<void> _exporter(List<SerieExercices> series, String titre) async {
    final progression = ValueNotifier<(double, String)>((0, 'Préparation…'));
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Création du PDF'),
          content: ValueListenableBuilder<(double, String)>(
            valueListenable: progression,
            builder: (_, v, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(value: v.$1),
                const SizedBox(height: 12),
                Text(v.$2),
              ],
            ),
          ),
        ),
      ),
    );
    var dialogueOuvert = true;
    void fermer() {
      if (dialogueOuvert && mounted) {
        dialogueOuvert = false;
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    try {
      await PdfExportService.exportSeriesExercicesToPdf(
        series: series.map((s) => s.lecon).toList(),
        titre: titre,
        includeCorrige: _corrige,
        onProgress: (p, m) {
          progression.value = (p, m);
          if (p >= 1.0) fermer();
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export impossible : $e')));
      }
    } finally {
      fermer();
      progression.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text(
          'Génération d’exercices',
          style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: _niveaux == null
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  sliver: SliverList.list(children: _buildReglages(rc)),
                ),
                if (_series != null && _series!.isNotEmpty) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    sliver: SliverToBoxAdapter(child: _buildResume(rc)),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    sliver: SliverList.builder(
                      itemCount: _series!.length,
                      itemBuilder: (context, i) => _buildSerieTile(rc, _series![i]),
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _titre(RhetoriqueColors rc, String texte) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Text(
          texte,
          style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 16, fontWeight: FontWeight.bold, color: rc.primaryText),
        ),
      );

  List<Widget> _buildReglages(RhetoriqueColors rc) {
    final texte = TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14, color: rc.ink);
    return [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: rc.navy,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: rc.gold, width: 1.2),
        ),
        child: Row(
          children: [
            Icon(Icons.auto_awesome_motion_outlined, color: rc.goldLight, size: 30),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Créez en un instant des séries d’exercices variées, à faire dans l’application ou à imprimer avec leur corrigé.',
                style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14, color: Colors.white, height: 1.3),
              ),
            ),
          ],
        ),
      ),
      _titre(rc, 'Niveaux (un ou plusieurs)'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final n in _niveaux!)
            FilterChip(
              key: Key('niveau_${n.code}'),
              label: Text(GenerateurExercicesService.libellesNiveaux[n.code] ?? n.nom),
              selected: _niveauxChoisis.contains(n.code),
              onSelected: (v) => setState(() {
                v ? _niveauxChoisis.add(n.code) : _niveauxChoisis.remove(n.code);
                _series = null;
              }),
            ),
        ],
      ),
      _titre(rc, 'Compétences'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ChoiceChip(
            label: const Text('Toutes'),
            selected: _competences.isEmpty,
            onSelected: (_) => setState(() {
              _competences.clear();
              _series = null;
            }),
          ),
          for (final c in _competencesProposees)
            FilterChip(
              label: Text(Competences.libelle(c)),
              selected: _competences.contains(c),
              onSelected: (v) => setState(() {
                v ? _competences.add(c) : _competences.remove(c);
                _series = null;
              }),
            ),
        ],
      ),
      _titre(rc, 'Nombre de séries'),
      Row(
        children: [
          SizedBox(
            width: 92,
            child: TextField(
              key: const Key('champ_nb_series'),
              controller: _seriesCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
              decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
              onChanged: (v) => setState(() {
                _nbSeries = (int.tryParse(v) ?? 1).clamp(1, 1000);
                _series = null;
              }),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              spacing: 6,
              children: [
                for (final n in const [10, 50, 100, 200, 500])
                  ActionChip(
                    label: Text('$n'),
                    onPressed: () => setState(() {
                      _nbSeries = n;
                      _seriesCtrl.text = '$n';
                      _series = null;
                    }),
                  ),
              ],
            ),
          ),
        ],
      ),
      Text('De 1 à 1 000 séries.', style: texte.copyWith(fontSize: 12, color: rc.ink.withValues(alpha: 0.7))),
      _titre(rc, 'Exercices par série : $_exercicesParSerie'),
      Slider(
        value: _exercicesParSerie.toDouble(),
        min: 2,
        max: 15,
        divisions: 13,
        label: '$_exercicesParSerie',
        onChanged: (v) => setState(() {
          _exercicesParSerie = v.round();
          _series = null;
        }),
      ),
      _titre(rc, 'Questions par exercice : $_questionsParExercice'),
      Slider(
        value: _questionsParExercice.toDouble(),
        min: 2,
        max: 8,
        divisions: 6,
        label: '$_questionsParExercice',
        onChanged: (v) => setState(() {
          _questionsParExercice = v.round();
          _series = null;
        }),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Ajouter des exercices de conjugaison générés', style: texte),
        subtitle: Text('Verbes et temps tirés au hasard selon le niveau', style: texte.copyWith(fontSize: 12)),
        value: _conjugaison,
        onChanged: (v) => setState(() {
          _conjugaison = v;
          _series = null;
        }),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Inclure le corrigé dans le PDF', style: texte),
        value: _corrige,
        onChanged: (v) => setState(() => _corrige = v),
      ),
      const SizedBox(height: 6),
      Text(
        _niveauxChoisis.isEmpty
            ? 'Choisissez au moins un niveau.'
            : 'Banque disponible : $_banque questions${_conjugaison ? ' + conjugaison illimitée' : ''}.',
        style: texte.copyWith(fontSize: 13, fontStyle: FontStyle.italic),
      ),
      const SizedBox(height: 10),
      FilledButton.icon(
        key: const Key('bouton_generer'),
        style: FilledButton.styleFrom(
          backgroundColor: rc.buttonBg,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onPressed: _enCours || _niveauxChoisis.isEmpty ? null : () => _generer(nouveauTirage: _series != null),
        icon: _enCours
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Icon(Icons.auto_awesome),
        label: Text(
          _series == null ? 'Générer $_nbSeries séries de $_exercicesParSerie exercices' : 'Nouveau tirage',
          style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    ];
  }

  Widget _buildResume(RhetoriqueColors rc) {
    final series = _series!;
    final nbEx = series.fold<int>(0, (s, e) => s + e.exercices.length);
    final nbQ = series.fold<int>(0, (s, e) => s + e.nbQuestions);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: rc.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: rc.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${series.length} séries • $nbEx exercices • $nbQ questions',
            key: const Key('resume_generation'),
            style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 16, fontWeight: FontWeight.bold, color: rc.primaryText),
          ),
          const SizedBox(height: 4),
          Text(
            'Tirage n° $_graine. Touchez une série pour la faire ou l’imprimer seule.',
            style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13, color: rc.ink),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _exporter(series, 'Séries d’exercices (${series.length})'),
            icon: Icon(Icons.picture_as_pdf_outlined, color: rc.gold),
            label: Text(
              'Exporter les ${series.length} séries en PDF',
              style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.primaryText),
            ),
          ),
          if (series.length > 100)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Un gros PDF peut prendre une à deux minutes à créer sur le téléphone.',
                style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 12, fontStyle: FontStyle.italic, color: rc.ink),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSerieTile(RhetoriqueColors rc, SerieExercices serie) {
    final types = serie.exercices.map((e) => e.titre.split(' — ').last).toSet().join(', ');
    return Card(
      color: rc.card,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: rc.border)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: rc.navy,
          child: Text('${serie.numero}', style: TextStyle(color: rc.goldLight, fontSize: 13, fontWeight: FontWeight.bold)),
        ),
        title: Text(
          serie.lecon.titre,
          style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.primaryText),
        ),
        subtitle: Text(
          '${serie.exercices.length} exercices • ${serie.nbQuestions} questions\n$types',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 12.5, color: rc.ink),
        ),
        isThreeLine: true,
        trailing: Icon(Icons.chevron_right, color: rc.gold),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SerieDetailScreen(
              serie: serie,
              onExport: () => _exporter([serie], 'Série ${serie.numero}'),
            ),
          ),
        ),
      ),
    );
  }
}

/// Détail d'une série : liste de ses exercices, à faire un par un, et export PDF.
class SerieDetailScreen extends StatelessWidget {
  final SerieExercices serie;
  final Future<void> Function() onExport;

  const SerieDetailScreen({super.key, required this.serie, required this.onExport});

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final Lecon lecon = serie.lecon;
    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: Text(
          lecon.titre,
          style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Exporter cette série en PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () async {
              Navigator.pop(context);
              await onExport();
            },
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        itemCount: lecon.exercices.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final ex = lecon.exercices[i];
          return Card(
            color: rc.card,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: rc.border)),
            child: ListTile(
              title: Text(
                ex.titre,
                style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.primaryText),
              ),
              subtitle: Text(
                '${ex.questions.length} question${ex.questions.length > 1 ? 's' : ''} • ${ex.consigne}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 12.5, color: rc.ink),
              ),
              trailing: Icon(Icons.play_circle_outline, color: rc.gold),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ExerciceScreen(lecon: lecon, exerciceIndex: i)),
              ),
            ),
          );
        },
      ),
    );
  }
}
