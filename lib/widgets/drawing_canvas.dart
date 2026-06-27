import 'dart:math';
import 'package:flutter/material.dart';
import '../data/constants.dart';

/// CustomPainter for the main game drawing canvas.
/// Renders the target shape outline and the player's drawn stroke.
class DrawingCanvas extends CustomPainter {
  final List<Offset> targetPoints; // normalized 0-1
  final List<Offset> drawnPoints; // canvas coordinates
  final Color strokeColor;
  final Color targetColor;
  final bool showDashed; // true = dashed target, false = solid (result screen)
  final bool showTarget;
  final double canvasScale;

  DrawingCanvas({
    required this.targetPoints,
    required this.drawnPoints,
    required this.strokeColor,
    required this.targetColor,
    this.showDashed = true,
    this.showTarget = true,
    this.canvasScale = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (showTarget) {
      _drawTargetShape(canvas, size);
    }
    _drawPlayerStroke(canvas, size);
  }

  /// Draw the target shape outline (dashed or solid)
  void _drawTargetShape(Canvas canvas, Size size) {
    if (targetPoints.length < 2) return;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = targetColor
      ..strokeWidth = GameConstants.targetStrokeWidth * canvasScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Scale normalized points to canvas size
    final scaledPoints = targetPoints.map((p) =>
      Offset(p.dx * size.width, p.dy * size.height)
    ).toList();

    if (showDashed) {
      // Draw as dashed line
      _drawDashedPath(canvas, scaledPoints, paint);
    } else {
      // Draw as solid line
      final path = Path();
      path.moveTo(scaledPoints[0].dx, scaledPoints[0].dy);
      for (int i = 1; i < scaledPoints.length; i++) {
        path.lineTo(scaledPoints[i].dx, scaledPoints[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  /// Draw dashed line along path
  void _drawDashedPath(Canvas canvas, List<Offset> points, Paint paint) {
    final dashLen = GameConstants.targetDashLength * canvasScale;
    final gapLen = GameConstants.targetDashGap * canvasScale;

    double drawn = 0;
    bool isDash = true;

    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      final segLen = (p2 - p1).distance;
      if (segLen == 0) continue;

      final dx = (p2.dx - p1.dx) / segLen;
      final dy = (p2.dy - p1.dy) / segLen;

      double pos = 0;
      while (pos < segLen) {
        final remain = isDash ? dashLen - drawn : gapLen - drawn;
        final available = segLen - pos;
        final step = min(remain, available);

        if (isDash) {
          canvas.drawLine(
            Offset(p1.dx + dx * pos, p1.dy + dy * pos),
            Offset(p1.dx + dx * (pos + step), p1.dy + dy * (pos + step)),
            paint,
          );
        }

        pos += step;
        drawn += step;

        if (drawn >= (isDash ? dashLen : gapLen)) {
          isDash = !isDash;
          drawn = 0;
        }
      }
    }
  }

  /// Draw the player's stroke with quadratic Bézier smoothing
  void _drawPlayerStroke(Canvas canvas, Size size) {
    if (drawnPoints.length < 2) return;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = strokeColor
      ..strokeWidth = GameConstants.strokeWidth * canvasScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // Optional: add glow effect
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = strokeColor.withOpacity(0.3)
      ..strokeWidth = (GameConstants.strokeWidth + 6) * canvasScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * canvasScale)
      ..isAntiAlias = true;

    final path = Path();
    path.moveTo(drawnPoints[0].dx, drawnPoints[0].dy);

    // Quadratic Bézier smoothing
    for (int i = 1; i < drawnPoints.length; i++) {
      if (i < drawnPoints.length - 1) {
        final mid = Offset(
          (drawnPoints[i].dx + drawnPoints[i + 1].dx) / 2,
          (drawnPoints[i].dy + drawnPoints[i + 1].dy) / 2,
        );
        path.quadraticBezierTo(
          drawnPoints[i].dx, drawnPoints[i].dy,
          mid.dx, mid.dy,
        );
      } else {
        path.lineTo(drawnPoints[i].dx, drawnPoints[i].dy);
      }
    }

    // Draw glow first, then the actual stroke
    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant DrawingCanvas oldDelegate) {
    return drawnPoints.length != oldDelegate.drawnPoints.length ||
        targetPoints != oldDelegate.targetPoints ||
        strokeColor != oldDelegate.strokeColor ||
        showDashed != oldDelegate.showDashed;
  }
}
