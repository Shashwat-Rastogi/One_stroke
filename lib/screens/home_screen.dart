import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/game_provider.dart';
import '../theme/colors.dart';
import '../widgets/game_widgets.dart';

/// Home screen with game mode buttons, stats, and navigation.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        return Scaffold(
          body: AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft + Alignment(_bgController.value * 0.3, 0),
                    end: Alignment.bottomRight,
                    colors: game.stats.isDarkTheme
                        ? const [
                            AppColors.darkBg,
                            Color(0xFF16213E),
                            AppColors.darkBgGradientEnd,
                          ]
                        : const [
                            AppColors.lightBg,
                            Color(0xFFF5F0E8),
                            AppColors.lightBg,
                          ],
                  ),
                ),
                child: child,
              );
            },
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Top bar: Stars, Coins, Settings
                    _buildTopBar(context, game),

                    const SizedBox(height: 32),

                    // Logo & Title
                    _buildLogo(context, game),

                    const SizedBox(height: 24),

                    // XP Bar
                    XpBar(
                      level: game.stats.level,
                      progress: game.stats.xpProgress,
                      currentXp: game.stats.xp,
                      requiredXp: game.stats.xpForCurrentLevel,
                    ),

                    const SizedBox(height: 36),

                    // Game mode buttons
                    _buildModeButtons(context, game),

                    const SizedBox(height: 32),

                    // Stats card
                    _buildStatsCard(context, game),

                    const SizedBox(height: 24),

                    // Shape Packs button
                    _buildPacksButton(context, game),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, GameProvider game) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Stars
        _CurrencyChip(
          icon: '⭐',
          value: game.stats.stars,
          color: AppColors.gold,
        ),
        // Coins
        _CurrencyChip(
          icon: '🪙',
          value: game.stats.coins,
          color: AppColors.warning,
        ),
        // Settings
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/settings'),
          icon: Icon(
            Icons.settings_outlined,
            color: game.stats.isDarkTheme
                ? Colors.white54
                : AppColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildLogo(BuildContext context, GameProvider game) {
    final textColor =
        game.stats.isDarkTheme ? Colors.white : AppColors.lightTextPrimary;
    return Column(
      children: [
        // Logo circle
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [AppColors.coral, Color(0xFFFF8E53)],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.coral.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(Icons.gesture, size: 40, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Text(
          'One Stroke',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            color: textColor,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Trace. Score. Share.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: textColor.withOpacity(0.5),
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildModeButtons(BuildContext context, GameProvider game) {
    return Column(
      children: [
        // Endless Mode
        _GameModeButton(
          title: 'Endless Mode',
          subtitle: 'Race against the clock',
          icon: Icons.all_inclusive,
          gradient: const [AppColors.coral, Color(0xFFFF8E53)],
          onTap: () {
            game.startEndlessGame();
            Navigator.pushNamed(context, '/endless');
          },
        ),
        const SizedBox(height: 16),
        // Daily Challenge
        _GameModeButton(
          title: 'Daily Challenge',
          subtitle: game.isDailyCompleted
              ? 'Completed! ${game.stats.todayDailyAccuracy?.round()}% accuracy'
              : 'One shape. One chance.',
          icon: Icons.calendar_today,
          gradient: const [AppColors.teal, Color(0xFF45B7D1)],
          onTap: () {
            if (game.isDailyCompleted) {
              Navigator.pushNamed(context, '/daily-result');
            } else {
              game.startDailyChallenge();
              Navigator.pushNamed(context, '/daily');
            }
          },
          completed: game.isDailyCompleted,
        ),
      ],
    );
  }

  Widget _buildStatsCard(BuildContext context, GameProvider game) {
    final isDark = game.stats.isDarkTheme;
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/stats'),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurface.withOpacity(0.8)
              : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? AppColors.darkSurfaceBorder
                : Colors.black.withOpacity(0.05),
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Stats',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: isDark ? Colors.white38 : AppColors.lightTextSecondary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(
                  label: 'Best Score',
                  value: '${game.stats.bestScore}',
                  isDark: isDark,
                ),
                _StatItem(
                  label: 'Best Accuracy',
                  value: '${game.stats.bestAccuracy.round()}%',
                  isDark: isDark,
                ),
                _StatItem(
                  label: 'Longest Combo',
                  value: 'x${game.stats.longestCombo}',
                  isDark: isDark,
                ),
                _StatItem(
                  label: 'Games',
                  value: '${game.stats.gamesPlayed}',
                  isDark: isDark,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPacksButton(BuildContext context, GameProvider game) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/packs'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.purple.withOpacity(0.2),
              AppColors.coral.withOpacity(0.2),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.purple.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Text('🎨', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Shape Packs',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${game.stats.unlockedPacks.length}/${game.allPacks.length} unlocked',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.white.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// Currency chip showing stars or coins
class _CurrencyChip extends StatelessWidget {
  final String icon;
  final int value;
  final Color color;

  const _CurrencyChip({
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Game mode button with gradient background
class _GameModeButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;
  final bool completed;

  const _GameModeButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
    this.completed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradient),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: gradient[0].withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.2),
                ),
                child: Icon(icon, size: 26, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              if (completed)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.2),
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 20),
                )
              else
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white.withOpacity(0.7),
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small stat item for the stats card
class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _StatItem({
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
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? Colors.white38 : AppColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }
}
