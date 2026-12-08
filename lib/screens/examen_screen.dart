import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/examen_blanc.dart';
import '../models/lecon.dart';
import '../services/exam_generator_service.dart';
import '../theme/app_theme.dart';
import 'examen_result_screen.dart';

class ExamenScreen extends StatefulWidget {
  final ExamenConfig config;
  final List<ExamenQuestionItem> questions;

  const ExamenScreen({
    super.key,
    required this.config,
    required this.questions,
  });

  @override
  State<ExamenScreen> createState() => _ExamenScreenState();
}

class _ExamenScreenState extends State<ExamenScreen> {
  late int _remainingSeconds;
  late int _totalSeconds;
  Timer? _timer;
  bool _warned5Min = false;
  bool _warned1Min = false;
  bool _submitted = false;

  int _currentIndex = 0;
  final Map<int, dynamic> _reponses = {};
  final Set<int> _flagged = {};
  final Map<int, TextEditingController> _textControllers = {};
  final Map<int, Map<String, String>> _associations = {};
  final Map<int, List<String>> _ordres = {};

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.config.dureeMinutes * 60;
    _remainingSeconds = _totalSeconds;

    for (int i = 0; i < widget.questions.length; i++) {
      final item = widget.questions[i];
      if (item.exerciceType == 'trous' || item.exerciceType == 'transformation') {
        final ctrl = TextEditingController();
        ctrl.addListener(() {
          final txt = ctrl.text.trim();
          if (!mounted) return;
          setState(() {
            if (txt.isNotEmpty) {
              _reponses[i] = txt;
            } else {
              _reponses.remove(i);
            }
          });
        });
        _textControllers[i] = ctrl;
      } else if (item.exerciceType == 'remise_en_ordre') {
        final elems = List<String>.from(item.question.elements ?? []);
        _ordres[i] = elems;
        if (elems.isNotEmpty) {
          _reponses[i] = List<String>.from(elems);
        }
      }
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _submitted) return;
      if (_remainingSeconds <= 1) {
        setState(() => _remainingSeconds = 0);
        _submitExam(autoSubmitted: true);
        return;
      }
      setState(() => _remainingSeconds--);

