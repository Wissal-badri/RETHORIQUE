import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/examen_blanc.dart';
import '../models/lecon.dart';
import '../services/exam_generator_service.dart';
import '../services/gamification_service.dart';
import '../services/pdf_export_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';

class ExamenResultScreen extends StatefulWidget {
  final ExamenResult result;
  final bool autoSubmitted;

  const ExamenResultScreen({
    super.key,
    required this.result,
    this.autoSubmitted = false,
  });

  @override
  State<ExamenResultScreen> createState() => _ExamenResultScreenState();
}

class _ExamenResultScreenState extends State<ExamenResultScreen> {
  bool _exportingPdf = false;
  bool _showDetails = false;
  final Map<int, bool> _autoEvalChecks = {
    0: false,
    1: false,
    2: false,
    3: false,
  };

  static const _autoEvalCriteria = [
    'J’ai respecté le sujet et le type de texte demandé (plan clair : introduction, développement, conclusion).',
    'J’ai utilisé des connecteurs logiques et organisé mes paragraphes avec cohérence.',
    'J’ai vérifié la conjugaison, les accords (sujet-verbe, participe passé) et l’orthographe.',
    'J’ai soigné le vocabulaire et la ponctuation.',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _recordOutcome());
  }

  Future<void> _recordOutcome() async {
    final examService = Provider.of<ExamGeneratorService>(context, listen: false);
    final gamif = Provider.of<GamificationService>(context, listen: false);
    await examService.saveResult(widget.result);
    await gamif.recordActivity(passedExam: widget.result.estReussi);
  }

  Future<void> _exportPdf() async {
    setState(() => _exportingPdf = true);
    try {
      await PdfExportService.exportExamenToPdf(widget.result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l’export PDF : $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exportingPdf = false);
    }
  }

  String _formatDuration(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final res = widget.result;
    final scoreColor = res.noteSur20 >= 14
        ? rc.success
        : (res.noteSur20 >= 10 ? rc.warning : rc.error);

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Bilan de l’examen blanc'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Exporter sujet + corrigé (PDF)',
            onPressed: _exportingPdf ? null : _exportPdf,
            icon: _exportingPdf
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Icon(Icons.picture_as_pdf_outlined, color: rc.goldLight),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.autoSubmitted)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: rc.warning.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: rc.warning),
                    ),
                    child: Text(
                      '⏱ Temps écoulé : votre copie a été remise automatiquement.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.warning),
                    ),
                  ),

                // Carte note /20
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 18),
                  decoration: BoxDecoration(
                    color: rc.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: scoreColor, width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(
                        res.config.titre,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: rc.primaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${res.noteSur20.toStringAsFixed(1)} / 20',
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 44,
                          fontWeight: FontWeight.bold,
                          color: scoreColor,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: scoreColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          'Mention : ${res.mention}',
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontWeight: FontWeight.bold,
                            color: scoreColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${res.scoreBrut} / ${res.totalQuestions} bonnes réponses • Durée : ${_formatDuration(res.dureeUtiliseeSecondes)}',
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 13.5,
                          color: rc.ink.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Détail par compétence
                Text(
                  'DÉTAIL PAR COMPÉTENCE',
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: rc.gold,
                  ),
                ),
                const SizedBox(height: 10),
                ...res.parCompetence.values.map((cs) {
                  final col = cs.pourcentage >= 75
                      ? rc.success
                      : (cs.pourcentage >= 50 ? rc.warning : rc.error);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: rc.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: rc.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              Competences.libelle(cs.competence),
                              style: TextStyle(
                                fontFamily: AppTheme.fontTinos,
                                fontWeight: FontWeight.bold,
                                color: rc.primaryText,
                              ),
                            ),
                            Text(
                              '${cs.correct} / ${cs.total} (${cs.pourcentage.toInt()} %)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: col),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: cs.total > 0 ? cs.correct / cs.total : 0,
                            backgroundColor: rc.border.withValues(alpha: 0.45),
                            valueColor: AlwaysStoppedAnimation<Color>(col),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                // Sujet de production écrite & autoévaluation
                if (res.config.includeProductionEcrite && res.config.sujetProductionEcrite != null) ...[
                  const OrnamentDivider(symbol: '✒', width: 160),
                  Text(
                    'PRODUCTION ÉCRITE & AUTOÉVALUATION',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: rc.gold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: rc.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: rc.gold),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          res.config.sujetProductionEcrite!,
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 14.5,
                            fontStyle: FontStyle.italic,
                            color: rc.ink,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...List.generate(_autoEvalCriteria.length, (i) {
                          return CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            activeColor: rc.gold,
                            value: _autoEvalChecks[i] ?? false,
                            onChanged: (v) => setState(() => _autoEvalChecks[i] = v ?? false),
                            title: Text(
                              _autoEvalCriteria[i],
                              style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13, color: rc.ink),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Bouton afficher/masquer correction détaillée
                OutlinedButton.icon(
                  onPressed: () => setState(() => _showDetails = !_showDetails),
                  icon: Icon(_showDetails ? Icons.expand_less : Icons.expand_more, color: rc.primaryText),
                  label: Text(
                    _showDetails ? 'Masquer la correction détaillée' : 'Voir la correction détaillée (${res.details.length} questions)',
                    style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.primaryText),
                  ),
                ),

                if (_showDetails) ...[
                  const SizedBox(height: 12),
                  ...res.details.asMap().entries.map((e) {
                    final d = e.value;
                    final ok = d.estCorrect;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: rc.surfaceElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: ok ? rc.success.withValues(alpha: 0.6) : rc.error.withValues(alpha: 0.6)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${e.key + 1}. ${d.item.question.enonce}',
                            style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.ink),
                          ),
                          const SizedBox(height: 6),
                          if (!ok)
                            Text(
                              '❌ Votre réponse : ${d.reponseEleveAffichee}',
                              style: TextStyle(fontSize: 13, color: rc.error, fontStyle: FontStyle.italic),
                            ),
                          Text(
                            '✅ Bonne réponse : ${d.bonneReponseAffichee}',
                            style: TextStyle(fontSize: 13, color: rc.success, fontWeight: FontWeight.bold),
                          ),
                          if (d.item.question.explication.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              '💡 ${d.item.question.explication}',
                              style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 12.5, color: rc.ink.withValues(alpha: 0.85)),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                ],

                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: _exportingPdf ? null : _exportPdf,
                  icon: Icon(Icons.picture_as_pdf_outlined, color: rc.goldLight),
                  label: const Text('EXPORTER SUJET & CORRIGÉ EN PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: rc.navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('RETOUR'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
