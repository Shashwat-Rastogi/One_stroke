/// Game state model for tracking the current gameplay session.
class GameState {
  // Current game mode
  final String mode; // 'endless' or 'daily'

  // Timer (endless mode)
  double timeRemaining;

  // Score tracking
  int score;
  int shapesCompleted;
  int combo;
  double comboMultiplier;
  int longestCombo;
  double bestAccuracy;
  double totalAccuracy;
  int totalAttempts;

  // Current shape tracking
  bool isDrawing;
  bool shapeActive;

  // Stars and coins earned this session
  int starsEarned;
  int coinsEarned;
  int xpEarned;

  GameState({
    this.mode = 'endless',
    this.timeRemaining = 60.0,
    this.score = 0,
    this.shapesCompleted = 0,
    this.combo = 0,
    this.comboMultiplier = 1.0,
    this.longestCombo = 0,
    this.bestAccuracy = 0.0,
    this.totalAccuracy = 0.0,
    this.totalAttempts = 0,
    this.isDrawing = false,
    this.shapeActive = false,
    this.starsEarned = 0,
    this.coinsEarned = 0,
    this.xpEarned = 0,
  });

  /// Average accuracy across all attempts this session
  double get averageAccuracy =>
      totalAttempts > 0 ? totalAccuracy / totalAttempts : 0.0;

  /// Performance grade based on average accuracy
  String get grade {
    final avg = averageAccuracy;
    if (avg >= 95) return 'S+';
    if (avg >= 90) return 'S';
    if (avg >= 80) return 'A';
    if (avg >= 70) return 'B';
    if (avg >= 60) return 'C';
    if (avg >= 50) return 'D';
    return 'F';
  }

  /// Reset for a new game
  void reset() {
    timeRemaining = 60.0;
    score = 0;
    shapesCompleted = 0;
    combo = 0;
    comboMultiplier = 1.0;
    longestCombo = 0;
    bestAccuracy = 0.0;
    totalAccuracy = 0.0;
    totalAttempts = 0;
    isDrawing = false;
    shapeActive = false;
    starsEarned = 0;
    coinsEarned = 0;
    xpEarned = 0;
  }

  /// Update combo after a successful trace
  void incrementCombo() {
    combo++;
    if (combo > longestCombo) longestCombo = combo;
    // Combo multiplier: 1, 1.5, 2, 2.5, 3, 4, 5
    if (combo <= 3) {
      comboMultiplier = 1.0 + (combo - 1) * 0.5;
    } else if (combo == 4) {
      comboMultiplier = 3.0;
    } else if (combo == 5) {
      comboMultiplier = 4.0;
    } else {
      comboMultiplier = 5.0;
    }
  }

  /// Reset combo after a failed trace
  void resetCombo() {
    combo = 0;
    comboMultiplier = 1.0;
  }
}
