import 'package:flutter/material.dart';

/// Game constants and tuning values
class GameConstants {
  // Timer
  static const double startingTime = 60.0;

  // Accuracy thresholds
  static const double clearThreshold = 70.0; // minimum % to clear a shape
  static const int scoringSamplePoints = 50; // points sampled along target

  // Bonus time by accuracy tier
  static const double bonusTime70 = 2.0; // 70-79%
  static const double bonusTime80 = 4.0; // 80-89%
  static const double bonusTime90 = 6.0; // 90%+

  // Scoring tolerance (max average distance for 0% score, in normalized coords)
  static const double maxToleranceDistance = 0.25;

  // Stars by accuracy
  static int starsForAccuracy(double accuracy) {
    if (accuracy >= 90) return 3;
    if (accuracy >= 80) return 2;
    if (accuracy >= 70) return 1;
    return 0;
  }

  // Coins earned per shape cleared
  static const int coinsPerShape = 5;
  static const int coinsPerRewardedAd = 50;
  static const int maxRewardedAdsPerDay = 5;

  // XP earned
  static int xpForAccuracy(double accuracy, String difficulty) {
    double base = accuracy * 0.5;
    double mult = 1.0;
    if (difficulty == 'medium') mult = 1.5;
    if (difficulty == 'hard') mult = 2.0;
    return (base * mult).round();
  }

  // Ad frequency
  static const int adFrequency = 3; // show interstitial every N game overs

  // Drawing
  static const double strokeWidth = 5.0;
  static const double targetStrokeWidth = 2.0;
  static const double targetDashLength = 8.0;
  static const double targetDashGap = 6.0;

  // Performance grades
  static String gradeForAccuracy(double accuracy) {
    if (accuracy >= 95) return 'S+';
    if (accuracy >= 90) return 'S';
    if (accuracy >= 80) return 'A';
    if (accuracy >= 70) return 'B';
    if (accuracy >= 60) return 'C';
    if (accuracy >= 50) return 'D';
    return 'F';
  }

  // Grade colors
  static Color gradeColor(String grade) {
    switch (grade) {
      case 'S+':
        return const Color(0xFFFFD700); // Gold
      case 'S':
        return const Color(0xFFFF6B6B); // Coral
      case 'A':
        return const Color(0xFF4ECDC4); // Teal
      case 'B':
        return const Color(0xFF45B7D1); // Blue
      case 'C':
        return const Color(0xFFFFB74D); // Orange
      case 'D':
        return const Color(0xFFFF8A65); // Deep orange
      default:
        return const Color(0xFFEF5350); // Red
    }
  }

  // Bonus time for accuracy
  static double bonusTimeForAccuracy(double accuracy) {
    if (accuracy >= 90) return bonusTime90;
    if (accuracy >= 80) return bonusTime80;
    if (accuracy >= 70) return bonusTime70;
    return 0.0;
  }
}

/// Available stroke colors for customization
class StrokeColors {
  static const List<StrokeColorOption> options = [
    StrokeColorOption('Coral', Color(0xFFFF6B6B), 0, true),
    StrokeColorOption('Deep Teal', Color(0xFF4ECDC4), 0, true),
    StrokeColorOption('Electric Purple', Color(0xFF9B59B6), 200, false),
    StrokeColorOption('Gold', Color(0xFFFFD700), 300, false),
    StrokeColorOption('Emerald', Color(0xFF2ECC71), 400, false),
    StrokeColorOption('Hot Pink', Color(0xFFFF69B4), 500, false),
  ];
}

class StrokeColorOption {
  final String name;
  final Color color;
  final int coinCost;
  final bool unlockedByDefault;

  const StrokeColorOption(this.name, this.color, this.coinCost, this.unlockedByDefault);
}
