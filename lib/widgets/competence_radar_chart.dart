import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';

class CompetenceRadarChart extends StatelessWidget {
  final List<CompetenceStat> stats;
  final double size;

  const CompetenceRadarChart({
    super.key,
    required this.stats,
    this.size = 260,
  });

  @override
  Widget build(BuildContext context) {
    final rc = context.rc;
    return SizedBox(
      height: size,
      width: double.infinity,
      child: CustomPaint(
        painter: _RadarPainter(stats: stats, rc: rc),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final List<CompetenceStat> stats;
  final RhetoriqueColors rc;

  _RadarPainter({required this.stats, required this.rc});

  @override
  void paint(Canvas canvas, Size size) {
    if (stats.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.34;
    final count = stats.length;
    final stepAngle = (2 * math.pi) / count;

    final gridPaint = Paint()
      ..color = rc.border.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // 4 niveaux concentriques (25%, 50%, 75%, 100%)
    for (int ring = 1; ring <= 4; ring++) {
      final r = radius * (ring / 4);
      final path = Path();
      for (int i = 0; i < count; i++) {
        final angle = -math.pi / 2 + i * stepAngle;
        final pt = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    // Axes & libellés
    for (int i = 0; i < count; i++) {
      final angle = -math.pi / 2 + i * stepAngle;
      final end = Offset(center.dx + radius * math.cos(angle), center.dy + radius * math.sin(angle));
      canvas.drawLine(center, end, gridPaint);

      final labelRadius = radius + 24;
      final labelCenter = Offset(
        center.dx + labelRadius * math.cos(angle),
        center.dy + labelRadius * math.sin(angle),
      );
      final shortLabel = _shortLabel(stats[i].code);
      final tp = TextPainter(
        text: TextSpan(
          text: shortLabel,
          style: TextStyle(
            fontFamily: AppTheme.fontTinos,
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: rc.primaryText,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 74);

      tp.paint(canvas, Offset(labelCenter.dx - tp.width / 2, labelCenter.dy - tp.height / 2));
    }

    // Polygone de réussite de l'élève
    final dataPath = Path();
    final points = <Offset>[];
    for (int i = 0; i < count; i++) {
      final ratio = (stats[i].pourcentage / 100.0).clamp(0.06, 1.0);
      final angle = -math.pi / 2 + i * stepAngle;
      final pt = Offset(
        center.dx + radius * ratio * math.cos(angle),
        center.dy + radius * ratio * math.sin(angle),
      );
      points.add(pt);
      if (i == 0) {
        dataPath.moveTo(pt.dx, pt.dy);
      } else {
        dataPath.lineTo(pt.dx, pt.dy);
      }
    }
    dataPath.close();

    final fillPaint = Paint()
      ..color = rc.gold.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = rc.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawPath(dataPath, fillPaint);
    canvas.drawPath(dataPath, strokePaint);

    final dotPaint = Paint()..color = rc.primaryText;
    for (final pt in points) {
      canvas.drawCircle(pt, 3.2, dotPaint);
    }
  }

  String _shortLabel(String code) {
    switch (code) {
      case 'grammaire':
        return 'Gramm.';
      case 'conjugaison':
        return 'Conjug.';
      case 'orthographe':
        return 'Ortho.';
      case 'lexique':
        return 'Lexique';
      case 'production_ecrite':
        return 'Rédac.';
      case 'lecture_comprehension':
        return 'Lecture';
      case 'litterature':
        return 'Littér.';
      case 'style':
        return 'Style';
      default:
        return code;
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) => true;
}
