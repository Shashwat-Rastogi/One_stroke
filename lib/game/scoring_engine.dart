import 'dart:math';
import 'dart:ui';

/// Scoring engine for calculating accuracy between player's stroke and target shape.
class ScoringEngine {
  /// Calculate accuracy score (0-100) between drawn path and target shape.
  ///
  /// [drawnPoints] - Player's drawn stroke as list of Offset points (in canvas coordinates)
  /// [targetPoints] - Target shape points as list of Offset points (in canvas coordinates)
  /// [canvasSize] - Size of the canvas for normalization
  /// [sampleCount] - Number of points to sample along the target path
  static double calculateAccuracy({
    required List<Offset> drawnPoints,
    required List<Offset> targetPoints,
    required Size canvasSize,
    int sampleCount = 50,
  }) {
    if (drawnPoints.isEmpty || targetPoints.length < 2) return 0.0;

    // Sample evenly-spaced points along the target path
    final sampledTargetPoints = _samplePointsAlongPath(targetPoints, sampleCount);

    // The maximum distance we consider (diagonal of the canvas)
    final maxDist = canvasSize.width * 0.25; // tolerance threshold

    double totalDistance = 0.0;

    // For each sampled target point, find minimum distance to any drawn point
    for (final targetPt in sampledTargetPoints) {
      double minDist = double.infinity;

      // Check distance to drawn line segments (not just points) for better accuracy
      for (int i = 0; i < drawnPoints.length - 1; i++) {
        final dist = _pointToSegmentDistance(targetPt, drawnPoints[i], drawnPoints[i + 1]);
        if (dist < minDist) minDist = dist;
      }

      // Also check distance to individual drawn points
      for (final drawnPt in drawnPoints) {
        final dist = (targetPt - drawnPt).distance;
        if (dist < minDist) minDist = dist;
      }

      totalDistance += minDist;
    }

    // Average distance
    final avgDistance = totalDistance / sampledTargetPoints.length;

    // Convert to accuracy percentage (0-100)
    // 0 distance = 100%, maxDist or more = 0%
    final accuracy = max(0.0, min(100.0, (1.0 - avgDistance / maxDist) * 100.0));

    return accuracy;
  }

  /// Calculate points earned for a shape clear
  static int calculatePoints(double accuracy, double difficultyMultiplier, double comboMultiplier) {
    return (accuracy * difficultyMultiplier * comboMultiplier / 10.0).round();
  }

  /// Sample evenly-spaced points along a polyline path
  static List<Offset> _samplePointsAlongPath(List<Offset> path, int count) {
    if (path.length < 2) return path;

    // Calculate total path length
    double totalLength = 0.0;
    final segmentLengths = <double>[];
    for (int i = 0; i < path.length - 1; i++) {
      final len = (path[i + 1] - path[i]).distance;
      segmentLengths.add(len);
      totalLength += len;
    }

    if (totalLength == 0) return [path.first];

    final sampled = <Offset>[];
    final spacing = totalLength / (count - 1);

    double accumulated = 0.0;
    int segIdx = 0;
    double segProgress = 0.0;

    for (int i = 0; i < count; i++) {
      final targetDist = i * spacing;

      // Walk along segments to find the position
      while (segIdx < segmentLengths.length - 1 &&
          accumulated + segmentLengths[segIdx] < targetDist) {
        accumulated += segmentLengths[segIdx];
        segIdx++;
      }

      if (segIdx < segmentLengths.length && segmentLengths[segIdx] > 0) {
        segProgress = (targetDist - accumulated) / segmentLengths[segIdx];
        segProgress = segProgress.clamp(0.0, 1.0);
      } else {
        segProgress = 0.0;
      }

      final p1 = path[segIdx];
      final p2 = path[min(segIdx + 1, path.length - 1)];
      sampled.add(Offset.lerp(p1, p2, segProgress)!);
    }

    return sampled;
  }

  /// Calculate minimum distance from a point to a line segment
  static double _pointToSegmentDistance(Offset point, Offset segA, Offset segB) {
    final dx = segB.dx - segA.dx;
    final dy = segB.dy - segA.dy;
    final lenSq = dx * dx + dy * dy;

    if (lenSq == 0) return (point - segA).distance;

    double t = ((point.dx - segA.dx) * dx + (point.dy - segA.dy) * dy) / lenSq;
    t = t.clamp(0.0, 1.0);

    final proj = Offset(segA.dx + t * dx, segA.dy + t * dy);
    return (point - proj).distance;
  }
}
