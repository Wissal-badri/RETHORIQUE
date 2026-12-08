import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class SchemaActancielWidget extends StatefulWidget {
  const SchemaActancielWidget({super.key});

  @override
  State<SchemaActancielWidget> createState() => _SchemaActancielWidgetState();
}

class _SchemaActancielWidgetState extends State<SchemaActancielWidget> {
  int _selected = 0;

  static const _actants = [
    (
      'Destinateur',
      'Axe de la communication',
      'Force, personne ou valeur qui pousse le héros à agir et lance la mission.',
      'Ex. : Le devoir sacré et l’amour fraternel poussent Antigone à agir.',
    ),
    (
      'Objet',
      'Axe du désir (le but)',
      'Ce que le héros cherche à obtenir, accomplir ou protéger.',
      'Ex. : Offrir une sépulture digne à Polynice ; réussir une quête.',
    ),
    (
      'Destinataire',
      'Axe de la communication',
      'Celui ou ceux qui bénéficient de la réussite de la quête.',
      'Ex. : Le défunt Polynice, la famille ou la communauté tout entière.',
    ),
    (
      'Adjuvants',
      'Axe du pouvoir (alliés)',
      'Personnages, objets magiques ou qualités qui aident le sujet dans sa quête.',
      'Ex. : Le courage, la marraine fée, un ami fidèle, un conseil avisé.',
    ),
    (
      'Sujet (Héros)',
      'Axe du désir (acteur central)',
      'Le personnage principal qui mène l’action et accomplit la quête.',
      'Ex. : Antigone, Cendrillon, ou le héros d’un récit d’aventures.',
    ),
    (
      'Opposants',
      'Axe du pouvoir (obstacles)',
      'Personnages, lois, dangers ou défauts qui empêchent le héros d’atteindre son but.',
      'Ex. : Le décret de Créon, les gardes, la peur, une tempête.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final active = _actants[_selected];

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
                child: Icon(Icons.device_hub_outlined, color: AppColors.gold, size: 20),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Diagramme du Schéma Actanciel (6 pôles)',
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

          // Ligne du haut : Destinateur -> Objet -> Destinataire
          Row(
            children: [
              Expanded(child: _buildNode(0)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: Icon(Icons.arrow_forward, size: 14, color: AppColors.gold),
              ),
              Expanded(child: _buildNode(1, highlightGold: true)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: Icon(Icons.arrow_forward, size: 14, color: AppColors.gold),
              ),
              Expanded(child: _buildNode(2)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Center(
              child: Icon(Icons.arrow_upward_rounded, size: 18, color: AppColors.navy),
            ),
          ),
          // Ligne du bas : Adjuvants -> Sujet <- Opposants
          Row(
            children: [
              Expanded(child: _buildNode(3)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: Icon(Icons.arrow_forward, size: 14, color: AppColors.success),
              ),
              Expanded(child: _buildNode(4, highlightNavy: true)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2),
                child: Icon(Icons.arrow_back, size: 14, color: AppColors.error),
              ),
              Expanded(child: _buildNode(5)),
            ],
          ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(8),
              border: const Border(left: BorderSide(color: AppColors.navy, width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${active.$1.toUpperCase()} — ${active.$2}',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  active.$3,
                  style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, color: AppColors.ink, height: 1.4),
                ),
                const SizedBox(height: 5),
                Text(
                  active.$4,
                  style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13, fontStyle: FontStyle.italic, color: AppColors.navy),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNode(int idx, {bool highlightNavy = false, bool highlightGold = false}) {
    final bool sel = _selected == idx;
    final Color bg = sel
        ? AppColors.navy
        : (highlightGold
            ? AppColors.gold.withValues(alpha: 0.14)
            : (highlightNavy ? AppColors.navy.withValues(alpha: 0.08) : AppColors.card.withValues(alpha: 0.55)));

    return InkWell(
      onTap: () => setState(() => _selected = idx),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: sel ? AppColors.gold : AppColors.border,
            width: sel ? 1.5 : 0.9,
          ),
        ),
        child: Text(
          _actants[idx].$1,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: sel ? Colors.white : AppColors.navy,
          ),
        ),
      ),
    );
  }
}
