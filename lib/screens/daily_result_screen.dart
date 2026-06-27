import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/game_provider.dart';
import '../theme/colors.dart';
import '../widgets/drawing_canvas.dart';
import '../widgets/game_widgets.dart';
import '../widgets/confetti.dart';
import '../services/share_service.dart';
import '../data/constants.dart';

/// Daily challenge result screen showing accuracy, comparison, and streak.
class DailyResultScreen extends StatefulWidget {
  const DailyResultScreen({super.key});

  @override
  State<DailyResultScreen> createState() => _DailyResultScreenState();
}

class _DailyResultScreenState extends State<DailyResultScreen> {
  bool _showConfetti = false;
  String _countdown = '';
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    final game = context.read<GameProvider>();
    final accuracy = game.lastAccuracy ?? game.stats.todayDailyAccuracy ?? 0;
    if (accuracy >= 90) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _showConfetti = true);
      });
    }
    _startCountdown();
  }

  void _startCountdown() {
    _updateCountdown();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateCountdown();
    });
  }

  void _updateCountdown() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final diff = tomorrow.difference(now);
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;
    final seconds = diff.inSeconds % 60;
    if (mounted) {
      setState(() {
        _countdown =
            '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
      });
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        final isDark = game.stats.isDarkTheme;
        final accuracy = game.lastAccuracy ?? game.stats.todayDailyAccuracy ?? 0;
        final grade = game.lastGrade ?? GameConstants.gradeForAccuracy(accuracy.toDouble());
        final shapeName = game.currentShape?.name ?? game.getDailyShape()?.name ?? '???';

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

                        // Daily Challenge label
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.teal.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.calendar_today,
                                  size: 16, color: AppColors.teal),
                              SizedBox(width: 8),
                              Text(
                                'Daily Challenge',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.teal,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Shape name revealed
                        Text(
                          'Today\'s Shape',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white38 : AppColors.lightTextSecondary,
                          ),
                        ),
                        Text(
                          shapeName,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.lightTextPrimary,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Grade
                        GradeBadge(grade: grade),

                        const SizedBox(height: 8),

                        // Accuracy
                        AnimatedScore(
                          targetScore: accuracy.round(),
                          suffix: '%',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : AppColors.lightTextPrimary,
                          ),
                        ),
                        Text(
                          'ACCURACY',
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 3,
                            color: isDark ? Colors.white38 : AppColors.lightTextSecondary,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Visual comparison canvas
                        Container(
                          width: double.infinity,
                          height: 250,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurface.withOpacity(0.5)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkSurfaceBorder
                                  : Colors.black.withOpacity(0.05),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: CustomPaint(
                              painter: DrawingCanvas(
                                targetPoints: (game.currentShape ?? game.getDailyShape())
                                        ?.points
                                        .map((p) => Offset(p['x']!, p['y']!))
                                        .toList() ??
                                    [],
                                drawnPoints: game.normalizedDrawnPoints
                                    .map((p) => Offset(p.dx * 250, p.dy * 250))
                                    .toList(),
                                strokeColor: game.strokeColor,
                                targetColor: isDark
                                    ? Colors.white24
                                    : AppColors.lightTargetShape,
                                showDashed: false,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Streak
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurface.withOpacity(0.5)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkSurfaceBorder
                                  : Colors.black.withOpacity(0.05),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _DailyStat(
                                label: 'Current Streak',
                                value: '🔥 ${game.stats.currentDailyStreak}',
                                isDark: isDark,
                              ),
                              _DailyStat(
                                label: 'Best Streak',
                                value: '⭐ ${game.stats.bestDailyStreak}',
                                isDark: isDark,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Countdown to next shape
                        Text(
                          'Next shape in',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.white38 : AppColors.lightTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _countdown,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white54 : AppColors.lightTextPrimary,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _shareResult(game),
                                icon: const Icon(Icons.share, size: 18),
                                label: const Text('Share'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.teal,
                                  foregroundColor: Colors.white,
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
                                  foregroundColor: isDark
                                      ? Colors.white70
                                      : AppColors.lightTextPrimary,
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

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),

              ConfettiWidget(isActive: _showConfetti),
            ],
          ),
        );
      },
    );
  }

  Future<void> _shareResult(GameProvider game) async {
    final shape = game.currentShape ?? game.getDailyShape();
    final targetPoints =
        shape?.points.map((p) => Offset(p['x']!, p['y']!)).toList() ?? [];

    await ShareService.shareResult(
      drawnPoints: game.normalizedDrawnPoints,
      targetPoints: targetPoints,
      accuracy: game.lastAccuracy ?? game.stats.todayDailyAccuracy ?? 0,
      grade: game.lastGrade ?? 'F',
      shapeName: shape?.name ?? 'Shape',
      isDailyChallenge: true,
      strokeColor: game.strokeColor,
    );
  }
}

class _DailyStat extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _DailyStat({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white38 : AppColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }
}
