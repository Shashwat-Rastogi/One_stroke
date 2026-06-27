/// Shape model representing a single traceable outline.
/// Points are normalized to 0.0-1.0 coordinate space.
class Shape {
  final String id;
  final String name;
  final String difficulty; // 'easy', 'medium', 'hard'
  final List<Map<String, double>> points;

  const Shape({
    required this.id,
    required this.name,
    required this.difficulty,
    required this.points,
  });

  /// Difficulty multiplier for scoring
  double get difficultyMultiplier {
    switch (difficulty) {
      case 'hard':
        return 2.5;
      case 'medium':
        return 1.5;
      default:
        return 1.0;
    }
  }
}

/// ShapePack model representing a themed collection of shapes.
class ShapePack {
  final String id;
  final String name;
  final String icon; // emoji icon
  final int starCost;
  final int coinCost;
  final bool unlockedByDefault;
  final List<Shape> shapes;

  const ShapePack({
    required this.id,
    required this.name,
    required this.icon,
    required this.starCost,
    required this.coinCost,
    this.unlockedByDefault = true,
    required this.shapes,
  });
}
