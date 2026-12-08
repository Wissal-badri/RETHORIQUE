import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class SchemaTheatreWidget extends StatefulWidget {
  const SchemaTheatreWidget({super.key});

  @override
  State<SchemaTheatreWidget> createState() => _SchemaTheatreWidgetState();
}

class _SchemaTheatreWidgetState extends State<SchemaTheatreWidget> {
  int _selected = 0;

  static const _etapes = [
    (
      '1. Exposition',
      'Acte I (Début)',
      'Présente le lieu, l’époque, les personnages et le conflit naissant dès les premières scènes (ou via le Prologue dans Antigone).',
      'Outils clés : Didascalies initiales, double énonciation.',
    ),
    (
      '2. Nœud dramatique',
      'Déclenchement du conflit',
      'Un obstacle majeur ou une transgression (ex. : Antigone qui enterre Polynice) rend la confrontation inévitable.',
      'Outils clés : Répliques vives, opposition de valeurs.',
    ),
    (
      '3. Péripéties & Confrontations',
      'Montée de la tension',
      'Coups de théâtre, débats (face-à-face Antigone / Créon), tirades, apartés et monologues qui font évoluer la crise.',
      'Outils clés : Tirade, monologue, stichomythie, coup de théâtre.',
    ),
    (
      '4. Dénouement',
      'Issue finale',
      'Résolution définitive du conflit : mort fatale dans la tragédie (catharsis) ou réconciliation/mariage dans la comédie.',
      'Outils clés : Fatalité tragique ou morale comique.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final active = _etapes[_selected];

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
                child: Icon(Icons.theater_comedy_outlined, color: AppColors.gold, size: 20),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Architecture dramatique d’une pièce de théâtre',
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

          // Frise des 4 étapes théâtrales
          Row(
            children: List.generate(_etapes.length, (i) {
              final bool sel = i == _selected;
              final labels = ['Exposition', 'Nœud', 'Péripéties', 'Dénouement'];
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: InkWell(
                    onTap: () => setState(() => _selected = i),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 3),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.navy : AppColors.card.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: sel ? AppColors.gold : AppColors.border,
                          width: sel ? 1.4 : 0.9,
                        ),
                      ),
                      child: Text(
                        labels[i],
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontSize: 11,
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
              border: const Border(left: BorderSide(color: AppColors.gold, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${active.$1} — ${active.$2}',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  active.$3,
                  style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, color: AppColors.ink, height: 1.45),
                ),
                const SizedBox(height: 6),
                Text(
                  active.$4,
                  style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 12.5, fontStyle: FontStyle.italic, color: AppColors.gold, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
