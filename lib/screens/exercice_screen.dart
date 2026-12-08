import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/exercice.dart';
import '../models/lecon.dart';
import '../services/correction_engine.dart';
import '../theme/app_theme.dart';
import 'correction_screen.dart';

class ExerciceScreen extends StatefulWidget {
  final Lecon lecon;
  final int exerciceIndex;

  const ExerciceScreen({
    super.key,
    required this.lecon,
    required this.exerciceIndex,
  });

  @override
  State<ExerciceScreen> createState() => _ExerciceScreenState();
}

class _ExerciceScreenState extends State<ExerciceScreen> {
  late Exercice _exercice;
  final Map<int, dynamic> _reponses = {};
  final Map<int, TextEditingController> _textControllers = {};
  // Pour association : Map<int, Map<String, String>> {questionIndex: {gauche: droite}}
  final Map<int, Map<String, String>> _associations = {};
  // Pour remise_en_ordre : Map<int, List<String>>
  final Map<int, List<String>> _ordres = {};

  @override
  void initState() {
    super.initState();
    _exercice = widget.lecon.exercices[widget.exerciceIndex];
    for (int i = 0; i < _exercice.questions.length; i++) {
      if (_exercice.type == 'trous' || _exercice.type == 'transformation') {
        final ctrl = TextEditingController();
        ctrl.addListener(() {
          final text = ctrl.text.trim();
          setState(() {
            if (text.isNotEmpty) {
              _reponses[i] = text;
            } else {
              _reponses.remove(i);
            }
          });
        });
        _textControllers[i] = ctrl;
      } else if (_exercice.type == 'remise_en_ordre') {
        final elems = List<String>.from(_exercice.questions[i].elements ?? []);
        _ordres[i] = elems;
        if (elems.isNotEmpty) {
          _reponses[i] = List<String>.from(elems);
        }
      }
    }
  }

