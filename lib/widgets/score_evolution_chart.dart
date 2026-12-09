import 'package:flutter/material.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';

class ScoreEvolutionChart extends StatelessWidget {
  final List<EvolutionPoint> points;
  final double height;

  const ScoreEvolutionChart({
    super.key,
    required this.points,
    this.height = 170,
  });

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    if (points.isEmpty) {
      return Container(
        height: 110,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: rc.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: rc.border),
        ),
        child: Text(
          'Effectuez quelques exercices ou examens blancs pour voir votre courbe de progression.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontStyle: FontStyle.italic,
            fontSize: 13.5,
            color: rc.ink.withValues(alpha: 0.7),
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _EvolutionPainter(points: points, rc: rc),
      ),
    );
  }
}

class _EvolutionPainter extends CustomPainter {
  final List<EvolutionPoint> points;
  final RhetoriqueColors rc;

  _EvolutionPainter({required this.points, required this.rc});

  @override
  void paint(Canvas canvas, Size size) {
    const padLeft = 34.0;
    const padRight = 14.0;
    const padTop = 14.0;
    const padBottom = 26.0;

    final w = size.width - padLeft - padRight;
    final h = size.height - padTop - padBottom;
    if (w <= 0 || h <= 0) return;

    final gridPaint = Paint()
      ..color = rc.border.withValues(alpha: 0.6)
      ..strokeWidth = 0.9;

    // Lignes horizontales 0%, 50%, 100%
    for (final pct in [0, 50, 100]) {
      final y = padTop + h * (1 - pct / 100.0);
      canvas.drawLine(Offset(padLeft, y), Offset(padLeft + w, y), gridPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: '$pct%',
          style: TextStyle(fontSize: 9.5, color: rc.ink.withValues(alpha: 0.65)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(2, y - tp.height / 2));
    }

    final coords = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1 ? padLeft + w / 2 : padLeft + (w * i / (points.length - 1));
      final y = padTop + h * (1 - (points[i].pourcentage.clamp(0.0, 100.0) / 100.0));
      coords.add(Offset(x, y));
    }

    // Aire sous la courbe
    if (coords.length >= 2) {
      final area = Path()..moveTo(coords.first.dx, padTop + h);
      for (final c in coords) {
        area.lineTo(c.dx, c.dy);
      }
      area.lineTo(coords.last.dx, padTop + h);
      area.close();

      canvas.drawPath(
        area,
        Paint()..color = rc.gold.withValues(alpha: 0.18),
      );

      final line = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (int i = 1; i < coords.length; i++) {
        line.lineTo(coords[i].dx, coords[i].dy);
      }
      canvas.drawPath(
        line,
        Paint()
          ..color = rc.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }

    // Points + dates (premier, milieu, dernier)
    final dotPaint = Paint()..color = rc.primaryText;
    for (int i = 0; i < coords.length; i++) {
      canvas.drawCircle(coords[i], 3.8, dotPaint);
      final showLabel = i == 0 || i == coords.length - 1 || (coords.length >= 5 && i == coords.length ~/ 2);
      if (showLabel) {
        final tp = TextPainter(
          text: TextSpan(
            text: points[i].label,
            style: TextStyle(fontSize: 9.5, color: rc.ink.withValues(alpha: 0.72)),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset((coords[i].dx - tp.width / 2).clamp(padLeft, size.width - tp.width), padTop + h + 6));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EvolutionPainter oldDelegate) => true;
}
