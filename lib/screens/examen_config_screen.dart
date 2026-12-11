import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/examen_blanc.dart';
import '../models/lecon.dart';
import '../models/niveau.dart';
import '../services/data_service.dart';
import '../services/exam_generator_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';
import 'examen_screen.dart';

class ExamenConfigScreen extends StatefulWidget {
  final String? initialNiveauCode;

  const ExamenConfigScreen({super.key, this.initialNiveauCode});

  @override
  State<ExamenConfigScreen> createState() => _ExamenConfigScreenState();
}

class _ExamenConfigScreenState extends State<ExamenConfigScreen> {
  List<Niveau> _niveaux = [];
  bool _loading = true;
  late String _selectedNiveauCode;
  final Set<String> _selectedCompetences = {};
  int _nbQuestions = 15;
  int _dureeMinutes = 30;
  bool _includeProductionEcrite = false;

  @override
  void initState() {
    super.initState();
    _selectedNiveauCode = widget.initialNiveauCode ?? '3ac';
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

  void _launchExam(ExamenConfig config) {
    final niveau = _niveaux.firstWhere(
      (n) => n.code == config.niveauCode,
      orElse: () => _niveaux.first,
    );
    final questions = ExamGeneratorService.genererQuestions(
      niveau: niveau,
      config: config,
    );
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucune question disponible pour cette combinaison de filtres.'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExamenScreen(
          config: config,
          questions: questions,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final examService = Provider.of<ExamGeneratorService>(context);

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Examen blanc chronométré'),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: rc.gold))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'MODÈLES OFFICIELS PRÉDÉFINIS',
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.3,
                          color: rc.gold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildPresetCard(
                              rc: rc,
                              badge: '3ème AC',
                              titre: 'Examen régional 3AC',
                              details: '20 questions • 45 min • Sujet de rédaction',
                              onTap: () => _launchExam(ExamenConfig.regional3AC()),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildPresetCard(
                              rc: rc,
                              badge: '1ère Bac',
                              titre: 'Examen régional 1ère Bac',
                              details: '20 questions • 60 min • Production écrite',
                              onTap: () => _launchExam(ExamenConfig.regional1Bac()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildPresetCard(
                        rc: rc,
                        badge: '2ème Bac',
                        titre: 'Examen national 2ème Bac',
                        details: '20 questions • 2 h • Production écrite',
                        onTap: () => _launchExam(ExamenConfig.national2Bac()),
                      ),

                      const OrnamentDivider(symbol: '❦', width: 180),

                      Text(
                        'CONTRÔLE PERSONNALISÉ',
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.3,
                          color: rc.gold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Choix du niveau
                      _buildLabel(rc, '1. Niveau d’étude'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _niveaux.map((n) {
                          final sel = _selectedNiveauCode == n.code;
                          return ChoiceChip(
                            label: Text(n.nom),
                            selected: sel,
                            onSelected: (_) => setState(() => _selectedNiveauCode = n.code),
                            selectedColor: rc.navy,
                            backgroundColor: rc.card,
                            labelStyle: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                              color: sel ? Colors.white : rc.primaryText,
                            ),
                            side: BorderSide(color: sel ? rc.gold : rc.border),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Choix des compétences
                      _buildLabel(rc, '2. Compétences (laisser vide = toutes)'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: Competences.all.map((comp) {
                          final sel = _selectedCompetences.contains(comp);
                          return FilterChip(
                            label: Text(Competences.libelle(comp)),
                            selected: sel,
                            onSelected: (val) {
                              setState(() {
                                if (val) {
                                  _selectedCompetences.add(comp);
                                } else {
                                  _selectedCompetences.remove(comp);
                                }
                              });
                            },
                            selectedColor: rc.navy,
                            backgroundColor: rc.card,
                            checkmarkColor: rc.goldLight,
                            labelStyle: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              color: sel ? Colors.white : rc.primaryText,
                            ),
                            side: BorderSide(color: sel ? rc.gold : rc.border),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Nombre de questions & durée
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel(rc, '3. Questions'),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  children: [10, 15, 20].map((n) {
                                    final sel = _nbQuestions == n;
                                    return ChoiceChip(
                                      label: Text('$n'),
                                      selected: sel,
                                      onSelected: (_) => setState(() => _nbQuestions = n),
                                      selectedColor: rc.navy,
                                      backgroundColor: rc.card,
                                      labelStyle: TextStyle(
                                        color: sel ? Colors.white : rc.primaryText,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      side: BorderSide(color: sel ? rc.gold : rc.border),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel(rc, '4. Durée'),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  children: [15, 30, 45, 60].map((m) {
                                    final sel = _dureeMinutes == m;
                                    return ChoiceChip(
                                      label: Text('$m min'),
                                      selected: sel,
                                      onSelected: (_) => setState(() => _dureeMinutes = m),
                                      selectedColor: rc.navy,
                                      backgroundColor: rc.card,
                                      labelStyle: TextStyle(
                                        color: sel ? Colors.white : rc.primaryText,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      side: BorderSide(color: sel ? rc.gold : rc.border),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Inclure un sujet de production écrite (grille d’autoévaluation)',
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 14,
                            color: rc.ink,
                          ),
                        ),
                        activeThumbColor: rc.gold,
                        value: _includeProductionEcrite,
                        onChanged: (v) => setState(() => _includeProductionEcrite = v),
                      ),
                      const SizedBox(height: 14),

                      ElevatedButton.icon(
                        onPressed: () {
                          final niveau = _niveaux.firstWhere(
                            (n) => n.code == _selectedNiveauCode,
                            orElse: () => _niveaux.first,
                          );
                          _launchExam(
                            ExamenConfig(
                              titre: 'Contrôle blanc — ${niveau.nom}',
                              niveauCode: niveau.code,
                              niveauLibelle: niveau.nom,
                              competences: Set.of(_selectedCompetences),
                              nbQuestions: _nbQuestions,
                              dureeMinutes: _dureeMinutes,
                              includeProductionEcrite: _includeProductionEcrite,
                              sujetProductionEcrite: _includeProductionEcrite
                                  ? 'Rédigez un paragraphe structuré (10 à 15 lignes) présentant votre point de vue sur l’importance de la lecture et de la maîtrise de la langue française dans la réussite scolaire.'
                                  : null,
                            ),
                          );
                        },
                        icon: Icon(Icons.timer_outlined, color: rc.goldLight),
                        label: const Text(
                          'LANCER L’EXAMEN BLANC',
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: rc.navy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(color: rc.gold, width: 1.3),
                          ),
                        ),
                      ),

                      if (examService.history.isNotEmpty) ...[
                        const OrnamentDivider(symbol: '✦', width: 160),
                        Text(
                          'DERNIERS EXAMENS PASSÉS',
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            color: rc.gold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...examService.history.take(6).map((h) {
                          final col = h.noteSur20 >= 12
                              ? rc.success
                              : (h.noteSur20 >= 10 ? rc.warning : rc.error);
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: rc.card,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: rc.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        h.titre,
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontTinos,
                                          fontWeight: FontWeight.bold,
                                          color: rc.primaryText,
                                        ),
                                      ),
                                      Text(
                                        '${h.scoreBrut} / ${h.totalQuestions} bonnes réponses',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: rc.ink.withValues(alpha: 0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: rc.surfaceElevated,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: col, width: 1.4),
                                  ),
                                  child: Text(
                                    '${h.noteSur20.toStringAsFixed(1)} / 20',
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontTinos,
                                      fontWeight: FontWeight.bold,
                                      color: col,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildLabel(RhetoriqueColors rc, String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: AppTheme.fontTinos,
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: rc.primaryText,
      ),
    );
  }

  Widget _buildPresetCard({
    required RhetoriqueColors rc,
    required String badge,
    required String titre,
    required String details,
    required VoidCallback onTap,
  }) {
    return Material(
      color: rc.navy,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: rc.gold, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: rc.gold.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: rc.goldLight,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                titre,
                style: const TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                details,
                style: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
