import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';
import 'guide_screen.dart';

class AProposScreen extends StatelessWidget {
  const AProposScreen({super.key});

  void _confirmerReinitialisation(BuildContext context) {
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
                  // Bandeau supérieur bordeaux subtil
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
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.10),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.35),
                              width: 1.4,
                            ),
                          ),
                          child: const Icon(
                            Icons.restart_alt_rounded,
                            color: AppColors.error,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Réinitialiser la progression ?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navy,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Corps du message
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Vous êtes sur le point d’effacer l’ensemble de vos scores, bilans et leçons validées. Cette action est définitive et ne pourra pas être annulée.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 15,
                            color: AppColors.ink,
                            height: 1.55,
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
                                  'Annuler',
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
                                onPressed: () async {
                                  final storage = Provider.of<StorageService>(context, listen: false);
                                  await storage.resetAllProgress();
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Progression réinitialisée avec succès.'),
                                        backgroundColor: AppColors.navy,
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(
                                      color: AppColors.error.withValues(alpha: 0.9),
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  'Réinitialiser',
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
  }

  void _ouvrirConnexionProfesseur(BuildContext context) {
    HapticFeedback.heavyImpact();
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
              border: Border.all(color: AppColors.gold, width: 1.4),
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
                      color: AppColors.navy,
                      border: Border(
                        bottom: BorderSide(color: AppColors.gold.withValues(alpha: 0.7), width: 1.5),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.goldLight, width: 1.3),
                          ),
                          child: const Icon(Icons.school_outlined, color: AppColors.goldLight, size: 26),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Mode Professeur',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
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
                        const Text(
                          'Accès réservé à l’enseignant. Ce module sera raccordé lors de l’étape back-end (Supabase Auth & IA).',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.fontTinos,
                            fontSize: 15,
                            color: AppColors.ink,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.navy,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(color: AppColors.gold, width: 1),
                              ),
                            ),
                            child: const Text(
                              'Compris',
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
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('À propos'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Appui long secret sur le titre calligraphique pour le mode professeur
            GestureDetector(
              onLongPress: () => _ouvrirConnexionProfesseur(context),
              child: Column(
                children: const [
                  Text(
                    'Rhétorique',
                    style: TextStyle(
                      fontFamily: AppTheme.fontPinyon,
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '« L’art de Molière »',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 18,
                      fontStyle: FontStyle.italic,
                      color: AppColors.gold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Version 1.0.0 — Édition Classique',
                    style: TextStyle(fontSize: 12, color: AppColors.ink, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            const OrnamentDivider(symbol: '❦', width: 200),

            // Origine du mot
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'L’ORIGINE DU MOT',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: AppColors.gold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Le nom vient du grec rhêtorikê : l’art de bien parler, bien écrire et convaincre avec élégance et rigueur.\n\n'
                    'Autrefois, la « classe de rhétorique » couronnait le parcours des humanités classiques. Elle était la dernière et la plus prestigieuse année d’études, celle où l’élève devenait véritablement maître de la langue et de l’éloquence.\n\n'
                    'Cette application s’inscrit dans cette haute tradition d’excellence.',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 14.5,
                      color: AppColors.ink,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Auteur & Établissement
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.gold, width: 1.2),
              ),
              child: Column(
                children: const [
                  Icon(Icons.menu_book, color: AppColors.gold, size: 28),
                  SizedBox(height: 8),
                  Text(
                    'BADRI Chakib',
                    style: TextStyle(
                      fontFamily: AppTheme.fontTinos,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Professeur de français',
                    style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: AppColors.ink),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Groupe Scolaire Jean-Henri Lambert\nCasablanca, Maroc',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.gold),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Bouton vers le Guide du Lecteur
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GuideScreen()),
                );
              },
              icon: const Icon(Icons.auto_stories_outlined, color: AppColors.goldLight, size: 20),
              label: const Text('Ouvrir le Guide d’utilisation'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),

            const SizedBox(height: 12),

            // Bouton de réinitialisation de la progression
            OutlinedButton.icon(
              onPressed: () => _confirmerReinitialisation(context),
              icon: const Icon(Icons.delete_sweep_outlined, color: AppColors.error, size: 20),
              label: const Text(
                'Réinitialiser ma progression',
                style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),

            const SizedBox(height: 32),

            // Pied de page obligatoire
            const Text(
              '© BADRI Chakib, professeur de français\nGroupe Scolaire Jean-Henri Lambert, Casablanca',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 12,
                color: AppColors.ink,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
