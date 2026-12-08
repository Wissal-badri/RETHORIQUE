import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class SchemaNarratifWidget extends StatefulWidget {
  const SchemaNarratifWidget({super.key});

  @override
  State<SchemaNarratifWidget> createState() => _SchemaNarratifWidgetState();
}

class _SchemaNarratifWidgetState extends State<SchemaNarratifWidget> {
  int _selected = 0;

  static const _etapes = [
    (
      '1. Situation initiale',
      'Équilibre de départ',
      'Imparfait',
      'Présente le cadre (lieu, époque) et les personnages dans un état stable et calme.',
      '« Il était une fois un jeune garçon qui vivait paisiblement à Fès… »',
    ),
    (
      '2. Élément perturbateur',
      'Rupture soudaine',
      'Passé simple',
      'Un événement inattendu brise l’équilibre initial et lance l’intrigue (soudain, un jour…).',
      '« Un matin, le père perdit tout son capital au souk… »',
    ),
    (
      '3. Péripéties',
      'Actions & épreuves',
      'Passé simple / Imparfait',
      'Série d’actions, d’obstacles et de rebondissements que le héros doit affronter.',
      '« Le père partit aux moissons ; la mère consulta le voyant ; l’enfant tomba malade… »',
    ),
    (
      '4. Élément de résolution',
      'Dénouement',
      'Passé simple',
      'L’événement décisif qui met fin au problème ou au conflit principal.',
      '« Enfin, après un long mois d’attente, le père revint sain et sauf… »',
    ),
    (
      '5. Situation finale',
      'Nouvel équilibre',
      'Imparfait / Passé simple',
      'Retour au calme (heureux ou malheureux) : le personnage a évolué.',
      '« La joie revint dans la maison et l’enfant rouvrit sa Boîte à Merveilles. »',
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
                child: Icon(Icons.show_chart_rounded, color: AppColors.gold, size: 20),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Courbe interactive du Schéma Narratif (5 étapes)',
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

          // Courbe de tension dramatique
          SizedBox(
            height: 78,
            child: CustomPaint(
              painter: _NarrativeCurvePainter(selectedIndex: _selected),
            ),
          ),
          const SizedBox(height: 8),

          // Boutons numérotés 1..5
          Row(
            children: List.generate(_etapes.length, (i) {
              final bool sel = i == _selected;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: InkWell(
                    onTap: () => setState(() => _selected = i),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.navy : AppColors.card.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: sel ? AppColors.gold : AppColors.border,
                          width: sel ? 1.4 : 0.9,
                        ),
                      ),
                      child: Text(
                        '${i + 1}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.fontTinos,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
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

          // Détail de l'étape sélectionnée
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
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      active.$1,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontTinos,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.navy,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.navy,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        active.$3,
                        style: const TextStyle(fontSize: 10.5, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  active.$4,
                  style: const TextStyle(fontFamily: AppTheme.fontTinos, fontSize: 13.5, color: AppColors.ink, height: 1.45),
                ),
                const SizedBox(height: 6),
                Text(
                  active.$5,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontTinos,
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: AppColors.navy,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrativeCurvePainter extends CustomPainter {
  final int selectedIndex;
  _NarrativeCurvePainter({required this.selectedIndex});

  @override
  void paint(Canvas canvas, Size size) {
    final pts = <Offset>[
      Offset(size.width * 0.08, size.height * 0.78),
      Offset(size.width * 0.29, size.height * 0.56),
      Offset(size.width * 0.50, size.height * 0.18),
      Offset(size.width * 0.71, size.height * 0.50),
      Offset(size.width * 0.92, size.height * 0.75),
    ];

    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (int i = 0; i < pts.length - 1; i++) {
      final mid = Offset((pts[i].dx + pts[i + 1].dx) / 2, (pts[i].dy + pts[i + 1].dy) / 2);
      path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
    }
    path.lineTo(pts.last.dx, pts.last.dy);

    final curvePaint = Paint()
      ..color = AppColors.navy.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, curvePaint);

    for (int i = 0; i < pts.length; i++) {
      final bool isSel = i == selectedIndex;
      canvas.drawCircle(
        pts[i],
        isSel ? 7.5 : 4.5,
        Paint()..color = isSel ? AppColors.gold : AppColors.navy,
      );
      if (isSel) {
        canvas.drawCircle(
          pts[i],
          10.5,
          Paint()
            ..color = AppColors.gold.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NarrativeCurvePainter oldDelegate) =>
      oldDelegate.selectedIndex != selectedIndex;
}
