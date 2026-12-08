import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/examen_blanc.dart';
import '../models/gamification.dart';
import '../models/lecon.dart';
import '../services/data_service.dart';
import '../services/error_notebook_service.dart';
import '../services/exam_generator_service.dart';
import '../services/gamification_service.dart';
import '../theme/app_theme.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  DailyChallenge? _challenge;
  bool _loading = true;
  bool _submitted = false;
  ExamenResult? _result;

  final Map<int, dynamic> _reponses = {};
  final Map<int, TextEditingController> _textCtrls = {};
  final Map<int, Map<String, String>> _associations = {};
  final Map<int, List<String>> _ordres = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final data = Provider.of<DataService>(context, listen: false);
    final errors = Provider.of<ErrorNotebookService>(context, listen: false);
    final gamif = Provider.of<GamificationService>(context, listen: false);

    final niveaux = await data.getTousNiveaux();
    final challenge = gamif.buildDailyChallenge(
      niveaux: niveaux,
      errorNotebook: errors,
    );

    for (int i = 0; i < challenge.questions.length; i++) {
      final item = challenge.questions[i];
      if (item.exerciceType == 'trous' || item.exerciceType == 'transformation') {
        final ctrl = TextEditingController();
        ctrl.addListener(() {
          if (!mounted) return;
          setState(() {
            final t = ctrl.text.trim();
            if (t.isNotEmpty) {
              _reponses[i] = t;
            } else {
              _reponses.remove(i);
            }
          });
        });
        _textCtrls[i] = ctrl;
      } else if (item.exerciceType == 'remise_en_ordre') {
        final elems = List<String>.from(item.question.elements ?? []);
        _ordres[i] = elems;
        if (elems.isNotEmpty) _reponses[i] = List<String>.from(elems);
      }
    }

    if (mounted) {
      setState(() {
        _challenge = challenge;
        _loading = false;
      });
    }
  }

  Future<void> _valider() async {
    final challenge = _challenge;
    if (challenge == null) return;
    HapticFeedback.mediumImpact();

    final res = ExamGeneratorService.corrigerExamen(
      config: const ExamenConfig(
        titre: 'Défi du jour',
        niveauCode: 'all',
        niveauLibelle: 'Défi quotidien',
        nbQuestions: 5,
        dureeMinutes: 5,
      ),
      items: challenge.questions,
      reponses: _reponses,
      dureeUtiliseeSecondes: 0,
    );

    final gamif = Provider.of<GamificationService>(context, listen: false);
    await gamif.recordActivity(
      completedDailyChallenge: true,
      dailyScore: res.scoreBrut,
    );

    if (mounted) {
      setState(() {
        _submitted = true;
        _result = res;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final gamif = Provider.of<GamificationService>(context);

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Défi du jour (5 questions)'),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: rc.gold))
          : _submitted && _result != null
              ? _buildResultView(rc, _result!, gamif)
              : _buildQuestionsView(rc, _challenge!),
    );
  }

  Widget _buildQuestionsView(RhetoriqueColors rc, DailyChallenge challenge) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: rc.card,
            border: Border(bottom: BorderSide(color: rc.border)),
          ),
          child: Row(
            children: [
              Icon(Icons.bolt_rounded, color: rc.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  challenge.estTermine
                      ? 'Défi déjà complété aujourd’hui (${challenge.score}/5) — vous pouvez vous réentraîner !'
                      : '5 questions ciblées pour entretenir votre série quotidienne.',
                  style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, color: rc.primaryText),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: challenge.questions.length,
            itemBuilder: (context, i) => _buildQuestionCard(rc, i, challenge.questions[i]),
          ),
        ),
        SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: rc.card,
              border: Border(top: BorderSide(color: rc.border)),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _valider,
                icon: Icon(Icons.done_all, color: rc.goldLight),
                label: const Text(
                  'VALIDER LE DÉFI DU JOUR',
                  style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, fontSize: 15.5),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: rc.navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(RhetoriqueColors rc, int index, ExamenQuestionItem item) {
    final rep = _reponses[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: rc.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rep != null ? rc.gold : rc.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: rc.navy,
                child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Text(
                Competences.libelle(item.competence),
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: rc.gold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.question.enonce,
            style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 15.5, fontWeight: FontWeight.bold, color: rc.ink),
          ),
          const SizedBox(height: 12),
          _buildInput(rc, index, item),
        ],
      ),
    );
  }

  Widget _buildInput(RhetoriqueColors rc, int index, ExamenQuestionItem item) {
    final rep = _reponses[index];
    if (item.exerciceType == 'qcm' || item.exerciceType == 'choix_dans_phrase') {
      final opts = item.question.options ?? [];
      return Column(
        children: opts.asMap().entries.map((e) {
          final sel = rep == e.key;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              onTap: () => setState(() => _reponses[index] = e.key),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: sel ? rc.card : rc.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: sel ? rc.gold : rc.border, width: sel ? 1.5 : 1),
                ),
                child: Row(
                  children: [
                    Icon(sel ? Icons.check_circle : Icons.radio_button_unchecked, size: 18, color: sel ? rc.gold : rc.border),
                    const SizedBox(width: 8),
                    Expanded(child: Text(e.value, style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink))),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      );
    }
    if (item.exerciceType == 'vrai_faux') {
      return Row(
        children: [true, false].map((val) {
          final sel = rep == val;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: val ? 6 : 0, left: val ? 0 : 6),
              child: InkWell(
                onTap: () => setState(() => _reponses[index] = val),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: sel ? rc.card : rc.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: sel ? rc.gold : rc.border, width: sel ? 1.5 : 1),
                  ),
                  child: Text(
                    val ? 'Vrai' : 'Faux',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: sel ? FontWeight.bold : FontWeight.normal, color: rc.ink),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      );
    }
    if (item.exerciceType == 'trous' || item.exerciceType == 'transformation') {
      return TextField(
        controller: _textCtrls[index],
        style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink),
        decoration: InputDecoration(
          hintText: 'Votre réponse...',
          filled: true,
          fillColor: rc.background,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
    if (item.exerciceType == 'association') {
      final paires = item.question.paires ?? [];
      final assoc = _associations[index] ?? {};
      final droites = paires.map((p) => p.droite).toSet().toList()
        ..shuffle(math.Random(item.question.enonce.hashCode ^ index));
      return Column(
        children: paires.map((p) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Expanded(child: Text(p.gauche, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: rc.primaryText))),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: assoc[p.gauche],
                    dropdownColor: rc.surfaceElevated,
                    isExpanded: true,
                    hint: const Text('Choisir...', style: TextStyle(fontSize: 12)),
                    items: droites
                        .map((d) => DropdownMenuItem(value: d, child: Text(d, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: rc.ink))))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _associations.putIfAbsent(index, () => {});
                          _associations[index]![p.gauche] = v;
                          _reponses[index] = _associations[index];
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }
    if (item.exerciceType == 'remise_en_ordre') {
      final items = _ordres[index] ?? [];
      return Column(
        children: List.generate(items.length, (pos) {
          return Row(
            children: [
              Text('${pos + 1}. ', style: TextStyle(color: rc.gold, fontWeight: FontWeight.bold)),
              Expanded(child: Text(items[pos], style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink))),
              IconButton(
                icon: Icon(Icons.keyboard_arrow_up, size: 20, color: pos > 0 ? rc.primaryText : rc.border),
                onPressed: pos > 0
                    ? () => setState(() {
                          final t = items[pos - 1];
                          items[pos - 1] = items[pos];
                          items[pos] = t;
                          _reponses[index] = List<String>.from(items);
                        })
                    : null,
              ),
              IconButton(
                icon: Icon(Icons.keyboard_arrow_down, size: 20, color: pos < items.length - 1 ? rc.primaryText : rc.border),
                onPressed: pos < items.length - 1
                    ? () => setState(() {
                          final t = items[pos + 1];
                          items[pos + 1] = items[pos];
                          items[pos] = t;
                          _reponses[index] = List<String>.from(items);
                        })
                    : null,
              ),
            ],
          );
        }),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildResultView(RhetoriqueColors rc, ExamenResult res, GamificationService gamif) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: rc.navy,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: rc.gold, width: 1.5),
                ),
                child: Column(
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 36)),
                    const SizedBox(height: 6),
                    Text(
                      '${res.scoreBrut} / ${res.totalQuestions}',
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: rc.goldLight,
                      ),
                    ),
                    Text(
                      'Défi du jour terminé ! Série actuelle : ${gamif.streak.currentStreak} jour${gamif.streak.currentStreak > 1 ? 's' : ''}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 15, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...res.details.asMap().entries.map((e) {
                final d = e.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: rc.surfaceElevated,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: d.estCorrect ? rc.success : rc.error),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${e.key + 1}. ${d.item.question.enonce}',
                        style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.ink),
                      ),
                      const SizedBox(height: 4),
                      if (!d.estCorrect)
                        Text('❌ Votre réponse : ${d.reponseEleveAffichee}', style: TextStyle(fontSize: 13, color: rc.error)),
                      Text('✅ Bonne réponse : ${d.bonneReponseAffichee}', style: TextStyle(fontSize: 13, color: rc.success, fontWeight: FontWeight.bold)),
                      if (d.item.question.explication.isNotEmpty)
                        Text('💡 ${d.item.question.explication}', style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 12.5, color: rc.ink.withValues(alpha: 0.85))),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: rc.navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('RETOUR À L’ACCUEIL'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
