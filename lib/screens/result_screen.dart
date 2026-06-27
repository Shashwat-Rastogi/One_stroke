import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/game_provider.dart';
import '../theme/colors.dart';
import '../widgets/game_widgets.dart';
import '../widgets/confetti.dart';
import '../services/share_service.dart';

/// Endless Mode result screen (Game Over).
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _showConfetti = false;

  @override
  void initState() {
    super.initState();
    final game = context.read<GameProvider>();
    if (game.gameState.grade == 'S+' || game.gameState.grade == 'S') {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _showConfetti = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        final isDark = game.stats.isDarkTheme;
        final gs = game.gameState;

        return Scaffold(
          body: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [const Color(0xFF0D0D0D), const Color(0xFF1A1A2E)]
                        : [AppColors.lightBg, const Color(0xFFF0EBE0)],
                  ),
                ),
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),

                        // Game Over title
                        Text(
                          'Game Over',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 2,
                            color: isDark ? Colors.white38 : AppColors.lightTextSecondary,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Grade badge
                        GradeBadge(grade: gs.grade),

                        const SizedBox(height: 16),

                        // Score
                        AnimatedScore(
                          targetScore: gs.score,
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : AppColors.lightTextPrimary,
                          ),
                        ),
                        Text(
                          'POINTS',
                          style: TextStyle(
                            fontSize: 14,
                            letterSpacing: 3,
                            color: isDark ? Colors.white38 : AppColors.lightTextSecondary,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Stats grid
                        _buildStatsGrid(gs, isDark),

                        const SizedBox(height: 24),

                        // Rewards earned
                        _buildRewardsRow(gs, isDark),

                        const SizedBox(height: 32),

                        // Action buttons
                        _buildButtons(context, game, isDark),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),

              // Confetti overlay
              ConfettiWidget(isActive: _showConfetti),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsGrid(dynamic gs, bool isDark) {
    final textColor = isDark ? Colors.white : AppColors.lightTextPrimary;
    final subColor = isDark ? Colors.white38 : AppColors.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface.withOpacity(0.6) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkSurfaceBorder : Colors.black.withOpacity(0.05),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCell(
                  label: 'Shapes',
                  value: '${gs.shapesCompleted}',
                  textColor: textColor,
                  subColor: subColor,
                ),
              ),
              Container(width: 1, height: 40, color: subColor.withOpacity(0.2)),
              Expanded(
                child: _StatCell(
                  label: 'Avg Accuracy',
                  value: '${gs.averageAccuracy.round()}%',
                  textColor: textColor,
                  subColor: subColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCell(
                  label: 'Best Accuracy',
                  value: '${gs.bestAccuracy.round()}%',
                  textColor: textColor,
                  subColor: subColor,
                ),
              ),
              Container(width: 1, height: 40, color: subColor.withOpacity(0.2)),
              Expanded(
                child: _StatCell(
                  label: 'Longest Combo',
                  value: 'x${gs.longestCombo}',
                  textColor: textColor,
                  subColor: subColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRewardsRow(dynamic gs, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _RewardChip(icon: '⭐', value: '+${gs.starsEarned}', color: AppColors.gold),
        const SizedBox(width: 16),
        _RewardChip(icon: '🪙', value: '+${gs.coinsEarned}', color: AppColors.warning),
        const SizedBox(width: 16),
        _RewardChip(icon: '✨', value: '+${gs.xpEarned} XP', color: AppColors.teal),
      ],
    );
  }

  Widget _buildButtons(BuildContext context, GameProvider game, bool isDark) {
    return Column(
      children: [
        // Play Again
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              game.startEndlessGame();
              Navigator.pushReplacementNamed(context, '/endless');
            },
            icon: const Icon(Icons.replay, size: 20),
            label: const Text('Play Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.coral,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Share + Home row
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _shareResult(game),
                icon: const Icon(Icons.share, size: 18),
                label: const Text('Share'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? Colors.white70 : AppColors.lightTextPrimary,
                  side: BorderSide(
                    color: isDark ? Colors.white24 : Colors.black12,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.home, size: 18),
                label: const Text('Home'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? Colors.white70 : AppColors.lightTextPrimary,
                  side: BorderSide(
                    color: isDark ? Colors.white24 : Colors.black12,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Watch ad button
        TextButton.icon(
          onPressed: () => game.grantRewardedAdCoins(),
          icon: const Icon(Icons.play_circle_outline, size: 18),
          label: const Text('Watch Ad for +50 Coins'),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.gold,
          ),
        ),
      ],
    );
  }

  Future<void> _shareResult(GameProvider game) async {
    final targetPoints = game.currentShape?.points
            .map((p) => Offset(p['x']!, p['y']!))
            .toList() ??
        [];

    await ShareService.shareResult(
      drawnPoints: game.normalizedDrawnPoints,
      targetPoints: targetPoints,
      accuracy: game.gameState.averageAccuracy,
      grade: game.gameState.grade,
      shapeName: game.currentShape?.name ?? 'Shape',
      score: game.gameState.score,
      shapesCompleted: game.gameState.shapesCompleted,
      strokeColor: game.strokeColor,
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color textColor;
  final Color subColor;

  const _StatCell({
    required this.label,
    required this.value,
    required this.textColor,
    required this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: subColor),
        ),
      ],
    );
  }
}

class _RewardChip extends StatelessWidget {
  final String icon;
  final String value;
  final Color color;

  const _RewardChip({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
