import 'dart:math';
import 'package:flutter/material.dart';
import '../models/shape.dart';
import '../models/game_state.dart';
import '../models/player_stats.dart';
import '../data/constants.dart';
import '../game/scoring_engine.dart';
import '../game/daily_seed.dart';
import '../game/difficulty.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../services/ad_service.dart';

/// Central game provider managing all game state and logic.
class GameProvider extends ChangeNotifier {
  final StorageService storage = StorageService();
  final AudioService audio = AudioService();
  final HapticService haptics = HapticService();
  final AdService ads = AdService();

  // Player data
  PlayerStats stats = PlayerStats();

  // Game state
  GameState gameState = GameState();

  // Shape management
  List<ShapePack> allPacks = [];
  Shape? currentShape;
  List<Offset> drawnPoints = [];
  List<Offset> normalizedDrawnPoints = []; // For sharing
  double? lastAccuracy;
  String? lastGrade;

  // Timer
  bool _timerRunning = false;

  // Random
  final Random _random = Random();

  /// Initialize the provider
  Future<void> init(List<ShapePack> packs) async {
    allPacks = packs;
    await storage.init();
    stats = storage.loadStats();
    await ads.init();
    haptics.setEnabled(stats.hapticEnabled);
    audio.setSoundEnabled(stats.soundEnabled);
    notifyListeners();
  }

  /// Save stats to storage
  Future<void> _saveStats() async {
    await storage.saveStats(stats);
  }

  /// Get all unlocked shapes (flattened from unlocked packs)
  List<Shape> get unlockedShapes {
    return allPacks
        .where((p) => p.unlockedByDefault || stats.unlockedPacks.contains(p.id))
        .expand((p) => p.shapes)
        .toList();
  }

  /// Get shapes filtered by difficulty
  List<Shape> getShapesByDifficulty(String difficulty) {
    return unlockedShapes.where((s) => s.difficulty == difficulty).toList();
  }

  /// Get the current stroke color
  Color get strokeColor {
    final idx = stats.selectedColorIndex.clamp(0, StrokeColors.options.length - 1);
    return StrokeColors.options[idx].color;
  }

  // ============== ENDLESS MODE ==============

  /// Start a new Endless Mode game
  void startEndlessGame() {
    gameState = GameState(mode: 'endless');
    drawnPoints.clear();
    normalizedDrawnPoints.clear();
    lastAccuracy = null;
    lastGrade = null;
    _selectNextShape();
    _timerRunning = true;
    notifyListeners();
  }

  /// Select the next shape based on difficulty progression
  void _selectNextShape() {
    final difficulty = DifficultySystem.selectDifficulty(
      gameState.shapesCompleted,
      _random.nextDouble(),
    );

    final candidates = getShapesByDifficulty(difficulty);
    if (candidates.isEmpty) {
      // Fallback to any unlocked shape
      final all = unlockedShapes;
      if (all.isEmpty) return;
      currentShape = all[_random.nextInt(all.length)];
    } else {
      currentShape = candidates[_random.nextInt(candidates.length)];
    }

    gameState.shapeActive = true;
    drawnPoints.clear();
    normalizedDrawnPoints.clear();
    notifyListeners();
  }

  /// Update timer (called from game screen's ticker)
  void updateTimer(double delta) {
    if (!_timerRunning) return;

    gameState.timeRemaining -= delta;
    if (gameState.timeRemaining <= 0) {
      gameState.timeRemaining = 0;
      _timerRunning = false;
      _endEndlessGame();
    }
    notifyListeners();
  }

  /// Start drawing (on pointer down)
  void startDrawing(Offset point) {
    if (!gameState.shapeActive) return;
    gameState.isDrawing = true;
    drawnPoints = [point];
    haptics.lightImpact();
    audio.playDrawStart();
    notifyListeners();
  }

