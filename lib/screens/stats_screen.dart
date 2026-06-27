import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/game_provider.dart';
import '../theme/colors.dart';

/// Full lifetime statistics screen.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        final isDark = game.stats.isDarkTheme;
        final stats = game.stats;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Statistics'),
            backgroundColor: Colors.transparent,
          ),
          body: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBg : AppColors.lightBg,
            ),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _StatsSection(
                  title: 'Endless Mode',
                  isDark: isDark,
                  items: [
                    _StatRow('Best Score', '${stats.bestScore}', isDark),
                    _StatRow('Best Accuracy', '${stats.bestAccuracy.round()}%', isDark),
                    _StatRow('Longest Combo', 'x${stats.longestCombo}', isDark),
                    _StatRow('Games Played', '${stats.gamesPlayed}', isDark),
                    _StatRow('Shapes Completed', '${stats.shapesCompleted}', isDark),
                    _StatRow('Avg Accuracy',
                        '${stats.averageLifetimeAccuracy.round()}%', isDark),
                  ],
                ),
                const SizedBox(height: 16),
                _StatsSection(
                  title: 'Daily Challenge',
                  isDark: isDark,
                  items: [
                    _StatRow('Current Streak', '🔥 ${stats.currentDailyStreak}', isDark),
                    _StatRow('Best Streak', '⭐ ${stats.bestDailyStreak}', isDark),
                    _StatRow(
                      'Today\'s Result',
                      stats.todayDailyAccuracy != null
                          ? '${stats.todayDailyAccuracy!.round()}%'
                          : 'Not played',
                      isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _StatsSection(
                  title: 'Progression',
                  isDark: isDark,
                  items: [
                    _StatRow('Level', '${stats.level}', isDark),
                    _StatRow('Total XP', '${stats.xp}', isDark),
                    _StatRow('Stars', '⭐ ${stats.stars}', isDark),
                    _StatRow('Coins', '🪙 ${stats.coins}', isDark),
                    _StatRow('Packs Unlocked',
                        '${stats.unlockedPacks.length}/${game.allPacks.length}', isDark),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatsSection extends StatelessWidget {
  final String title;
  final bool isDark;
  final List<Widget> items;

  const _StatsSection({
    required this.title,
    required this.isDark,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface.withOpacity(0.6) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.darkSurfaceBorder
              : Colors.black.withOpacity(0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...items,
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _StatRow(this.label, this.value, this.isDark);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.white60 : AppColors.lightTextSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.lightTextPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