      if (!_warned5Min && _remainingSeconds == 300) {
        _warned5Min = true;
        _showTimeAlert('Plus que 5 minutes avant la remise automatique.');
      } else if (!_warned1Min && _remainingSeconds == 60) {
        _warned1Min = true;
        _showTimeAlert('Dernière minute ! Vérifiez vos réponses.');
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _textControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _showTimeAlert(String message) {
    HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  String _formatTimer(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _submitExam({bool autoSubmitted = false}) {
    if (_submitted) return;
    _submitted = true;
    _timer?.cancel();

    final used = _totalSeconds - _remainingSeconds;
    final result = ExamGeneratorService.corrigerExamen(
      config: widget.config,
      items: widget.questions,
      reponses: _reponses,
      dureeUtiliseeSecondes: used,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ExamenResultScreen(
          result: result,
          autoSubmitted: autoSubmitted,
        ),
      ),
    );
  }

  void _confirmSubmit() {
    final rc = context.rc;
    final unanswered = widget.questions.length - _reponses.length;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: rc.background,
        title: Text(
          'Rendre la copie ?',
          style: TextStyle(fontFamily: AppTheme.fontTinos, fontWeight: FontWeight.bold, color: rc.primaryText),
        ),
        content: Text(
          unanswered > 0
              ? 'Il reste $unanswered question${unanswered > 1 ? 's' : ''} sans réponse${_flagged.isNotEmpty ? ' et ${_flagged.length} marquée(s) « À revoir »' : ''}. Voulez-vous remettre votre copie ?'
              : 'Toutes les questions ont une réponse. Souhaitez-vous corriger votre examen ?',
          style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Continuer', style: TextStyle(color: rc.primaryText)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _submitExam();
            },
            style: ElevatedButton.styleFrom(backgroundColor: rc.navy, foregroundColor: Colors.white),
            child: const Text('Rendre la copie'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final item = widget.questions[_currentIndex];
    final isUrgent = _remainingSeconds <= 300;
    final isFlagged = _flagged.contains(_currentIndex);

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: Text(
          widget.config.titre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isUrgent ? rc.error : rc.gold.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isUrgent ? Colors.white : rc.goldLight),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.timer_outlined, size: 16, color: isUrgent ? Colors.white : rc.goldLight),
                const SizedBox(width: 4),
                Text(
                  _formatTimer(_remainingSeconds),
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isUrgent ? Colors.white : rc.goldLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Palette libre des numéros de questions
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: rc.card,
              border: Border(bottom: BorderSide(color: rc.border)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(widget.questions.length, (i) {
                  final active = i == _currentIndex;
                  final answered = _reponses.containsKey(i);
                  final flagged = _flagged.contains(i);
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () => setState(() => _currentIndex = i),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active
                              ? rc.navy
                              : (answered ? rc.gold.withValues(alpha: 0.22) : rc.surfaceElevated),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: flagged
                                ? rc.warning
                                : (active ? rc.gold : rc.border),
                            width: (active || flagged) ? 1.8 : 1.0,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontFamily: AppTheme.fontTinos,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: active ? Colors.white : rc.primaryText,
                              ),
                            ),
                            if (flagged)
                              Positioned(
                                top: 2,
                                right: 2,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: rc.warning,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          // Question active
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: rc.navy,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Question ${_currentIndex + 1} / ${widget.questions.length}',
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: rc.border,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              Competences.libelle(item.competence),
                              style: TextStyle(color: rc.primaryText, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                if (isFlagged) {
                                  _flagged.remove(_currentIndex);
                                } else {
                                  _flagged.add(_currentIndex);
                                }
                              });
                            },
                            icon: Icon(
                              isFlagged ? Icons.flag_rounded : Icons.outlined_flag_rounded,
                              size: 18,
                              color: isFlagged ? rc.warning : rc.ink.withValues(alpha: 0.65),
                            ),
                            label: Text(
                              'À revoir',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isFlagged ? rc.warning : rc.ink.withValues(alpha: 0.7),
                                fontWeight: isFlagged ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.consigne,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 13.5,
                          fontStyle: FontStyle.italic,
                          color: rc.gold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: rc.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: rc.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              item.question.enonce,
                              style: TextStyle(
                                fontFamily: AppTheme.fontTinos,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: rc.ink,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildInputArea(rc, _currentIndex, item),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Navigation bas
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: rc.card,
                border: Border(top: BorderSide(color: rc.border)),
              ),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _currentIndex > 0 ? () => setState(() => _currentIndex--) : null,
                    icon: const Icon(Icons.arrow_back, size: 16),
                    label: const Text('Préc.'),
                  ),
                  const SizedBox(width: 8),
                  if (_currentIndex < widget.questions.length - 1)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => setState(() => _currentIndex++),
                        icon: const Icon(Icons.arrow_forward, size: 16),
                        label: const Text('Suivante'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: rc.navy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _confirmSubmit,
                        icon: Icon(Icons.done_all, color: rc.goldLight, size: 18),
                        label: const Text('RENDRE LA COPIE'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: rc.navy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  if (_currentIndex < widget.questions.length - 1) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _confirmSubmit,
                      child: Text(
                        'Terminer',
                        style: TextStyle(color: rc.gold, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(RhetoriqueColors rc, int index, ExamenQuestionItem item) {
    final rep = _reponses[index];
    switch (item.exerciceType) {
      case 'qcm':
      case 'choix_dans_phrase':
        final options = item.question.options ?? [];
        return Column(
          children: options.asMap().entries.map((entry) {
            final sel = rep == entry.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _reponses[index] = entry.key);
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: sel ? rc.card : rc.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: sel ? rc.gold : rc.border, width: sel ? 1.6 : 1.0),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        sel ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                        size: 20,
                        color: sel ? rc.gold : rc.border,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 15,
                            fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                            color: sel ? rc.primaryText : rc.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );

      case 'vrai_faux':
        return Row(
          children: [true, false].map((val) {
            final sel = rep == val;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: val ? 8 : 0, left: val ? 0 : 8),
                child: InkWell(
                  onTap: () => setState(() => _reponses[index] = val),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: sel ? rc.card : rc.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: sel ? rc.gold : rc.border, width: sel ? 1.6 : 1.0),
                    ),
                    child: Text(
                      val ? 'Vrai' : 'Faux',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 16,
                        fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                        color: sel ? rc.primaryText : rc.ink,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );

      case 'trous':
      case 'transformation':
        return TextField(
          controller: _textControllers[index],
          style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 15.5, color: rc.ink),
          decoration: InputDecoration(
            hintText: 'Tapez votre réponse ici...',
            hintStyle: TextStyle(color: rc.ink.withValues(alpha: 0.45)),
            filled: true,
            fillColor: rc.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: rc.gold, width: 1.5),
            ),
          ),
        );

      case 'association':
        final paires = item.question.paires ?? [];
        final assocMap = _associations[index] ?? {};
        final droites = paires.map((p) => p.droite).toSet().toList()
          ..shuffle(math.Random(item.question.enonce.hashCode ^ index));
        return Column(
          children: paires.map((p) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: rc.card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: rc.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(p.gauche, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: rc.primaryText)),
                  ),
                  Icon(Icons.arrow_right_alt, color: rc.gold),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 5,
                    child: DropdownButtonFormField<String>(
                      initialValue: assocMap[p.gauche],
                      dropdownColor: rc.surfaceElevated,
                      isExpanded: true,
                      hint: Text('Choisir...', style: TextStyle(fontSize: 12, color: rc.ink.withValues(alpha: 0.6))),
                      items: droites
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(d, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: rc.ink)),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _associations.putIfAbsent(index, () => {});
                            _associations[index]![p.gauche] = val;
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

      case 'remise_en_ordre':
        final items = _ordres[index] ?? [];
        return Column(
          children: List.generate(items.length, (pos) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: rc.card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: rc.border),
              ),
              child: Row(
                children: [
                  Text('${pos + 1}. ', style: TextStyle(fontWeight: FontWeight.bold, color: rc.gold)),
                  Expanded(child: Text(items[pos], style: TextStyle(fontFamily: AppTheme.fontTinos, color: rc.ink))),
                  IconButton(
                    icon: Icon(Icons.keyboard_arrow_up, color: pos > 0 ? rc.primaryText : rc.border),
                    onPressed: pos > 0
                        ? () => setState(() {
                              final tmp = items[pos - 1];
                              items[pos - 1] = items[pos];
                              items[pos] = tmp;
                              _reponses[index] = List<String>.from(items);
                            })
                        : null,
                  ),
                  IconButton(
                    icon: Icon(Icons.keyboard_arrow_down, color: pos < items.length - 1 ? rc.primaryText : rc.border),
                    onPressed: pos < items.length - 1
                        ? () => setState(() {
                              final tmp = items[pos + 1];
                              items[pos + 1] = items[pos];
                              items[pos] = tmp;
                              _reponses[index] = List<String>.from(items);
                            })
                        : null,
                  ),
                ],
              ),
            );
          }),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