  /// Continue drawing (on pointer move)
  void addDrawPoint(Offset point, Size canvasSize) {
    if (!gameState.isDrawing) return;

    if (drawnPoints.isNotEmpty) {
      // Ensure minimum distance to filter out micro-wobbles
      if ((point - drawnPoints.last).distance < 5.0) return;

      // Check for line intersection with previously drawn segments
      final p3 = drawnPoints.last;
      final p4 = point;

      // We check from i = 0 up to drawnPoints.length - 4 to avoid false positives on sharp corners
      for (int i = 0; i < drawnPoints.length - 3; i++) {
        final p1 = drawnPoints[i];
        final p2 = drawnPoints[i + 1];

        if (_checkSegmentsIntersect(p1, p2, p3, p4)) {
          // Line intersection detected! Rule: no line should intersect while drawing.
          haptics.heavyImpact();
          audio.playComboReset();

          if (gameState.mode == 'daily') {
            endDailyDrawing(canvasSize);
          } else {
            endDrawing(canvasSize);
          }
          return;
        }
      }
    }

    drawnPoints.add(point);
    notifyListeners();
  }

  /// Check if line segment (p1, p2) intersects with line segment (p3, p4)
  bool _checkSegmentsIntersect(Offset p1, Offset p2, Offset p3, Offset p4) {
    int o1 = _orientation(p1, p2, p3);
    int o2 = _orientation(p1, p2, p4);
    int o3 = _orientation(p3, p4, p1);
    int o4 = _orientation(p3, p4, p2);

    if (o1 != o2 && o3 != o4) {
      return true;
    }

    if (o1 == 0 && _onSegment(p1, p3, p2)) return true;
    if (o2 == 0 && _onSegment(p1, p4, p2)) return true;
    if (o3 == 0 && _onSegment(p3, p1, p4)) return true;
    if (o4 == 0 && _onSegment(p3, p2, p4)) return true;

    return false;
  }

  int _orientation(Offset p, Offset q, Offset r) {
    double val = (q.dy - p.dy) * (r.dx - q.dx) - (q.dx - p.dx) * (r.dy - q.dy);
    if (val.abs() < 1e-6) return 0;
    return (val > 0) ? 1 : 2;
  }

  bool _onSegment(Offset p, Offset q, Offset r) {
    if (q.dx <= max(p.dx, r.dx) && q.dx >= min(p.dx, r.dx) &&
        q.dy <= max(p.dy, r.dy) && q.dy >= min(p.dy, r.dy)) {
      return true;
    }
    return false;
  }

  /// End drawing (on pointer up) - triggers scoring
  void endDrawing(Size canvasSize) {
    if (!gameState.isDrawing) return;
    gameState.isDrawing = false;
    gameState.shapeActive = false;

    if (currentShape == null || drawnPoints.length < 2) {
      // Too short — count as miss
      _handleShapeFailed();
      return;
    }

    // Convert target points to canvas coordinates
    final targetCanvasPoints = currentShape!.points.map((p) =>
      Offset(p['x']! * canvasSize.width, p['y']! * canvasSize.height)
    ).toList();

    // Store normalized drawn points for sharing
    normalizedDrawnPoints = drawnPoints.map((p) =>
      Offset(p.dx / canvasSize.width, p.dy / canvasSize.height)
    ).toList();

    // Calculate accuracy
    final accuracy = ScoringEngine.calculateAccuracy(
      drawnPoints: drawnPoints,
      targetPoints: targetCanvasPoints,
      canvasSize: canvasSize,
    );

    lastAccuracy = accuracy;
    lastGrade = GameConstants.gradeForAccuracy(accuracy);
    gameState.totalAccuracy += accuracy;
    gameState.totalAttempts++;

    if (accuracy > gameState.bestAccuracy) {
      gameState.bestAccuracy = accuracy;
    }

    if (accuracy >= GameConstants.clearThreshold) {
      _handleShapeCleared(accuracy);
    } else {
      _handleShapeFailed();
    }

    notifyListeners();
  }

