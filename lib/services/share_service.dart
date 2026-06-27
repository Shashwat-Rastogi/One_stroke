import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../theme/colors.dart';

/// Service for generating share cards and sharing them.
class ShareService {
  /// Generate a share card image and share it via the native share sheet.
  ///
  /// [drawnPoints] - Player's drawn stroke points (in normalized 0-1 space)
  /// [targetPoints] - Target shape points (in normalized 0-1 space)
  /// [accuracy] - Accuracy percentage
  /// [grade] - Performance grade string
  /// [shapeName] - Name of the shape
  /// [score] - Total score (for endless mode)
  /// [shapesCompleted] - Number of shapes completed (for endless mode)
  /// [isDailyChallenge] - Whether this is a daily challenge result
  /// [strokeColor] - Player's stroke color
  static Future<void> shareResult({
    required List<Offset> drawnPoints,
    required List<Offset> targetPoints,
    required double accuracy,
    required String grade,
    required String shapeName,
    int? score,
    int? shapesCompleted,
    bool isDailyChallenge = false,
    required Color strokeColor,
  }) async {
    try {
      // Generate share card image
      final imageBytes = await _generateShareCard(
        drawnPoints: drawnPoints,
        targetPoints: targetPoints,
        accuracy: accuracy,
        grade: grade,
        shapeName: shapeName,
        score: score,
        shapesCompleted: shapesCompleted,
        isDailyChallenge: isDailyChallenge,
        strokeColor: strokeColor,
      );

      // Save to temp file
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/one_stroke_share.png');
      await file.writeAsBytes(imageBytes);

      // Caption text
      final caption = isDailyChallenge
          ? "I traced today's One Stroke shape \"$shapeName\" with ${accuracy.round()}% accuracy — your turn! 🎯"
          : "I scored $score on One Stroke with ${accuracy.round()}% average accuracy — can you beat me? 🎯";

      // Share via native share sheet
      await Share.shareXFiles(
        [XFile(file.path)],
        text: caption,
      );
    } catch (e) {
      debugPrint('Share error: $e');
    }
  }

  /// Generate the share card PNG as bytes
  static Future<Uint8List> _generateShareCard({
    required List<Offset> drawnPoints,
    required List<Offset> targetPoints,
    required double accuracy,
    required String grade,
    required String shapeName,
    int? score,
    int? shapesCompleted,
    bool isDailyChallenge = false,
    required Color strokeColor,
  }) async {
    const width = 1080.0;
    const height = 1350.0;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width, height));

    // Background gradient
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0D0D0D), Color(0xFF1A1A2E), Color(0xFF16213E)],
      ).createShader(Rect.fromLTWH(0, 0, width, height));
    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), bgPaint);

    // Title
    final titlePainter = TextPainter(
      text: const TextSpan(
        text: 'One Stroke',
        style: TextStyle(
          color: Colors.white,
          fontSize: 48,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    titlePainter.paint(canvas, Offset((width - titlePainter.width) / 2, 60));

    // Shape name
    final namePainter = TextPainter(
      text: TextSpan(
        text: isDailyChallenge ? "Today's Shape: $shapeName" : shapeName,
        style: TextStyle(
          color: Colors.white.withOpacity(0.7),
          fontSize: 28,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    namePainter.paint(canvas, Offset((width - namePainter.width) / 2, 130));

    // Draw the player's stroke in a centered area
    const drawArea = Rect.fromLTWH(140, 200, 800, 700);

    // Target outline (faint)
    if (targetPoints.length > 1) {
      final targetPath = Path();
      targetPath.moveTo(
        drawArea.left + targetPoints[0].dx * drawArea.width,
        drawArea.top + targetPoints[0].dy * drawArea.height,
      );
      for (int i = 1; i < targetPoints.length; i++) {
        targetPath.lineTo(
          drawArea.left + targetPoints[i].dx * drawArea.width,
          drawArea.top + targetPoints[i].dy * drawArea.height,
        );
      }
      canvas.drawPath(
        targetPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Colors.white.withOpacity(0.2)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }

    // Player's drawn stroke
    if (drawnPoints.length > 1) {
      final drawnPath = Path();
      drawnPath.moveTo(
        drawArea.left + drawnPoints[0].dx * drawArea.width,
        drawArea.top + drawnPoints[0].dy * drawArea.height,
      );
      for (int i = 1; i < drawnPoints.length; i++) {
        if (i < drawnPoints.length - 1) {
          final mid = Offset(
            (drawnPoints[i].dx + drawnPoints[i + 1].dx) / 2,
            (drawnPoints[i].dy + drawnPoints[i + 1].dy) / 2,
          );
          drawnPath.quadraticBezierTo(
            drawArea.left + drawnPoints[i].dx * drawArea.width,
            drawArea.top + drawnPoints[i].dy * drawArea.height,
            drawArea.left + mid.dx * drawArea.width,
            drawArea.top + mid.dy * drawArea.height,
          );
        } else {
          drawnPath.lineTo(
            drawArea.left + drawnPoints[i].dx * drawArea.width,
            drawArea.top + drawnPoints[i].dy * drawArea.height,
          );
        }
      }
      canvas.drawPath(
        drawnPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = strokeColor
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Grade
    final gradePainter = TextPainter(
      text: TextSpan(
        text: grade,
        style: TextStyle(
          color: _gradeColor(grade),
          fontSize: 72,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    gradePainter.paint(canvas, Offset((width - gradePainter.width) / 2, 930));

    // Accuracy
    final accPainter = TextPainter(
      text: TextSpan(
        text: '${accuracy.round()}% Accuracy',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 36,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    accPainter.paint(canvas, Offset((width - accPainter.width) / 2, 1020));

    // Score (endless mode)
    if (score != null) {
      final scorePainter = TextPainter(
        text: TextSpan(
          text: 'Score: $score  |  Shapes: $shapesCompleted',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 24,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      scorePainter.paint(canvas, Offset((width - scorePainter.width) / 2, 1080));
    }

    // CTA
    final ctaPainter = TextPainter(
      text: TextSpan(
        text: 'Can you beat me? 🎯',
        style: TextStyle(
          color: Colors.white.withOpacity(0.5),
          fontSize: 22,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    ctaPainter.paint(canvas, Offset((width - ctaPainter.width) / 2, 1280));

    // Convert to image
    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    return byteData!.buffer.asUint8List();
  }

  static Color _gradeColor(String grade) {
    switch (grade) {
      case 'S+': return AppColors.gold;
      case 'S': return AppColors.coral;
      case 'A': return AppColors.teal;
      case 'B': return const Color(0xFF45B7D1);
      case 'C': return AppColors.warning;
      case 'D': return const Color(0xFFFF8A65);
      default: return AppColors.error;
    }
  }
}
