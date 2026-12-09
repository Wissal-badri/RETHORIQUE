import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/ornament_divider.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> with SingleTickerProviderStateMixin {
  int _currentPage = 0;
  int _targetPage = 0;
  bool _isTurningForward = true;
  bool _isDragging = false;

  late AnimationController _turnController;

  static const int _totalPages = 14;

  @override
  void initState() {
    super.initState();
    _turnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _currentPage = _targetPage;
            _turnController.value = 0.0;
          });
        }
      });
  }

  @override
  void dispose() {
    _turnController.dispose();
    super.dispose();
  }

  bool get _isAnimating => _turnController.isAnimating || _isDragging || _turnController.value > 0.0;

  void _goToPage(int pageIndex) {
    if (pageIndex < 0 || pageIndex >= _totalPages || pageIndex == _currentPage) return;
    if (_turnController.isAnimating) return;

    setState(() {
      _isTurningForward = pageIndex > _currentPage;
      _targetPage = pageIndex;
    });
    _turnController.forward(from: 0.0);
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _goToPage(_currentPage + 1);
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _goToPage(_currentPage - 1);
    }
  }

  void _onHorizontalDragStart(DragStartDetails details) {
    if (_turnController.isAnimating) return;
    _isDragging = true;
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details, double bookWidth) {
    if (!_isDragging || bookWidth <= 0) return;

    final double dx = details.primaryDelta ?? 0.0;
    if (_turnController.value == 0.0) {
      if (dx < -1.5 && _currentPage < _totalPages - 1) {
        setState(() {
          _isTurningForward = true;
          _targetPage = _currentPage + 1;
        });
      } else if (dx > 1.5 && _currentPage > 0) {
        setState(() {
          _isTurningForward = false;
          _targetPage = _currentPage - 1;
        });
      } else {
        return;
      }
    }

    final double deltaProgress = _isTurningForward ? (-dx / (bookWidth * 0.85)) : (dx / (bookWidth * 0.85));
    final double nextVal = (_turnController.value + deltaProgress).clamp(0.0, 1.0);
    setState(() {
      _turnController.value = nextVal;
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;

    final double velocity = details.primaryVelocity ?? 0.0;
    final bool flingComplete = _isTurningForward ? velocity < -300 : velocity > 300;
    final bool shouldComplete = _turnController.value > 0.35 || flingComplete;

    if (shouldComplete && _targetPage != _currentPage) {
      _turnController.animateTo(
        1.0,
        duration: Duration(milliseconds: (420 * (1.0 - _turnController.value)).round().clamp(160, 420)),
        curve: Curves.easeOutCubic,
      );
    } else {
      _turnController
          .animateBack(
            0.0,
            duration: Duration(milliseconds: (320 * _turnController.value).round().clamp(140, 320)),
            curve: Curves.easeOutCubic,
          )
          .then((_) {
        if (mounted) {
          setState(() {
            _targetPage = _currentPage;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1D2433),
      appBar: AppBar(
        title: const Text('Guide du Lecteur'),
        actions: [
          if (_currentPage != 1)
            IconButton(
              icon: const Icon(Icons.menu_book_outlined, color: AppColors.goldLight),
              tooltip: 'Sommaire',
              onPressed: () => _goToPage(1),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Column(
                children: [
                  // Indice de geste discret
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.swipe_outlined, size: 15, color: AppColors.goldLight.withValues(alpha: 0.85)),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Glissez la page ou touchez les flèches pour feuilleter',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 12.5,
                              fontStyle: FontStyle.italic,
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Le livre relié interactif
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final double bookWidth = constraints.maxWidth;
                        return GestureDetector(
                          onHorizontalDragStart: _onHorizontalDragStart,
                          onHorizontalDragUpdate: (d) => _onHorizontalDragUpdate(d, bookWidth),
                          onHorizontalDragEnd: _onHorizontalDragEnd,
                          child: _buildBoundBookFrame(
                            child: AnimatedBuilder(
                              animation: _turnController,
                              builder: (context, _) {
                                final double progress = _isDragging
                                    ? _turnController.value
                                    : Curves.easeInOutCubic.transform(_turnController.value);

                                if (progress <= 0.0001 || _targetPage == _currentPage) {
                                  return _buildPageSurface(
                                    pageIndex: _currentPage,
                                    isCover: _currentPage == 0,
                                  );
                                }

                                // Page qui tourne de droite à gauche (suivante) ou de gauche à droite (précédente)
                                final int underPageIndex = _isTurningForward ? _targetPage : _currentPage;
                                final int turningFrontIndex = _isTurningForward ? _currentPage : _targetPage;
                                final double flipT = _isTurningForward ? progress : (1.0 - progress);

                                return Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // 1. Page de dessous avec ombre portée dynamique de la feuille qui se soulève
                                    _buildPageSurface(
                                      pageIndex: underPageIndex,
                                      isCover: underPageIndex == 0,
                                    ),
                                    IgnorePointer(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                            colors: [
                                              Colors.black.withValues(alpha: (0.42 * (1.0 - flipT)).clamp(0.0, 0.42)),
                                              Colors.black.withValues(alpha: (0.16 * (1.0 - flipT)).clamp(0.0, 0.16)),
                                              Colors.transparent,
                                            ],
                                            stops: const [0.0, 0.35, 0.85],
                                          ),
                                        ),
                                      ),
                                    ),

                                    // 2. Feuille en train de tourner en 3D autour de la reliure gauche
                                    _buildTurningSheet(
                                      flipT: flipT,
                                      frontPageIndex: turningFrontIndex,
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Barre de navigation du livre
                  _buildBookControls(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBoundBookFrame({required Widget child}) {
    final int remainingRightPages = (_totalPages - 1 - _currentPage).clamp(0, 5);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(6),
          bottomLeft: Radius.circular(6),
          topRight: Radius.circular(14),
          bottomRight: Radius.circular(14),
        ),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.75), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.48),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(8, 6, 6, 6),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Tranche épaisse des feuilles restantes à droite (effet vrai livre)
          if (remainingRightPages > 0)
            Positioned(
              top: 4,
              bottom: 4,
              right: 0,
              width: 8,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFE5D9C3),
                      Color(0xFFF6EFE2),
                      Color(0xFFD6C7AC),
                      Color(0xFFF3EBDC),
                      Color(0xFFCBBAA0),
                    ],
                  ),
                  border: Border.all(color: AppColors.border, width: 0.6),
                ),
              ),
            ),

          // Zone des pages
          Padding(
            padding: EdgeInsets.only(right: remainingRightPages > 0 ? 5.0 : 0.0),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(3),
                bottomLeft: Radius.circular(3),
                topRight: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTurningSheet({required double flipT, required int frontPageIndex}) {
    final double angle = flipT * math.pi;
    final bool showingBack = flipT > 0.5;

    // Effet d'ombre et de lumière réaliste sur la courbure de la feuille
    final double curlIntensity = math.sin(flipT * math.pi);

    final Matrix4 transform = Matrix4.identity()
      ..setEntry(3, 2, 0.00135)
      ..rotateY(-angle);

    return Transform(
      alignment: Alignment.centerLeft,
      transform: transform,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!showingBack)
            _buildPageSurface(
              pageIndex: frontPageIndex,
              isCover: frontPageIndex == 0,
            )
          else
            // Verso de la feuille de papier parchemin lorsqu'elle dépasse 90°
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.rotationY(math.pi),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xFFEDE3D0),
                      Color(0xFFF7F1E3),
                      Color(0xFFE7DBC5),
                    ],
                  ),
                  border: Border.all(color: AppColors.border, width: 0.8),
                ),
                child: Center(
                  child: Opacity(
                    opacity: 0.16,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'Rhétorique',
                          style: TextStyle(
                            fontFamily: AppTheme.fontPinyon,
                            fontSize: 44,
                            color: AppColors.navy,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          '❦',
                          style: TextStyle(fontSize: 24, color: AppColors.gold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Reflet lumineux et ombre de pliure sur la feuille en mouvement
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.black.withValues(alpha: 0.22 * curlIntensity),
                    Colors.white.withValues(alpha: 0.24 * curlIntensity),
                    Colors.black.withValues(alpha: 0.14 * curlIntensity),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageSurface({required int pageIndex, required bool isCover}) {
    if (isCover) {
      return _buildCoverPage();
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFEAE0CC), // Ombre subtile de la reliure gauche
            Color(0xFFFAF6EC),
            Color(0xFFFCF9F2),
            Color(0xFFF4ECDC), // Légère patine sur le bord droit
          ],
          stops: [0.0, 0.07, 0.92, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Double filet décoratif d'édition classique
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.28),
                    width: 1.0,
                  ),
                ),
              ),
            ),
          ),

          // Contenu de la page
          Column(
            children: [
              // En-tête courant de livre
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 18, 22, 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'RHÉTORIQUE — GUIDE',
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 10,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.bold,
                        color: AppColors.gold.withValues(alpha: 0.9),
                      ),
                    ),
                    Text(
                      'Page $pageIndex / ${_totalPages - 1}',
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 10.5,
                        fontStyle: FontStyle.italic,
                        color: AppColors.ink.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Divider(color: AppColors.border.withValues(alpha: 0.8), height: 1),
              ),

              // Corps scrollable de la feuille
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(26, 14, 22, 18),
                  child: _buildPageContent(pageIndex),
                ),
              ),

              // Pied de page avec coin de feuille discret
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 4, 22, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      pageIndex > 1 ? '‹ Page préc.' : '‹ Couverture',
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: AppColors.ink.withValues(alpha: 0.45),
                      ),
                    ),
                    Text(
                      '— $pageIndex —',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.gold,
                      ),
                    ),
                    Text(
                      pageIndex < _totalPages - 1 ? 'Page suiv. ›' : 'Fin ❦',
                      style: TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: AppColors.ink.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoverPage() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF10203E),
            AppColors.navy,
            Color(0xFF0D1B34),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Reliure gauche gaufrée
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 18,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.white.withValues(alpha: 0.08),
                    Colors.black.withValues(alpha: 0.25),
                  ],
                ),
              ),
            ),
          ),

          // Cadre doré de couverture
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 16, 18),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.goldLight.withValues(alpha: 0.7), width: 1.5),
                ),
                padding: const EdgeInsets.all(6),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.4), width: 0.8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                      Column(
                        children: [
                          Text(
                            'MANUEL D’UTILISATION',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 11.5,
                              letterSpacing: 2.4,
                              fontWeight: FontWeight.bold,
                              color: AppColors.goldLight.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.gold.withValues(alpha: 0.14),
                              border: Border.all(color: AppColors.goldLight, width: 1.3),
                            ),
                            child: const Icon(Icons.auto_stories_outlined, color: AppColors.goldLight, size: 32),
                          ),
                        ],
                      ),

                      Column(
                        children: [
                          const Text(
                            'Rhétorique',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontPinyon,
                              fontSize: 56,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '« L’art de Molière »',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 18,
                              fontStyle: FontStyle.italic,
                              color: AppColors.goldLight,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const OrnamentDivider(symbol: '❦', width: 140),
                          const SizedBox(height: 12),
                          Text(
                            'Guide complet pour maîtriser vos cours de français du Collège au Lycée.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 14.5,
                              color: Colors.white.withValues(alpha: 0.88),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),

                      Column(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _nextPage,
                            icon: const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.navy),
                            label: const Text(
                              'Ouvrir le livre',
                              style: TextStyle(
                                fontFamily: AppTheme.fontTinos,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: AppColors.navy,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.goldLight,
                              foregroundColor: AppColors.navy,
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Édition Classique • BADRI Chakib',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.fontTinos,
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.65),
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
        ],
      ),
    );
  }

  Widget _buildPageContent(int pageIndex) {
    switch (pageIndex) {
      case 1:
        return _buildSommairePage();
      case 2:
        return _buildChapterPage(
          numero: 'CHAPITRE I',
          titre: 'Choisir son niveau d’étude',
          icon: Icons.school_outlined,
          intro:
              'Dès l’écran d’accueil, Rhétorique organise l’ensemble du programme officiel de français en deux cycles clairs : le Collège (1ère AC, 2ème AC, 3ème AC) et le Lycée (Tronc Commun et 1ère Année Bac).',
          points: const [
            (
              'L’anneau doré de progression',
              'À gauche de chaque niveau, un cercle doré indique en temps réel le pourcentage d’exercices déjà réussis dans ce niveau.'
            ),
            (
              'Filtrer par discipline',
              'Une fois dans votre niveau, utilisez les pastilles en haut (Grammaire, Conjugaison, Orthographe, Style, Lecture…) pour retrouver immédiatement la leçon souhaitée.'
            ),
            (
              'Accès 100 % hors-ligne',
              'Toutes les leçons, tableaux, schémas et exercices sont intégrés dans l’application : vous pouvez réviser partout, même sans connexion Internet.'
            ),
          ],
          astuce: 'Commencez par les leçons marquées « À étudier » pour bâtir des bases solides avant d’aborder les chapitres d’examen.',
        );
      case 3:
        return _buildChapterPage(
          numero: 'CHAPITRE II',
          titre: 'Étudier une leçon complète',
          icon: Icons.auto_stories_outlined,
          intro:
              'Chaque leçon a été rédigée comme un véritable chapitre de manuel scolaire : claire, approfondie et illustrée par des exemples littéraires et grammaticaux précis.',
          points: const [
            (
              'Confort de lecture (A− / A+)',
              'En haut à droite de chaque cours, les boutons A− et A+ permettent d’agrandir ou de réduire instantanément la taille du texte selon votre confort visuel.'
            ),
            (
              'Tableaux & encadrés dédiés',
              'Repérez d’un coup d’œil les tableaux de synthèse, les encadrés « Exemples & Illustrations », les fiches « À retenir » et les alertes « Pièges à éviter ».'
            ),
            (
              'Schémas interactifs',
              'Plusieurs leçons intègrent des schémas vivants : cartes à retourner pour les figures de style, arbre de décision du participe passé, roue des subordonnées… Touchez-les pour manipuler la règle !'
            ),
          ],
          astuce: 'Prenez 5 minutes pour lire la leçon et manipuler son schéma avant de cliquer sur « Faire les exercices ».',
        );
      case 4:
        return _buildChapterPage(
          numero: 'CHAPITRE III',
          titre: 'Schémas, Maquettes & Diagrammes',
          icon: Icons.account_tree_outlined,
          intro:
              'Pour rendre chaque notion visuelle et mémorable, Rhétorique intègre 14 diagrammes, courbes et maquettes interactives couvrant les 5 niveaux du Collège au Lycée.',
          points: const [
            (
              'L’espace dédié dès l’accueil',
              'Touchez la carte « Schémas & Diagrammes interactifs » sur l’écran d’accueil pour explorer les 14 outils visuels au même endroit, filtrés par thème (Récit & Théâtre, Grammaire, Conjugaison, Style).'
            ),
            (
              'Maquettes & diagrammes littéraires',
              'Manipulez la courbe du schéma narratif (5 étapes), le diagramme actanciel à 6 pôles, la maquette cliquable de la Une d’un journal, l’architecture théâtrale et le plan de dissertation.'
            ),
            (
              'Outils de langue interactifs',
              'Testez en direct le mécanisme Voix active ↔ Voix passive sur 5 temps, l’arbre de décision du participe passé, la frise chronologique, la roue des subordonnées et les cartes à retourner des figures de style.'
            ),
          ],
          astuce: 'Chaque schéma est aussi affiché dès le haut de sa leçon (juste après l’introduction) : touchez ses étapes ou zones pour réviser en 2 minutes.',
        );
      case 5:
        return _buildChapterPage(
          numero: 'CHAPITRE IV',
          titre: 'Exporter ses cours en PDF',
          icon: Icons.picture_as_pdf_outlined,
          intro:
              'Chaque leçon de l’application peut être exportée instantanément au format PDF afin d’être imprimée, archivée dans un classeur ou révisée hors-écran.',
          points: const [
            (
              'Deux accès rapides dans chaque cours',
              'Touchez l’icône PDF dorée en haut à droite de la barre du cours (à côté de A− / A+) ou le bouton « EXPORTER LE COURS EN PDF » situé en bas de la leçon.'
            ),
            (
              'Mise en page fidèle au style Rhétorique',
              'Le fichier généré reprend les mêmes polices classiques (PinyonScript & Tinos), le fond parchemin, la lettrine dorée, les tableaux épurés multi-pages et les encadrés Exemples, À retenir et Pièges à éviter.'
            ),
            (
              'Téléchargement & partage immédiats',
              'Sur navigateur web, le PDF se télécharge directement sur votre ordinateur ; sur téléphone, la feuille de partage native vous permet de l’enregistrer, l’imprimer ou l’envoyer.'
            ),
          ],
          astuce: 'Exportez vos fiches de révision et les guides des 3 œuvres de 1ère Bac pour les relire tranquillement avant les contrôles et l’examen régional.',
        );
      case 6:
        return _buildChapterPage(
          numero: 'CHAPITRE V',
          titre: 'S’entraîner avec les exercices',
          icon: Icons.mode_edit_outline,
          intro:
              'En bas de chaque cours, le bouton « Faire les exercices » lance une série d’entraînements progressifs conçus pour vérifier que chaque notion est réellement assimilée.',
          points: const [
            (
              'Formats variés',
              'Selon la leçon, vous rencontrerez des QCM, des phrases à compléter, des transformations grammaticales, des Vrai/Faux et des exercices d’association.'
            ),
            (
              'Correction immédiate et expliquée',
              'Après chaque exercice, l’application vous montre votre score ainsi que la règle exacte expliquant chaque bonne réponse — pas seulement « vrai » ou « faux ».'
            ),
            (
              'Refaire à volonté',
              'Vous pouvez recommencer un exercice autant de fois que nécessaire pour améliorer votre score et ancrer durablement le réflexe.'
            ),
          ],
          astuce: 'Lisez attentivement l’explication en vert ou bordeaux après une erreur : c’est là que l’on progresse le plus vite.',
        );
      case 7:
        return _buildChapterPage(
          numero: 'CHAPITRE VI',
          titre: 'Suivre son bilan & sa progression',
          icon: Icons.workspace_premium_outlined,
          intro:
              'Votre travail est automatiquement sauvegardé sur votre appareil. À la fin d’une série d’exercices, un écran de bilan récapitule vos résultats.',
          points: const [
            (
              'Validation des leçons',
              'Lorsque vous obtenez un bon taux de réussite sur les exercices d’une leçon, celle-ci s’affiche comme maîtrisée dans la liste de votre niveau.'
            ),
            (
              'Visibilité immédiate',
              'Les jauges dorées sur l’écran d’accueil et dans chaque niveau vous montrent d’un seul regard les chapitres déjà acquis et ceux à revoir.'
            ),
            (
              'Réinitialisation possible',
              'Vous démarrez une nouvelle année scolaire ? Rendez-vous dans « À propos » (icône ⓘ en haut à droite) pour remettre votre progression à zéro proprement.'
            ),
          ],
          astuce: 'Visez au moins 80 % de réussite sur chaque leçon avant de passer à la suivante.',
        );
      case 8:
        return _buildChapterPage(
          numero: 'CHAPITRE VII',
          titre: 'Méthode de révision efficace',
          icon: Icons.lightbulb_outline,
          intro:
              'La maîtrise du français repose sur la régularité plutôt que sur le bachotage de dernière minute. Voici une routine simple et redoutablement efficace.',
          points: const [
            (
              'La règle des 15 minutes par jour',
              'Étudiez une seule leçon par séance : 7 minutes de lecture attentive (schéma + tableaux + pièges à éviter) puis 8 minutes d’exercices.'
            ),
            (
              'Alterner les disciplines',
              'Alternez entre Grammaire, Conjugaison, Orthographe et Style / Lecture afin de progresser à la fois en expression écrite et en analyse de texte.'
            ),
            (
              'Préparer le Régional (3ème AC & 1ère Bac)',
              'Revenez régulièrement sur les leçons d’œuvres intégrales, de figures de style et de méthodologie de la production écrite pour mémoriser les plans et les citations.'
            ),
          ],
          astuce: 'En production écrite, relisez toujours vos accords (participe passé, sujet-verbe, homophones) grâce aux réflexes acquis ici.',
        );
      case 9:
        return _buildChapterPage(
          numero: 'CHAPITRE VIII',
          titre: 'Thèmes, Favoris & Carnet d’erreurs',
          icon: Icons.palette_outlined,
          intro:
              'Rhétorique s’adapte à votre confort visuel et mémorise intelligemment vos points de révision grâce aux nouveaux outils de la version 2.',
          points: const [
            (
              '3 thèmes de lecture',
              'Choisissez entre Parchemin, Sépia (doux pour les yeux) ou Nuit (bleu nuit), ou suivez automatiquement le thème de votre appareil.'
            ),
            (
              'Favoris, notes, marque-page & surlignage',
              'Épinglez une leçon avec le ruban, prenez des notes personnelles en bas du cours, surlignez un paragraphe par appui long, et retrouvez tout dans « Mes révisions ».'
            ),
            (
              'Carnet d’erreurs & Recherche globale',
              'Chaque faute aux exercices rejoint le Carnet d’erreurs et n’en sort qu’après 2 réussites consécutives. La barre de recherche en haut de l’accueil explore les 126 leçons sans tenir compte des accents.'
            ),
          ],
          astuce: 'Incluez vos notes personnelles lors de l’export PDF pour créer des fiches de révision sur mesure !',
        );
      case 10:
        return _buildChapterPage(
          numero: 'CHAPITRE IX',
          titre: 'Examen blanc, Flashcards & Défi',
          icon: Icons.timer_outlined,
          intro:
              'Entraînez-vous dans les conditions réelles des examens régionaux et ancrez durablement les règles grâce à la répétition espacée.',
          points: const [
            (
              'Examen blanc chronométré',
              'Lancez un « Examen régional 3AC », un « Examen régional 1ère Bac » ou un contrôle personnalisé (durée, compétences), avec minuteur, drapeau « À revoir », note /20 et export PDF du sujet + corrigé.'
            ),
            (
              'Cartes mémoire (Leitner 5 boîtes)',
              'Retournez vos cartes 3D chaque jour : maîtrisées, elles montent de boîte (1j, 2j, 4j, 8j, 16j) ; hésitantes ou oubliées, elles reviennent plus vite.'
            ),
            (
              'Défi du jour, Série & Médaillons',
              '5 questions rapides par jour entretiennent votre flamme dorée (protégée par 1 joker automatique par semaine) et débloquent vos médaillons.'
            ),
          ],
          astuce: 'Faites le Défi du jour chaque matin : il priorise automatiquement les notions de votre Carnet d’erreurs.',
        );
      case 11:
        return _buildChapterPage(
          numero: 'CHAPITRE X',
          titre: 'Conjugueur, Dictionnaire & Dictée',
          icon: Icons.spellcheck_rounded,
          intro:
              'Trois outils de référence 100 % hors-ligne vous accompagnent dans toutes vos rédactions et révisions de langue.',
          points: const [
            (
              'Conjugueur complet & recherche inverse',
              'Plus de 300 verbes et tous les verbes réguliers conjugués à tous les modes et temps. Tapez même une forme conjuguée (ex. « fassions ») pour retrouver l’infinitif !'
            ),
            (
              'Dictionnaire des figures & lexiques',
              '28 figures de style classées par famille avec exemples d’œuvres, le lexique grammatical 3AC et le vocabulaire des 3 œuvres de 1ère Bac.'
            ),
            (
              'Dictée audio & Écoute des cours',
              'Écoutez les 10 dictées préparées phrase par phrase avec annonce de la ponctuation, obtenez une correction mot par mot /20, ou cliquez sur l’icône haut-parleur d’une leçon pour l’écouter.'
            ),
          ],
          astuce: 'Passez la dictée en vitesse « Lente » lors de votre première écoute, puis en « Normale » pour vous relire.',
        );
      case 12:
        return _buildChapterPage(
          numero: 'CHAPITRE XI',
          titre: 'Tableau de bord, PDF & Sauvegarde',
          icon: Icons.insights_outlined,
          intro:
              'Suivez vos progrès en un coup d’œil, imprimez des cahiers complets et transférez votre progression d’un appareil à l’autre.',
          points: const [
            (
              'Tableau de bord & Radar',
              'Visualisez votre profil sur les 8 compétences, vos 3 points forts, vos 3 notions à réviser et votre courbe d’évolution sur 30 jours.'
            ),
            (
              'Export PDF avancé (Parchemin)',
              'Exportez un cours complet avec exercices et corrigé, une fiche d’exercices vierge pour la classe, votre bilan d’élève ou le Cahier complet d’un niveau.'
            ),
            (
              'Sauvegarde & Restauration JSON',
              'Dans « À propos », exportez votre progression en JSON et restaurez-la sur un autre téléphone avec aperçu avant confirmation.'
            ),
          ],
          astuce: 'Définissez votre niveau principal dans « À propos » pour le garder épinglé en haut de l’écran d’accueil.',
        );
      case 13:
      default:
        return _buildFinalPage();
    }
  }

  Widget _buildSommairePage() {
    final chapters = [
      ('I', 'Choisir son niveau d’étude', 2),
      ('II', 'Étudier une leçon complète', 3),
      ('III', 'Schémas, Maquettes & Diagrammes', 4),
      ('IV', 'Exporter ses cours en PDF', 5),
      ('V', 'S’entraîner avec les exercices', 6),
      ('VI', 'Suivre son bilan & sa progression', 7),
      ('VII', 'Méthode de révision efficace', 8),
      ('VIII', 'Thèmes, Favoris & Carnet d’erreurs', 9),
      ('IX', 'Examen blanc, Flashcards & Défi', 10),
      ('X', 'Conjugueur, Dictionnaire & Dictée', 11),
      ('XI', 'Tableau de bord, PDF & Sauvegarde', 12),
      ('XII', 'Mot de l’auteur & Colophon', 13),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        const Text(
          'Sommaire',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTheme.fontPinyon,
            fontSize: 40,
            color: AppColors.navy,
            height: 1.1,
          ),
        ),
        const OrnamentDivider(symbol: '✦', width: 120),
        const SizedBox(height: 8),
        Text(
          'Touchez un chapitre pour tourner directement les pages du livre :',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 13.5,
            fontStyle: FontStyle.italic,
            color: AppColors.ink.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: 14),
        ...chapters.map((ch) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: () => _goToPage(ch.$3),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                decoration: BoxDecoration(
                  color: AppColors.card.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.9),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.navy,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        ch.$1,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldLight,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        ch.$2,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    Text(
                      'p. ${ch.$3}',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.bold,
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildChapterPage({
    required String numero,
    required String titre,
    required IconData icon,
    required String intro,
    required List<(String, String)> points,
    required String astuce,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.gold, size: 18),
            const SizedBox(width: 6),
            Text(
              numero,
              style: const TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.6,
                color: AppColors.gold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          titre,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
            height: 1.25,
          ),
        ),
        const OrnamentDivider(symbol: '❦', width: 110),
        const SizedBox(height: 6),
        Text(
          intro,
          style: const TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 14.5,
            color: AppColors.ink,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 14),
        ...points.map((pt) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.9)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Text('✦ ', style: TextStyle(color: AppColors.gold, fontSize: 13)),
                    ),
                    Expanded(
                      child: Text(
                        pt.$1,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  pt.$2,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 13.5,
                    color: AppColors.ink,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.tips_and_updates_outlined, color: AppColors.gold, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  astuce,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 13.5,
                    fontStyle: FontStyle.italic,
                    color: AppColors.navy,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFinalPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        const Icon(Icons.auto_awesome, color: AppColors.gold, size: 32),
        const SizedBox(height: 10),
        const Text(
          'Bonne étude !',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTheme.fontPinyon,
            fontSize: 44,
            color: AppColors.navy,
            height: 1.1,
          ),
        ),
        const OrnamentDivider(symbol: '❦', width: 120),
        const SizedBox(height: 12),
        const Text(
          '« Ce qui se conçoit bien s’énonce clairement, et les mots pour le dire arrivent aisément. »',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 16,
            fontStyle: FontStyle.italic,
            color: AppColors.navy,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          '— Nicolas Boileau, L’Art poétique',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.gold,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: const Text(
            'Conçue avec soin par BADRI Chakib, professeur de français, l’application Rhétorique vous accompagne tout au long de votre parcours scolaire vers l’excellence en langue française.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.fontTinos,
              fontSize: 14,
              color: AppColors.ink,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 22),
        ElevatedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.menu_book_rounded, color: AppColors.goldLight, size: 18),
          label: const Text('Commencer mes leçons'),
        ),
      ],
    );
  }

  Widget _buildBookControls() {
    final bool canPrev = _currentPage > 0 && !_isAnimating;
    final bool canNext = _currentPage < _totalPages - 1 && !_isAnimating;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: canPrev ? _previousPage : null,
            icon: Icon(
              Icons.chevron_left_rounded,
              color: canPrev ? AppColors.goldLight : Colors.white.withValues(alpha: 0.25),
            ),
            label: Text(
              'Préc.',
              style: TextStyle(
                fontFamily: AppTheme.fontTinos,
                fontWeight: FontWeight.bold,
                color: canPrev ? Colors.white : Colors.white.withValues(alpha: 0.3),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_totalPages, (idx) {
                    final bool active = idx == _currentPage;
                    return GestureDetector(
                      onTap: () => _goToPage(idx),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        width: active ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active ? AppColors.goldLight : Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: canNext ? _nextPage : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Suiv.',
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontWeight: FontWeight.bold,
                    color: canNext ? Colors.white : Colors.white.withValues(alpha: 0.3),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: canNext ? AppColors.goldLight : Colors.white.withValues(alpha: 0.25),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
