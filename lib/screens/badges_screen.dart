import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/gamification.dart';
import '../models/niveau.dart';
import '../services/data_service.dart';
import '../services/exam_generator_service.dart';
import '../services/gamification_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';
import 'daily_challenge_screen.dart';

class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  List<Niveau> _niveaux = [];
  bool _loading = true;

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

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final storage = Provider.of<StorageService>(context);
    final examService = Provider.of<ExamGeneratorService>(context);
    final gamif = Provider.of<GamificationService>(context);

    final streak = gamif.streak;
    final jokerDispo = gamif.hasWeeklyJokerAvailable();
    final dailyDone = gamif.isDailyChallengeDone();
    final badges = _loading
        ? const <BadgeDef>[]
        : gamif.evaluateBadges(
            niveaux: _niveaux,
            storage: storage,
            examService: examService,
          );
    final unlockedCount = badges.where((b) => b.estDebloque).length;

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Défi quotidien & Médaillons'),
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
                      // Carte Série & Joker hebdomadaire
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: rc.navy,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: rc.gold, width: 1.4),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Expanded(child: _buildStatCol('🔥 ${streak.currentStreak}', 'Série actuelle', rc)),
                                Expanded(child: _buildStatCol('🏆 ${streak.bestStreak}', 'Meilleure série', rc)),
                                Expanded(child: _buildStatCol(jokerDispo ? '🛡️ 1' : '🛡️ 0', 'Joker / semaine', rc)),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              jokerDispo
                                  ? 'Votre joker hebdomadaire protège automatiquement votre série si vous manquez 1 jour.'
                                  : 'Joker déjà utilisé cette semaine — il se renouvellera la semaine prochaine.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTheme.fontTinos,
                                fontSize: 12.5,
                                fontStyle: FontStyle.italic,
                                color: Colors.white.withValues(alpha: 0.82),
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const DailyChallengeScreen()),
                                  );
                                },
                                icon: const Icon(Icons.bolt_rounded),
                                label: Text(
                                  dailyDone
                                      ? 'REJOUER LE DÉFI DU JOUR (${gamif.getDailyChallengeScore() ?? 0}/5)'
                                      : 'LANCER LE DÉFI DU JOUR (5 QUESTIONS)',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: rc.gold,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 13),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const OrnamentDivider(symbol: '❦', width: 180),

                      Text(
                        'MÉDAILLONS DORÉS ($unlockedCount / ${badges.length})',
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.3,
                          color: rc.gold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      ...badges.map((b) => _buildBadgeTile(rc, b)),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildStatCol(String value, String label, RhetoriqueColors rc) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: rc.goldLight,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }

  Widget _buildBadgeTile(RhetoriqueColors rc, BadgeDef b) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: b.estDebloque ? rc.surfaceElevated : rc.card.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: b.estDebloque ? rc.gold : rc.border,
          width: b.estDebloque ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: b.estDebloque ? rc.gold.withValues(alpha: 0.2) : rc.border.withValues(alpha: 0.35),
              border: Border.all(color: b.estDebloque ? rc.gold : rc.border, width: 1.4),
            ),
            child: Opacity(
              opacity: b.estDebloque ? 1.0 : 0.4,
              child: Text(b.icone, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        b.titre,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: b.estDebloque ? rc.primaryText : rc.ink.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                    if (b.estDebloque)
                      Icon(Icons.verified_rounded, color: rc.gold, size: 18),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  b.description,
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 13,
                    color: rc.ink.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: b.ratio,
                          backgroundColor: rc.border.withValues(alpha: 0.45),
                          valueColor: AlwaysStoppedAnimation<Color>(b.estDebloque ? rc.gold : rc.primaryText.withValues(alpha: 0.5)),
                          minHeight: 5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${b.progression}/${b.objectif}',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: rc.gold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
