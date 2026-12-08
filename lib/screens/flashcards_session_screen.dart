import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/flashcard.dart';
import '../models/lecon.dart';
import '../services/flashcard_service.dart';
import '../services/gamification_service.dart';
import '../theme/app_theme.dart';

class FlashcardsSessionScreen extends StatefulWidget {
  final List<Flashcard> cards;

  const FlashcardsSessionScreen({super.key, required this.cards});

  @override
  State<FlashcardsSessionScreen> createState() => _FlashcardsSessionScreenState();
}

class _FlashcardsSessionScreenState extends State<FlashcardsSessionScreen>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  bool _isFlipped = false;
  int _knownCount = 0;
  int _hesitantCount = 0;
  int _unknownCount = 0;

  late AnimationController _flipCtrl;

  @override
  void initState() {
    super.initState();
    _flipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void dispose() {
    _flipCtrl.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    HapticFeedback.selectionClick();
    if (_isFlipped) {
      _flipCtrl.reverse();
    } else {
      _flipCtrl.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  Future<void> _rateCard(LeitnerRating rating) async {
    HapticFeedback.lightImpact();
    final fc = Provider.of<FlashcardService>(context, listen: false);
    final gamif = Provider.of<GamificationService>(context, listen: false);
    await fc.reviewCard(widget.cards[_index], rating);

    if (rating == LeitnerRating.savais) {
      _knownCount++;
    } else if (rating == LeitnerRating.hesitant) {
      _hesitantCount++;
    } else {
      _unknownCount++;
    }

    if (_index + 1 >= widget.cards.length) {
      await gamif.recordActivity();
      if (mounted) {
        setState(() => _index++);
      }
    } else {
      _flipCtrl.reset();
      setState(() {
        _index++;
        _isFlipped = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final done = _index >= widget.cards.length;

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: Text(
          done
              ? 'Session terminée'
              : 'Carte ${_index + 1} / ${widget.cards.length}',
        ),
      ),
      body: done ? _buildSummary(rc) : _buildCardView(rc, widget.cards[_index]),
    );
  }

  Widget _buildCardView(RhetoriqueColors rc, Flashcard card) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Barre de progression + boîte
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (_index + 1) / widget.cards.length,
                        backgroundColor: rc.border.withValues(alpha: 0.45),
                        valueColor: AlwaysStoppedAnimation<Color>(rc.gold),
                        minHeight: 6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: rc.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: rc.gold),
                    ),
                    child: Text(
                      'Boîte ${card.box} / 5',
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
              const SizedBox(height: 18),

              // Carte 3D retournable
              Expanded(
                child: GestureDetector(
                  onTap: _toggleFlip,
                  child: AnimatedBuilder(
                    animation: _flipCtrl,
                    builder: (context, _) {
                      final angle = _flipCtrl.value * math.pi;
                      final showBack = angle > math.pi / 2;
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(angle),
                        child: showBack
                            ? Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()..rotateY(math.pi),
                                child: _buildCardFace(rc, card, isBack: true),
                              )
                            : _buildCardFace(rc, card, isBack: false),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Boutons d'action
              if (!_isFlipped)
                ElevatedButton.icon(
                  onPressed: _toggleFlip,
                  icon: Icon(Icons.flip, color: rc.goldLight),
                  label: const Text('RETOURNER LA CARTE'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: rc.navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _buildRatingBtn(
                        label: 'Je ne savais pas',
                        sub: 'Boîte 1',
                        color: rc.error,
                        onTap: () => _rateCard(LeitnerRating.neSavaisPas),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildRatingBtn(
                        label: 'Hésitant',
                        sub: 'J+1',
                        color: rc.warning,
                        onTap: () => _rateCard(LeitnerRating.hesitant),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildRatingBtn(
                        label: 'Je savais',
                        sub: 'Boîte ${(card.box + 1).clamp(1, 5)}',
                        color: rc.success,
                        onTap: () => _rateCard(LeitnerRating.savais),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardFace(RhetoriqueColors rc, Flashcard card, {required bool isBack}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isBack ? rc.card : rc.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isBack ? rc.gold : rc.border, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isBack ? 'RÉPONSE / RÈGLE' : 'QUESTION / NOTION',
                style: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.3,
                  color: rc.gold,
                ),
              ),
              Text(
                '${card.niveauCode.toUpperCase()} • ${Competences.libelle(card.competence)}',
                style: TextStyle(
                  fontSize: 11,
                  color: rc.ink.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Text(
                  isBack ? card.verso : card.recto,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: isBack ? 17 : 20,
                    fontWeight: isBack ? FontWeight.normal : FontWeight.bold,
                    color: isBack ? rc.ink : rc.primaryText,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isBack ? 'Évaluez votre maîtrise ci-dessous' : 'Touchez la carte pour révéler la réponse',
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: rc.ink.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBtn({
    required String label,
    required String sub,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          Text(
            sub,
            style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.85)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(RhetoriqueColors rc) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: rc.surfaceElevated,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: rc.gold, width: 1.4),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.workspace_premium, color: rc.gold, size: 48),
                const SizedBox(height: 10),
                Text(
                  'Bravo ! Session terminée',
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: rc.primaryText,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '✅ Maîtrisées : $_knownCount\n⚠️ Hésitantes : $_hesitantCount\n🔁 À revoir : $_unknownCount',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 15.5,
                    color: rc.ink,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: rc.navy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('RETOUR AUX CARTES MÉMOIRE'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
