import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import 'home_screen.dart';
import 'onboarding_level_screen.dart';

/// Page d'ouverture : illustration plein écran avec le bouton « Commencer ».
///
/// L'illustration (assets/images/accueil.jpg) contient déjà le dessin du
/// bouton ; une zone tactile réelle est placée exactement par-dessus, quelle
/// que soit la taille de l'écran (calcul identique à BoxFit.cover).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const String imageAsset = 'assets/images/accueil.jpg';

  // Dimensions de l'image source et position du bouton dessiné (en pixels).
  static const double _imgW = 941;
  static const double _imgH = 1672;
  static const Rect _boutonRect = Rect.fromLTRB(240, 1320, 702, 1432);

  void _commencer(BuildContext context) {
    final storage = Provider.of<StorageService>(context, listen: false);
    final navigator = Navigator.of(context);

    if (storage.hasCompletedOnboarding && storage.hasUserName) {
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (_) => OnboardingLevelScreen(
            onFinished: () {
              navigator.pushReplacement(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E6CC),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final scale = math.max(w / _imgW, h / _imgH);
          final dx = (w - _imgW * scale) / 2;
          final dy = (h - _imgH * scale) / 2;

          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                imageAsset,
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
              Positioned(
                left: dx + _boutonRect.left * scale,
                top: dy + _boutonRect.top * scale,
                width: _boutonRect.width * scale,
                height: _boutonRect.height * scale,
                child: Semantics(
                  button: true,
                  label: 'Commencer',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: const Key('bouton_commencer'),
                      borderRadius: BorderRadius.circular(_boutonRect.height * scale / 2),
                      splashColor: const Color(0x55D4AF37),
                      highlightColor: const Color(0x22D4AF37),
                      onTap: () => _commencer(context),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