  @override
  void dispose() {
    for (final ctrl in _textControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  int get _answeredCount => _reponses.length;
  int get _totalQuestions => _exercice.questions.length;

  void _onSelectOption(int questionIndex, dynamic value) {
    HapticFeedback.selectionClick();
    setState(() {
      _reponses[questionIndex] = value;
    });
  }

  void _onAssociationPick(int questionIndex, String gauche, String droite) {
    HapticFeedback.selectionClick();
    setState(() {
      _associations.putIfAbsent(questionIndex, () => {});
      _associations[questionIndex]![gauche] = droite;
      _reponses[questionIndex] = _associations[questionIndex];
    });
  }

  void _demanderCorrection() {
    HapticFeedback.mediumImpact();
    final nonRepondues = _totalQuestions - _answeredCount;
    if (nonRepondues > 0) {
      showDialog(
        context: context,
        barrierColor: AppColors.navy.withValues(alpha: 0.55),
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navy.withValues(alpha: 0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.only(top: 22, bottom: 16, left: 20, right: 20),
                      decoration: BoxDecoration(
                        color: AppColors.card.withValues(alpha: 0.75),
                        border: Border(
                          bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.8), width: 1),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.5),
                                width: 1.4,
                              ),
                            ),
                            child: const Icon(
                              Icons.help_outline_rounded,
                              color: AppColors.gold,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Questions sans réponse',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Il reste $nonRepondues question${nonRepondues > 1 ? 's' : ''} sans réponse. Souhaitez-vous lancer la correction quand même ?',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 15,
                              color: AppColors.ink,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.navy,
                                    side: const BorderSide(color: AppColors.border, width: 1.4),
                                    backgroundColor: AppColors.surfaceElevated,
                                    padding: const EdgeInsets.symmetric(vertical: 13),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text(
                                    'Continuer',
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontTinos,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _lancerCorrection();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.navy,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(vertical: 13),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      side: const BorderSide(color: AppColors.gold, width: 1),
                                    ),
                                  ),
                                  child: const Text(
                                    'Corriger',
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontTinos,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      _lancerCorrection();
    }
  }

  void _lancerCorrection() {
    final result = CorrectionEngine.corrigerExercice(_exercice, _reponses);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CorrectionScreen(
          lecon: widget.lecon,
          exerciceIndex: widget.exerciceIndex,
          result: result,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: Text(
          _exercice.titre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Column(
        children: [
          // Bandeau du haut : progression des réponses
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: rc.card,
              border: Border(bottom: BorderSide(color: rc.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _exercice.consigne,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: rc.primaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _totalQuestions > 0 ? _answeredCount / _totalQuestions : 0.0,
                          backgroundColor: rc.border.withValues(alpha: 0.4),
                          valueColor: AlwaysStoppedAnimation<Color>(rc.gold),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: rc.surfaceElevated,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: rc.gold),
                  ),
                  child: Text(
                    '$_answeredCount / $_totalQuestions répondues',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: rc.primaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Liste des questions défilable (AUCUNE correction pendant qu'il répond : pas de vert ni de rouge)
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              itemCount: _exercice.questions.length,
              itemBuilder: (context, index) {
                final q = _exercice.questions[index];
                final rep = _reponses[index];

                return _buildQuestionCard(rc, index, q, rep);
              },
            ),
          ),

          // Grand bouton « Corriger » en bas
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: rc.card,
                border: Border(top: BorderSide(color: rc.border)),
              ),
              child: ElevatedButton(
                onPressed: _demanderCorrection,
                style: ElevatedButton.styleFrom(
                  backgroundColor: rc.navy,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: rc.gold, width: 1.5),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.done_all, color: rc.gold, size: 22),
                    const SizedBox(width: 10),
                    const Text(
                      'CORRIGER L’EXERCICE',
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(RhetoriqueColors rc, int index, Question q, dynamic rep) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: rc.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: rep != null ? rc.gold : rc.border,
          width: rep != null ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Numéro et énoncé
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: rep != null ? rc.navy : rc.border,
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: rep != null ? Colors.white : rc.primaryText,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  q.enonce,
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: rc.ink,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Options de réponse selon le type
          if (_exercice.type == 'qcm' || _exercice.type == 'choix_dans_phrase')
            _buildQcmOptions(rc, index, q, rep),
          if (_exercice.type == 'vrai_faux')
            _buildVraiFauxOptions(rc, index, rep),
          if (_exercice.type == 'trous' || _exercice.type == 'transformation')
            _buildTextInput(rc, index),
          if (_exercice.type == 'association')
            _buildAssociation(rc, index, q),
          if (_exercice.type == 'remise_en_ordre')
            _buildRemiseEnOrdre(rc, index),
        ],
      ),
    );
  }

  Widget _buildQcmOptions(RhetoriqueColors rc, int index, Question q, dynamic rep) {
    final options = q.options ?? [];

    return Column(
      children: options.asMap().entries.map((entry) {
        final optIdx = entry.key;
        final optText = entry.value;
        final isSelected = rep == optIdx;

        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: InkWell(
            onTap: () => _onSelectOption(index, optIdx),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? rc.card : rc.surfaceElevated,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? rc.gold : rc.border,
                  width: isSelected ? 1.6 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? rc.gold : rc.border,
                        width: 2,
                      ),
                      color: isSelected ? rc.navy : Colors.transparent,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      optText,
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? rc.primaryText : rc.ink,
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
  }

  Widget _buildVraiFauxOptions(RhetoriqueColors rc, int index, dynamic rep) {
    return Row(
      children: [
        Expanded(
          child: _buildSimpleButton(
            rc: rc,
            label: 'Vrai',
            isSelected: rep == true,
            onTap: () => _onSelectOption(index, true),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSimpleButton(
            rc: rc,
            label: 'Faux',
            isSelected: rep == false,
            onTap: () => _onSelectOption(index, false),
          ),
        ),
      ],
    );
  }

  Widget _buildSimpleButton({
    required RhetoriqueColors rc,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? rc.card : rc.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? rc.gold : rc.border,
            width: isSelected ? 1.6 : 1.0,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? rc.primaryText : rc.ink,
          ),
        ),
      ),
    );
  }

  Widget _buildTextInput(RhetoriqueColors rc, int index) {
    final ctrl = _textControllers[index];

    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        hintText: 'Tapez votre réponse ici...',
        hintStyle: TextStyle(
          fontFamily: AppTheme.fontTinos,
          fontSize: 14,
          color: rc.ink.withValues(alpha: 0.45),
        ),
        filled: true,
        fillColor: rc.card.withValues(alpha: 0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: rc.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: rc.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: rc.gold, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      style: TextStyle(
        fontFamily: AppTheme.fontTinos,
        fontSize: 15,
        color: rc.ink,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildAssociation(RhetoriqueColors rc, int index, Question q) {
    final paires = q.paires ?? [];
    final assocMap = _associations[index] ?? {};
    final droites = paires.map((p) => p.droite).toSet().toList()
      ..shuffle(math.Random(q.enonce.hashCode ^ index));

    return Column(
      children: paires.map((p) {
        final selectedRight = assocMap[p.gauche];

        return Container(
          margin: const EdgeInsets.only(bottom: 8.0),
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: rc.card,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: rc.border),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  p.gauche,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: rc.primaryText),
                ),
              ),
              Icon(Icons.arrow_right_alt, color: rc.gold, size: 20),
              const SizedBox(width: 6),
              Expanded(
                flex: 5,
                child: DropdownButtonFormField<String>(
                  initialValue: selectedRight,
                  dropdownColor: rc.surfaceElevated,
                  hint: Text('Choisir...', style: TextStyle(fontSize: 12, color: rc.ink.withValues(alpha: 0.6))),
                  isExpanded: true,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: rc.border),
                    ),
                    filled: true,
                    fillColor: rc.surfaceElevated,
                  ),
                  selectedItemBuilder: (context) {
                    return droites.map((d) {
                      return Text(
                        d,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: rc.ink),
                      );
                    }).toList();
                  },
                  items: droites.map((d) {
                    return DropdownMenuItem(
                      value: d,
                      child: Text(
                        d,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: rc.ink, height: 1.25),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      _onAssociationPick(index, p.gauche, val);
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

  Widget _buildRemiseEnOrdre(RhetoriqueColors rc, int questionIndex) {
    final items = _ordres[questionIndex] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            'Utilisez les flèches ↑ / ↓ pour placer les éléments dans le bon ordre :',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 12.5,
              fontStyle: FontStyle.italic,
              color: rc.gold,
            ),
          ),
        ),
        ...List.generate(items.length, (pos) {
          final text = items[pos];
          return Container(
            margin: const EdgeInsets.only(bottom: 8.0),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: rc.card.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: rc.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: rc.navy,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${pos + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 14,
                      color: rc.ink,
                      height: 1.35,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: pos > 0
                          ? () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                final tmp = items[pos - 1];
                                items[pos - 1] = items[pos];
                                items[pos] = tmp;
                                _reponses[questionIndex] = List<String>.from(items);
                              });
                            }
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.keyboard_arrow_up_rounded,
                          size: 22,
                          color: pos > 0 ? rc.primaryText : rc.border,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: pos < items.length - 1
                          ? () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                final tmp = items[pos + 1];
                                items[pos + 1] = items[pos];
                                items[pos] = tmp;
                                _reponses[questionIndex] = List<String>.from(items);
                              });
                            }
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 22,
                          color: pos < items.length - 1 ? rc.primaryText : rc.border,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
