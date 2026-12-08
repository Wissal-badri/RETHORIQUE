import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class SchemaArgumentationWidget extends StatefulWidget {
  const SchemaArgumentationWidget({super.key});

  @override
  State<SchemaArgumentationWidget> createState() => _SchemaArgumentationWidgetState();
}

class _SchemaArgumentationWidgetState extends State<SchemaArgumentationWidget> {
  int _step = 0;

  static const _blocs = [
    (
      '1. INTRODUCTION (10–15 %)',
      'Poser le débat avec clarté',
      [
        'Accroche : citation, fait d’actualité ou paradoxe.',
        'Présentation & contextualisation du sujet.',
        'Problématique : question centrale précise.',
        'Annonce du plan naturelle et fluide.',
      ],
    ),
    (
      '2. DÉVELOPPEMENT — PARTIE I : THÈSE (35–40 %)',
      'Défendre le premier point de vue',
      [
        'Paragraphe 1 : Idée directrice → Argument → Exemple précis (œuvre ou fait) → Analyse.',
        'Paragraphe 2 : Connecteur d’addition (De plus, En outre) → Nouvel argument → Exemple.',
        'Phrase de transition vers la nuance ou l’antithèse.',
      ],
    ),
    (
      '3. DÉVELOPPEMENT — PARTIE II : ANTITHÈSE / NUANCE (35–40 %)',
      'Nuancer, opposer ou dépasser',
      [
        'Connecteur concessif (Certes… cependant, Néanmoins, Toutefois).',
        'Contre-argument solide + exemple tiré des œuvres ou de la culture générale.',
        'Synthèse ou dépassement de l’opposition.',
      ],
    ),
    (
      '4. CONCLUSION (10 %)',
      'Répondre et ouvrir',
      [
        'Réponse claire et explicite à la problématique.',
        'Bilan synthétique des idées majeures sans répétition.',
        'Ouverture élégante vers une réflexion plus large.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final active = _blocs[_step];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.account_balance_outlined, color: AppColors.gold, size: 20),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Architecture interactive : Texte Argumentatif & Dissertation',
                  style: TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontWeight: FontWeight.bold,
                    fontSize: 15.5,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 4 blocs d'architecture cliquables
          Row(
            children: List.generate(_blocs.length, (i) {
              final bool sel = i == _step;
              final titles = ['Intro', 'Thèse', 'Nuance', 'Concl.'];
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: InkWell(
                    onTap: () => setState(() => _step = i),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.navy : AppColors.card.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: sel ? AppColors.gold : AppColors.border,
                          width: sel ? 1.4 : 0.9,
                        ),
                      ),
                      child: Text(
                        titles[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: sel ? Colors.white : AppColors.navy,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppColors.card.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(8),
              border: const Border(left: BorderSide(color: AppColors.navy, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active.$1,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  active.$2,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: AppColors.gold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ...active.$3.map((pt) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
                          Expanded(
                            child: Text(
                              pt,
                              style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, color: AppColors.ink, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