  /// Handle a successfully cleared shape
  void _handleShapeCleared(double accuracy) {
    // Increment combo
    gameState.incrementCombo();
    gameState.shapesCompleted++;

    // Calculate points
    final points = ScoringEngine.calculatePoints(
      accuracy,
      currentShape!.difficultyMultiplier,
      gameState.comboMultiplier,
    );
    gameState.score += points;

    // Add bonus time
    final bonusTime = GameConstants.bonusTimeForAccuracy(accuracy);
    gameState.timeRemaining += bonusTime;

    // Earn stars and coins
    final starsEarned = GameConstants.starsForAccuracy(accuracy);
    gameState.starsEarned += starsEarned;
    gameState.coinsEarned += GameConstants.coinsPerShape;

    // XP
    final xpEarned = GameConstants.xpForAccuracy(accuracy, currentShape!.difficulty);
    gameState.xpEarned += xpEarned;

    // Audio/haptics
    if (accuracy >= 95) {
      audio.playPerfect();
      haptics.heavyImpact();
    } else {
      audio.playSuccess();
      haptics.mediumImpact();
    }
    audio.playCombo(gameState.combo);

    // Brief pause then next shape
    Future.delayed(const Duration(milliseconds: 600), () {
      if (_timerRunning) {
        _selectNextShape();
      }
    });
  }

  /// Handle a failed shape trace
  void _handleShapeFailed() {
    gameState.resetCombo();
    audio.playComboReset();

    // Still load next shape
    Future.delayed(const Duration(milliseconds: 400), () {
      if (_timerRunning) {
        _selectNextShape();
      }
    });
  }

  /// End the endless game
  void _endEndlessGame() {
    _timerRunning = false;
    audio.playGameOver();
    haptics.heavyImpact();

    // Update persistent stats
    stats.gamesPlayed++;
    stats.shapesCompleted += gameState.shapesCompleted;
    stats.stars += gameState.starsEarned;
    stats.coins += gameState.coinsEarned;
    stats.xp += gameState.xpEarned;
    stats.lifetimeAccuracySum += gameState.totalAccuracy;
    stats.lifetimeAccuracyCount += gameState.totalAttempts;

    if (gameState.score > stats.bestScore) {
      stats.bestScore = gameState.score;
    }
    if (gameState.bestAccuracy > stats.bestAccuracy) {
      stats.bestAccuracy = gameState.bestAccuracy;
    }
    if (gameState.longestCombo > stats.longestCombo) {
      stats.longestCombo = gameState.longestCombo;
    }

    // Check level up
    stats.checkLevelUp();

    // Track game overs for ads
    stats.gameOverCount++;

    _saveStats();
    notifyListeners();
  }

  /// Check if timer is still running
  bool get isTimerRunning => _timerRunning;

  // ============== DAILY CHALLENGE ==============

  /// Check if today's daily challenge is completed
  bool get isDailyCompleted {
    return stats.lastDailyDate == DailySeed.getTodayDateString() &&
        stats.todayDailyAccuracy != null;
  }

  /// Get today's daily shape
  Shape? getDailyShape() {
    final allShapes = allPacks.expand((p) => p.shapes).toList();
    if (allShapes.isEmpty) return null;
    final idx = DailySeed.getTodayShapeIndex(allShapes.length);
    return allShapes[idx];
  }

  /// Start the daily challenge
  void startDailyChallenge() {
    gameState = GameState(mode: 'daily');
    currentShape = getDailyShape();
    drawnPoints.clear();
    normalizedDrawnPoints.clear();
    lastAccuracy = null;
    lastGrade = null;
    gameState.shapeActive = true;
    notifyListeners();
  }

  /// End the daily challenge (on pointer up)
  void endDailyDrawing(Size canvasSize) {
    if (!gameState.isDrawing) return;
    gameState.isDrawing = false;
    gameState.shapeActive = false;

    if (currentShape == null || drawnPoints.length < 2) {
      lastAccuracy = 0;
      lastGrade = 'F';
      _saveDailyResult(0);
      notifyListeners();
      return;
    }

    final targetCanvasPoints = currentShape!.points.map((p) =>
      Offset(p['x']! * canvasSize.width, p['y']! * canvasSize.height)
    ).toList();

    normalizedDrawnPoints = drawnPoints.map((p) =>
      Offset(p.dx / canvasSize.width, p.dy / canvasSize.height)
    ).toList();

    final accuracy = ScoringEngine.calculateAccuracy(
      drawnPoints: drawnPoints,
      targetPoints: targetCanvasPoints,
      canvasSize: canvasSize,
    );

    lastAccuracy = accuracy;
    lastGrade = GameConstants.gradeForAccuracy(accuracy);

    _saveDailyResult(accuracy);
    notifyListeners();
  }

