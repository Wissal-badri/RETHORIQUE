import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lecon.dart';
import '../models/niveau.dart';
import '../services/data_service.dart';
import '../services/error_notebook_service.dart';
import '../services/gamification_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/circular_progress_gold.dart';
import '../widgets/ornament_divider.dart';
import '../widgets/theme_picker_sheet.dart';
import 'a_propos_screen.dart';
import 'badges_screen.dart';
import 'carnet_erreurs_screen.dart';
import 'conjugueur_screen.dart';
import 'dashboard_screen.dart';
import 'dictee_screen.dart';
import 'dictionnaire_francais_screen.dart';
import 'daily_challenge_screen.dart';
import 'examen_config_screen.dart';
import 'flashcards_hub_screen.dart';
import 'global_search_screen.dart';
import 'guide_screen.dart';
import 'lecon_screen.dart';
import 'generation_exercices_screen.dart';
import 'mes_revisions_screen.dart';
import 'niveau_screen.dart';
import 'schemas_gallery_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _revealAnim;
  late Animation<double> _fadeSubtitleAnim;

  List<Niveau> _niveaux = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Animation de tracé à la plume de « Rhétorique » (1.5 secondes)
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _revealAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.75, curve: Curves.easeInOutCubic),
    );

    _fadeSubtitleAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.65, 1.0, curve: Curves.easeIn),
    );

    _animController.forward();
    _loadData();
  }

  Future<void> _loadData() async {
    final dataService = Provider.of<DataService>(context, listen: false);
    final tous = await dataService.getTousNiveaux();

    if (mounted) {
      setState(() {
        _niveaux = tous;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Lecon? _findLastLecon(String? id) {
    if (id == null) return null;
    for (final n in _niveaux) {
      for (final l in n.lecons) {
        if (l.id == id) return l;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    final storage = Provider.of<StorageService>(context);
    final notebook = Provider.of<ErrorNotebookService>(context);
    final gamif = Provider.of<GamificationService>(context);
    final lastLecon = _findLastLecon(storage.lastLeconId);
    final preferredCode = storage.preferredLevelCode;
    final preferredNiveau = preferredCode == null
        ? null
        : _niveaux.where((n) => n.code == preferredCode).firstOrNull;

    return Scaffold(
      backgroundColor: rc.background,
      appBar: AppBar(
        title: const Text('Rhétorique'),
        actions: [
          IconButton(
            icon: Icon(Icons.palette_outlined, color: rc.goldLight),
            tooltip: 'Thème de lecture',
            onPressed: () => ThemePickerSheet.show(context),
          ),
          IconButton(
            icon: Icon(Icons.auto_stories_outlined, color: rc.goldLight),
            tooltip: 'Guide d’utilisation',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GuideScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.info_outline, color: rc.goldLight),
            tooltip: 'À propos',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AProposScreen()),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.gold),
            )
          : RefreshIndicator(
              color: AppColors.gold,
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // En-tête calligraphique avec révélation à la plume
                    Center(
                      child: Column(
                        children: [
                          AnimatedBuilder(
                            animation: _revealAnim,
                            builder: (context, child) {
                              return ClipRect(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: _revealAnim.value,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    // Marge pour les boucles de la police, sinon rognées par ClipRect.
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                                      child: Text(
                                        'Rhétorique',
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontPinyon,
                                          fontSize: 64,
                                          fontWeight: FontWeight.bold,
                                          color: rc.primaryText,
                                          height: 1.1,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          FadeTransition(
                            opacity: _fadeSubtitleAnim,
                            child: Column(
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  '« L’art de Molière »',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 20,
                                    fontStyle: FontStyle.italic,
                                    color: rc.gold,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Par BADRI Chakib, professeur de français',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 13,
                                    color: rc.ink,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const OrnamentDivider(symbol: '❦', width: 220),
                    const SizedBox(height: 8),

                    // Barre de recherche globale multi-niveaux (Phase 1.4)
                    Semantics(
                      button: true,
                      label: 'Rechercher une leçon, une règle ou un schéma dans tous les niveaux',
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const GlobalSearchScreen()),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: rc.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: rc.border, width: 1.2),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search, color: rc.gold, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Rechercher dans tous les niveaux…',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontTinos,
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                    color: rc.ink.withValues(alpha: 0.6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Carte « Reprendre la lecture » (Phase 5)
                    if (lastLecon != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          color: rc.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => LeconScreen(lecon: lastLecon)),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: rc.gold, width: 1.3),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.play_circle_outline_rounded, color: rc.gold, size: 26),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'REPRENDRE LA LECTURE',
                                          style: TextStyle(
                                            fontFamily: AppTheme.fontTinos,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.1,
                                            color: rc.gold,
                                          ),
                                        ),
                                        Text(
                                          lastLecon.titre,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: AppTheme.fontTinos,
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: rc.primaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.chevron_right_rounded, color: rc.gold),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Accès rapides : Mes révisions & Carnet d'erreurs (Phase 1.2 & 1.3)
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickToolCard(
                            context,
                            icon: Icons.bookmark_rounded,
                            title: 'Mes révisions',
                            subtitle: '${storage.favorites.length} fav. • ${storage.notes.length} notes',
                            rc: rc,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const MesRevisionsScreen()),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildQuickToolCard(
                            context,
                            icon: Icons.fact_check_outlined,
                            title: 'Carnet d’erreurs',
                            subtitle: notebook.count == 0
                                ? 'Aucune erreur'
                                : '${notebook.count} à retravailler',
                            rc: rc,
                            badgeCount: notebook.count,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const CarnetErreursScreen()),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Accès rapides Phase 2 : Examen blanc & Cartes mémoire
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickToolCard(
                            context,
                            icon: Icons.timer_outlined,
                            title: 'Examen blanc',
                            subtitle: '3AC • 1ère Bac • Chrono',
                            rc: rc,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const ExamenConfigScreen()),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildQuickToolCard(
                            context,
                            icon: Icons.style_outlined,
                            title: 'Cartes mémoire',
                            subtitle: 'Répétition Leitner 3D',
                            rc: rc,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const FlashcardsHubScreen()),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Accès rapides Phase 2 : Défi du jour & Médaillons / Série
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickToolCard(
                            context,
                            icon: Icons.bolt_rounded,
                            title: 'Défi du jour',
                            subtitle: gamif.isDailyChallengeDone()
                                ? 'Fait (${gamif.getDailyChallengeScore() ?? 0}/5)'
                                : '5 questions rapides',
                            rc: rc,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const DailyChallengeScreen()),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildQuickToolCard(
                            context,
                            icon: Icons.workspace_premium_outlined,
                            title: 'Série & Badges',
                            subtitle: '🔥 ${gamif.streak.currentStreak} j • Médaillons',
                            rc: rc,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const BadgesScreen()),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Accès rapides Phase 3 : Outils de référence
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickToolCard(
                            context,
                            icon: Icons.menu_book_outlined,
                            title: 'Conjugueur',
                            subtitle: 'Tous les temps',
                            rc: rc,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ConjugueurScreen()),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildQuickToolCard(
                            context,
                            icon: Icons.translate_outlined,
                            title: 'Dictionnaire',
                            subtitle: 'Tous les mots du français',
                            rc: rc,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const DictionnaireFrancaisScreen()),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickToolCard(
                            context,
                            icon: Icons.record_voice_over_outlined,
                            title: 'Dictée audio',
                            subtitle: 'Correction /20',
                            rc: rc,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const DicteeScreen()),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildQuickToolCard(
                            context,
                            icon: Icons.insights_outlined,
                            title: 'Tableau de bord',
                            subtitle: 'Radar & progrès',
                            rc: rc,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const DashboardScreen()),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickToolCard(
                            context,
                            icon: Icons.auto_awesome_motion_outlined,
                            title: 'Génération d’exercices',
                            subtitle: 'Séries à faire ou à imprimer',
                            rc: rc,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const GenerationExercicesScreen()),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Carte d'accès au Guide du Lecteur (style livre)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: rc.navy,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const GuideScreen()),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: rc.gold, width: 1.2),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: rc.gold.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: rc.goldLight.withValues(alpha: 0.7)),
                                  ),
                                  child: Icon(Icons.auto_stories_outlined, color: rc.goldLight, size: 22),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Guide d’utilisation',
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontTinos,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Feuilletez le livret interactif pour bien démarrer',
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontTinos,
                                          fontSize: 12.5,
                                          fontStyle: FontStyle.italic,
                                          color: Colors.white.withValues(alpha: 0.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.chevron_right_rounded, color: rc.goldLight, size: 24),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Carte d'accès à l'espace Schémas & Diagrammes interactifs
                    Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      child: Material(
                        color: rc.card,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SchemasGalleryScreen()),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: rc.gold, width: 1.2),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: rc.primaryText.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: rc.gold.withValues(alpha: 0.7)),
                                  ),
                                  child: Icon(Icons.account_tree_outlined, color: rc.primaryText, size: 22),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Schémas & Diagrammes interactifs',
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontTinos,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: rc.primaryText,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '14 diagrammes visuels cliquables pour tous les niveaux',
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontTinos,
                                          fontSize: 12.5,
                                          fontStyle: FontStyle.italic,
                                          color: rc.ink.withValues(alpha: 0.78),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.chevron_right_rounded, color: rc.gold, size: 24),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    Text(
                      'CHOISISSEZ VOTRE NIVEAU D’ÉTUDE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: rc.primaryText,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Niveau principal mis en avant (Phase 5)
                    if (preferredNiveau != null) ...[
                      _buildSectionHeader(rc, 'MON NIVEAU PRINCIPAL'),
                      Builder(
                        builder: (context) {
                          final allExIds = preferredNiveau.lecons
                              .expand((l) => l.exercices.map((e) => e.id))
                              .toList();
                          final progress = storage.getLeconProgress(preferredNiveau.code, allExIds);
                          final double pct = (progress['pct'] as double?) ?? 0.0;
                          return _buildNiveauCard(context, rc, preferredNiveau, pct);
                        },
                      ),
                      const SizedBox(height: 6),
                    ],

                    // Section Collège
                    _buildSectionHeader(rc, 'CYCLE COLLÉGIAL'),
                    ..._niveaux
                        .where((n) => ['1ac', '2ac', '3ac'].contains(n.code))
                        .map((niveau) {
                      final allExIds = niveau.lecons
                          .expand((l) => l.exercices.map((e) => e.id))
                          .toList();
                      final progress = storage.getLeconProgress(niveau.code, allExIds);
                      final double pct = (progress['pct'] as double?) ?? 0.0;
                      return _buildNiveauCard(context, rc, niveau, pct);
                    }),

                    const SizedBox(height: 8),

                    // Section Lycée
                    _buildSectionHeader(rc, 'CYCLE SECONDAIRE QUALIFIANT (LYCÉE)'),
                    ..._niveaux
                        .where((n) => ['tc', '1bac', '2bac'].contains(n.code))
                        .map((niveau) {
                      final allExIds = niveau.lecons
                          .expand((l) => l.exercices.map((e) => e.id))
                          .toList();
                      final progress = storage.getLeconProgress(niveau.code, allExIds);
                      final double pct = (progress['pct'] as double?) ?? 0.0;
                      return _buildNiveauCard(context, rc, niveau, pct);
                    }),

                    const SizedBox(height: 16),
                    // Citation de Molière
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: rc.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: rc.border),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '« La parole a été donnée à l’homme pour exprimer ses pensées. »',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              color: rc.primaryText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '— Molière',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: rc.gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildQuickToolCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required RhetoriqueColors rc,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return Material(
      color: rc.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: rc.border, width: 1.1),
          ),
          child: Row(
            children: [
              Icon(icon, color: rc.gold, size: 22),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: rc.primaryText,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 11.5,
                        color: badgeCount > 0 ? rc.error : rc.ink.withValues(alpha: 0.72),
                        fontWeight: badgeCount > 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(RhetoriqueColors rc, String titre) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 12.0),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: rc.gold,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              titre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: rc.primaryText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Divider(color: rc.border, thickness: 1.0),
          ),
        ],
      ),
    );
  }

  Widget _buildNiveauCard(BuildContext context, RhetoriqueColors rc, Niveau niveau, double progressionPct) {
    final bool estDisponible = niveau.lecons.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 14.0),
      child: Material(
        color: rc.card,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: estDisponible
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NiveauScreen(niveau: niveau),
                    ),
                  );
                }
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Le niveau ${niveau.nom} sera bientôt disponible.'),
                      backgroundColor: rc.navy,
                    ),
                  );
                },
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: rc.border, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: rc.gold.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                CircularProgressGold(
                  percentage: progressionPct,
                  size: 56,
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        niveau.nom,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: rc.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        estDisponible
                            ? '${niveau.lecons.length} leçons complètes'
                            : 'Bientôt disponible',
                        style: TextStyle(
                          fontSize: 13,
                          color: estDisponible ? rc.gold : rc.ink.withValues(alpha: 0.6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        niveau.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: rc.ink.withValues(alpha: 0.75),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: rc.gold,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
