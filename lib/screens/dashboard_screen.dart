import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/niveau.dart';
import '../services/data_service.dart';
import '../services/error_notebook_service.dart';
import '../services/exam_generator_service.dart';
import '../services/gamification_service.dart';
import '../services/pdf_export_service.dart';
import '../services/stats_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/circular_progress_gold.dart';
import '../widgets/competence_radar_chart.dart';
import '../widgets/ornament_divider.dart';
import '../widgets/score_evolution_chart.dart';
import 'lecon_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Niveau> _niveaux = [];
  bool _loading = true;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = Provider.of<DataService>(context, listen: false);
    final list = await data.getTousNiveaux();
    if (mounted) {
      setState(() {
        _niveaux = list;
        _loading = false;
      });
    }
  }

  Future<void> _exportBilan(StatsSnapshot stats) async {
    final errors = Provider.of<ErrorNotebookService>(context, listen: false).allErrors;
    setState(() => _exporting = true);
    try {
      await PdfExportService.exportBilanEleveToPdf(stats: stats, erreurs: errors);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l’export du bilan : $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final storage = Provider.of<StorageService>(context);
    final examService = Provider.of<ExamGeneratorService>(context);
    final gamif = Provider.of<GamificationService>(context);

    final stats = _loading
        ? null
        : StatsService.compute(
            niveaux: _niveaux,
            storage: storage,
            examService: examService,
            gamification: gamif,
          );

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          if (stats != null)
            IconButton(
              tooltip: 'Exporter mon bilan PDF',
              onPressed: _exporting ? null : () => _exportBilan(stats),
              icon: _exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Icon(Icons.picture_as_pdf_outlined, color: rc.goldLight),
            ),
        ],
      ),
      body: _loading || stats == null
          ? Center(child: CircularProgressIndicator(color: rc.gold))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 740),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // KPIs en haut
                      Row(
                        children: [
                          Expanded(child: _kpiCard(rc, '${stats.moyenneGlobalePct.toInt()} %', 'Réussite globale')),
                          const SizedBox(width: 8),
                          Expanded(child: _kpiCard(rc, '${stats.totalLeconsValidees}/${stats.totalLecons}', 'Leçons validées')),
                          const SizedBox(width: 8),
                          Expanded(child: _kpiCard(rc, '🔥 ${stats.streakActuel} j', 'Série active')),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Radar par compétence
                      _sectionTitle(rc, 'PROFIL PAR COMPÉTENCE'),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: rc.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: rc.border),
                        ),
                        child: Column(
                          children: [
                            CompetenceRadarChart(stats: stats.parCompetence, size: 250),
                            const Divider(height: 20),
                            ...stats.parCompetence.map((c) => Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 135,
                                        child: Text(
                                          c.libelle,
                                          style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13, color: rc.primaryText, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: c.pourcentage / 100.0,
                                            backgroundColor: rc.border.withValues(alpha: 0.45),
                                            valueColor: AlwaysStoppedAnimation<Color>(rc.gold),
                                            minHeight: 7,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      SizedBox(
                                        width: 40,
                                        child: Text(
                                          '${c.pourcentage.toInt()}%',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: rc.primaryText),
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                          ],
                        ),
                      ),

                      const OrnamentDivider(symbol: '✦', width: 160),

                      // Points forts / Points faibles
                      _sectionTitle(rc, 'POINTS FORTS & POINTS À RENFORCER'),
                      const SizedBox(height: 8),
                      if (stats.pointsForts.isEmpty && stats.pointsFaibles.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: rc.card,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: rc.border),
                          ),
                          child: Text(
                            'Terminez quelques exercices pour identifier automatiquement vos 3 points forts et vos 3 notions à réviser en priorité.',
                            style: TextStyle(fontFamily: AppTheme.fontTinos, fontStyle: FontStyle.italic, color: rc.ink.withValues(alpha: 0.78)),
                          ),
                        )
                      else ...[
                        if (stats.pointsForts.isNotEmpty) ...[
                          Text('Points forts', style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.success)),
                          const SizedBox(height: 6),
                          ...stats.pointsForts.map((n) => _notionRow(rc, n, isWeak: false)),
                          const SizedBox(height: 10),
                        ],
                        if (stats.pointsFaibles.isNotEmpty) ...[
                          Text('À réviser en priorité', style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.error)),
                          const SizedBox(height: 6),
                          ...stats.pointsFaibles.map((n) => _notionRow(rc, n, isWeak: true)),
                        ],
                      ],

                      const OrnamentDivider(symbol: '❦', width: 160),

                      // Évolution sur 30 jours
                      _sectionTitle(rc, 'ÉVOLUTION SUR LES 30 DERNIERS JOURS'),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: rc.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: rc.border),
                        ),
                        child: ScoreEvolutionChart(points: stats.evolution30Jours),
                      ),

                      const SizedBox(height: 18),

                      // Avancement par niveau (anneaux dorés)
                      _sectionTitle(rc, 'AVANCEMENT PAR NIVEAU'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: stats.parNiveau.map((nc) {
                          return Container(
                            width: 125,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: rc.card,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: rc.border),
                            ),
                            child: Column(
                              children: [
                                CircularProgressGold(percentage: nc.pourcentage, size: 52),
                                const SizedBox(height: 6),
                                Text(
                                  nc.niveau.code.toUpperCase(),
                                  style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.primaryText),
                                ),
                                Text(
                                  '${nc.leconsValidees}/${nc.totalLecons} leçons',
                                  style: TextStyle(fontSize: 11, color: rc.ink.withValues(alpha: 0.7)),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      ElevatedButton.icon(
                        onPressed: _exporting ? null : () => _exportBilan(stats),
                        icon: Icon(Icons.picture_as_pdf_outlined, color: rc.goldLight),
                        label: const Text('EXPORTER MON BILAN COMPLET EN PDF'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: rc.navy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _sectionTitle(RhetoriqueColors rc, String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: AppTheme.fontTinos,
        fontSize: 12.5,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        color: rc.gold,
      ),
    );
  }

  Widget _kpiCard(RhetoriqueColors rc, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: rc.navy,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rc.gold, width: 1.2),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: rc.goldLight,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 11.5,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _notionRow(RhetoriqueColors rc, NotionPerformance n, {required bool isWeak}) {
    final col = isWeak ? rc.error : rc.success;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: rc.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: col.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.lecon.titre,
                  style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.primaryText),
                ),
                Text(
                  '${n.niveauCode.toUpperCase()} • ${n.pourcentage.toInt()} % (${n.score}/${n.total})',
                  style: TextStyle(fontSize: 12, color: col, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          if (isWeak)
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LeconScreen(lecon: n.lecon)),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: rc.primaryText,
                side: BorderSide(color: rc.gold),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
              child: const Text('Réviser', style: TextStyle(fontSize: 12.5)),
            ),
        ],
      ),
    );
  }
}
