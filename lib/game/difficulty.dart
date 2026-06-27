/// Difficulty progression system for Endless Mode.
/// Shapes become harder and accuracy requirements increase over time.
class DifficultySystem {
  /// Get the minimum accuracy threshold based on shapes completed
  static double getAccuracyThreshold(int shapesCompleted) {
    // Start at 70%, increase by 0.5% every 5 shapes, cap at 85%
    final increase = (shapesCompleted ~/ 5) * 0.5;
    return (70.0 + increase).clamp(70.0, 85.0);
  }

  /// Get difficulty weight distribution based on shapes completed.
  /// Returns a map of difficulty -> weight (probability).
  static Map<String, double> getDifficultyWeights(int shapesCompleted) {
    if (shapesCompleted < 5) {
      // Early game: mostly easy
      return {'easy': 0.8, 'medium': 0.2, 'hard': 0.0};
    } else if (shapesCompleted < 15) {
      // Mid game: mix of easy and medium
      return {'easy': 0.5, 'medium': 0.4, 'hard': 0.1};
    } else if (shapesCompleted < 30) {
      // Late game: balanced
      return {'easy': 0.25, 'medium': 0.45, 'hard': 0.3};
    } else {
      // Endgame: mostly hard
      return {'easy': 0.1, 'medium': 0.35, 'hard': 0.55};
    }
  }

  /// Select a difficulty level based on weights and a random value (0.0-1.0)
  static String selectDifficulty(int shapesCompleted, double randomValue) {
    final weights = getDifficultyWeights(shapesCompleted);
    double cumulative = 0.0;

    for (final entry in weights.entries) {
      cumulative += entry.value;
      if (randomValue <= cumulative) return entry.key;
    }

    return 'easy';
  }
}
