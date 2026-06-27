/// Player statistics model for persistent storage.
class PlayerStats {
  // Endless mode stats
  int bestScore;
  double bestAccuracy;
  int longestCombo;
  int gamesPlayed;
  int shapesCompleted;
  double lifetimeAccuracySum;
  int lifetimeAccuracyCount;

  // Daily challenge stats
  int currentDailyStreak;
  int bestDailyStreak;
  String? lastDailyDate; // 'YYYY-MM-DD'
  double? todayDailyAccuracy;
  List<Map<String, double>>? todayDailyPath;

  // Progression
  int stars;
  int coins;
  int xp;
  int level;
  List<String> unlockedPacks;
  List<String> unlockedColors;
  int selectedColorIndex;

  // Settings
  bool soundEnabled;
  bool hapticEnabled;
  bool isDarkTheme;
  bool leftHandedMode;
  bool onboardingCompleted;

  // Ad tracking
  int gameOverCount;
  int rewardedAdsToday;
  String? lastRewardedAdDate;

  PlayerStats({
    this.bestScore = 0,
    this.bestAccuracy = 0.0,
    this.longestCombo = 0,
    this.gamesPlayed = 0,
    this.shapesCompleted = 0,
    this.lifetimeAccuracySum = 0.0,
    this.lifetimeAccuracyCount = 0,
    this.currentDailyStreak = 0,
    this.bestDailyStreak = 0,
    this.lastDailyDate,
    this.todayDailyAccuracy,
    this.todayDailyPath,
    this.stars = 0,
    this.coins = 0,
    this.xp = 0,
    this.level = 1,
    List<String>? unlockedPacks,
    List<String>? unlockedColors,
    this.selectedColorIndex = 0,
    this.soundEnabled = true,
    this.hapticEnabled = true,
    this.isDarkTheme = true,
    this.leftHandedMode = false,
    this.onboardingCompleted = false,
    this.gameOverCount = 0,
    this.rewardedAdsToday = 0,
    this.lastRewardedAdDate,
  })  : unlockedPacks = unlockedPacks ?? ['basics'],
        unlockedColors = unlockedColors ?? ['coral'];

  /// Average lifetime accuracy
  double get averageLifetimeAccuracy =>
      lifetimeAccuracyCount > 0 ? lifetimeAccuracySum / lifetimeAccuracyCount : 0.0;

  /// XP required for current level
  int get xpForCurrentLevel => level * 100 + (level - 1) * 50;

  /// XP progress as a fraction (0.0 - 1.0)
  double get xpProgress {
    final required = xpForCurrentLevel;
    return required > 0 ? (xp % required) / required : 0.0;
  }

  /// Check if player should level up
  bool checkLevelUp() {
    if (xp >= xpForCurrentLevel) {
      xp -= xpForCurrentLevel;
      level++;
      return true;
    }
    return false;
  }

  /// Convert to JSON map for storage
  Map<String, dynamic> toJson() => {
        'bestScore': bestScore,
        'bestAccuracy': bestAccuracy,
        'longestCombo': longestCombo,
        'gamesPlayed': gamesPlayed,
        'shapesCompleted': shapesCompleted,
        'lifetimeAccuracySum': lifetimeAccuracySum,
        'lifetimeAccuracyCount': lifetimeAccuracyCount,
        'currentDailyStreak': currentDailyStreak,
        'bestDailyStreak': bestDailyStreak,
        'lastDailyDate': lastDailyDate,
        'todayDailyAccuracy': todayDailyAccuracy,
        'stars': stars,
        'coins': coins,
        'xp': xp,
        'level': level,
        'unlockedPacks': unlockedPacks,
        'unlockedColors': unlockedColors,
        'selectedColorIndex': selectedColorIndex,
        'soundEnabled': soundEnabled,
        'hapticEnabled': hapticEnabled,
        'isDarkTheme': isDarkTheme,
        'leftHandedMode': leftHandedMode,
        'onboardingCompleted': onboardingCompleted,
        'gameOverCount': gameOverCount,
        'rewardedAdsToday': rewardedAdsToday,
        'lastRewardedAdDate': lastRewardedAdDate,
      };

  /// Create from JSON map
  factory PlayerStats.fromJson(Map<String, dynamic> json) => PlayerStats(
        bestScore: json['bestScore'] ?? 0,
        bestAccuracy: (json['bestAccuracy'] ?? 0.0).toDouble(),
        longestCombo: json['longestCombo'] ?? 0,
        gamesPlayed: json['gamesPlayed'] ?? 0,
        shapesCompleted: json['shapesCompleted'] ?? 0,
        lifetimeAccuracySum: (json['lifetimeAccuracySum'] ?? 0.0).toDouble(),
        lifetimeAccuracyCount: json['lifetimeAccuracyCount'] ?? 0,
        currentDailyStreak: json['currentDailyStreak'] ?? 0,
        bestDailyStreak: json['bestDailyStreak'] ?? 0,
        lastDailyDate: json['lastDailyDate'],
        todayDailyAccuracy: json['todayDailyAccuracy']?.toDouble(),
        stars: json['stars'] ?? 0,
        coins: json['coins'] ?? 0,
        xp: json['xp'] ?? 0,
        level: json['level'] ?? 1,
        unlockedPacks: List<String>.from(json['unlockedPacks'] ?? ['basics']),
        unlockedColors: List<String>.from(json['unlockedColors'] ?? ['coral']),
        selectedColorIndex: json['selectedColorIndex'] ?? 0,
        soundEnabled: json['soundEnabled'] ?? true,
        hapticEnabled: json['hapticEnabled'] ?? true,
        isDarkTheme: json['isDarkTheme'] ?? true,
        leftHandedMode: json['leftHandedMode'] ?? false,
        onboardingCompleted: json['onboardingCompleted'] ?? false,
        gameOverCount: json['gameOverCount'] ?? 0,
        rewardedAdsToday: json['rewardedAdsToday'] ?? 0,
        lastRewardedAdDate: json['lastRewardedAdDate'],
      );
}
