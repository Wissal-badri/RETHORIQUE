import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class SchemaVoixPassiveWidget extends StatefulWidget {
  const SchemaVoixPassiveWidget({super.key});

  @override
  State<SchemaVoixPassiveWidget> createState() => _SchemaVoixPassiveWidgetState();
}

class _SchemaVoixPassiveWidgetState extends State<SchemaVoixPassiveWidget> {
  int _tenseIdx = 0;

  static const _tenses = [
    ('Présent', 'Le professeur explique la leçon.', 'La leçon est expliquée par le professeur.'),
    ('Imparfait', 'Le professeur expliquait la leçon.', 'La leçon était expliquée par le professeur.'),
    ('Passé composé', 'Le professeur a expliqué la leçon.', 'La leçon a été expliquée par le professeur.'),
    ('Passé simple', 'Le professeur expliqua la leçon.', 'La leçon fut expliquée par le professeur.'),
    ('Futur simple', 'Le professeur expliquera la leçon.', 'La leçon sera expliquée par le professeur.'),
  ];

  @override
  Widget build(BuildContext context) {
    final active = _tenses[_tenseIdx];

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
                child: Icon(Icons.swap_vert_circle_outlined, color: AppColors.gold, size: 20),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Mécanisme interactif : Voix Active ↔ Voix Passive',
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
          const SizedBox(height: 10),

          // Sélecteur de temps
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(_tenses.length, (i) {
              final bool sel = i == _tenseIdx;
              return ChoiceChip(
                label: Text(_tenses[i].$1),
                selected: sel,
                onSelected: (_) => setState(() => _tenseIdx = i),
                selectedColor: AppColors.navy,
                backgroundColor: AppColors.card,
                labelStyle: TextStyle(
                  fontFamily: AppTheme.fontTinos,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: sel ? Colors.white : AppColors.navy,
                ),
                side: BorderSide(color: sel ? AppColors.gold : AppColors.border),
              );
            }),
          ),
          const SizedBox(height: 12),

          // Voix active
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppColors.card.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'VOIX ACTIVE (Sujet + Verbe + COD)',
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: 0.8, color: AppColors.gold),
                ),
                const SizedBox(height: 4),
                Text(
                  active.$2,
                  style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14.5, fontWeight: FontWeight.bold, color: AppColors.navy),
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.arrow_downward_rounded, color: AppColors.gold, size: 18),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'COD → Sujet  •  Être au temps actif + P.P. accordé  •  Sujet → par + C. d’agent',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 11.5, fontStyle: FontStyle.italic, color: AppColors.ink),
                  ),
                ),
              ],
            ),
          ),

          // Voix passive
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppColors.navy.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: const Border(left: BorderSide(color: AppColors.navy, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'VOIX PASSIVE (Nouveau Sujet + Être + P.P. + par + Agent)',
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: 0.8, color: AppColors.navy),
                ),
                const SizedBox(height: 4),
                Text(
                  active.$3,
                  style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 14.5, fontWeight: FontWeight.bold, color: AppColors.navy),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