  /// Save daily challenge result
  void _saveDailyResult(double accuracy) {
    final today = DailySeed.getTodayDateString();

    // Check streak
    if (stats.lastDailyDate != null) {
      final lastDate = DateTime.parse(stats.lastDailyDate!);
      final todayDate = DateTime.parse(today);
      final diff = todayDate.difference(lastDate).inDays;
      if (diff == 1) {
        stats.currentDailyStreak++;
      } else if (diff > 1) {
        stats.currentDailyStreak = 1;
      }
    } else {
      stats.currentDailyStreak = 1;
    }

    if (stats.currentDailyStreak > stats.bestDailyStreak) {
      stats.bestDailyStreak = stats.currentDailyStreak;
    }

    stats.lastDailyDate = today;
    stats.todayDailyAccuracy = accuracy;

    // Earn stars
    final starsEarned = GameConstants.starsForAccuracy(accuracy);
    stats.stars += starsEarned;

    // XP
    if (currentShape != null) {
      stats.xp += GameConstants.xpForAccuracy(accuracy, currentShape!.difficulty);
    }
    stats.checkLevelUp();

    if (accuracy >= 95) {
      audio.playPerfect();
      haptics.heavyImpact();
    } else if (accuracy >= 70) {
      audio.playSuccess();
      haptics.mediumImpact();
    }

    _saveStats();
  }

  // ============== PACKS & UNLOCKING ==============

  /// Check if a pack is unlocked
  bool isPackUnlocked(String packId) {
    try {
      final pack = allPacks.firstWhere((p) => p.id == packId);
      return pack.unlockedByDefault || stats.unlockedPacks.contains(packId);
    } catch (_) {
      return stats.unlockedPacks.contains(packId);
    }
  }

  /// Try to unlock a pack with stars
  bool unlockPackWithStars(ShapePack pack) {
    if (stats.stars >= pack.starCost) {
      stats.stars -= pack.starCost;
      stats.unlockedPacks.add(pack.id);
      audio.playPackUnlock();
      haptics.heavyImpact();
      _saveStats();
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Try to unlock a pack with coins
  bool unlockPackWithCoins(ShapePack pack) {
    if (stats.coins >= pack.coinCost) {
      stats.coins -= pack.coinCost;
      stats.unlockedPacks.add(pack.id);
      audio.playPackUnlock();
      haptics.heavyImpact();
      _saveStats();
      notifyListeners();
      return true;
    }
    return false;
  }

  // ============== SETTINGS ==============

  void toggleSound() {
    stats.soundEnabled = !stats.soundEnabled;
    audio.setSoundEnabled(stats.soundEnabled);
    _saveStats();
    notifyListeners();
  }

  void toggleHaptics() {
    stats.hapticEnabled = !stats.hapticEnabled;
    haptics.setEnabled(stats.hapticEnabled);
    _saveStats();
    notifyListeners();
  }

  void toggleTheme() {
    stats.isDarkTheme = !stats.isDarkTheme;
    _saveStats();
    notifyListeners();
  }

  void toggleLeftHanded() {
    stats.leftHandedMode = !stats.leftHandedMode;
    _saveStats();
    notifyListeners();
  }

  void setStrokeColor(int index) {
    stats.selectedColorIndex = index;
    _saveStats();
    notifyListeners();
  }

  void completeOnboarding() {
    stats.onboardingCompleted = true;
    _saveStats();
    notifyListeners();
  }

  /// Reset all progress
  Future<void> resetProgress() async {
    stats = PlayerStats();
    await storage.clearAll();
    await _saveStats();
    notifyListeners();
  }

  /// Grant rewarded ad bonus (coins)
  Future<void> grantRewardedAdCoins() async {
    final today = DailySeed.getTodayDateString();
    if (stats.lastRewardedAdDate != today) {
      stats.rewardedAdsToday = 0;
      stats.lastRewardedAdDate = today;
    }

    if (stats.rewardedAdsToday < GameConstants.maxRewardedAdsPerDay) {
      final watched = await ads.showRewardedAd();
      if (watched) {
        stats.coins += GameConstants.coinsPerRewardedAd;
        stats.rewardedAdsToday++;
        _saveStats();
        notifyListeners();
      }
    }
  }
}
