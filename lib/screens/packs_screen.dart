import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/game_provider.dart';
import '../theme/colors.dart';

/// Shape packs gallery screen with unlock functionality.
class PacksScreen extends StatelessWidget {
  const PacksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        final isDark = game.stats.isDarkTheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Shape Packs'),
            backgroundColor: Colors.transparent,
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [AppColors.darkBg, AppColors.darkBgGradientEnd]
                    : [AppColors.lightBg, const Color(0xFFF0EBE0)],
              ),
            ),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: game.allPacks.length,
              itemBuilder: (context, index) {
                final pack = game.allPacks[index];
                final isUnlocked = game.isPackUnlocked(pack.id);

                return _PackCard(
                  name: pack.name,
                  icon: pack.icon,
                  shapeCount: pack.shapes.length,
                  starCost: pack.starCost,
                  coinCost: pack.coinCost,
                  isUnlocked: isUnlocked,
                  isDark: isDark,
                  onUnlockWithStars: isUnlocked
                      ? null
                      : () {
                          if (game.unlockPackWithStars(pack)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${pack.name} unlocked! 🎉'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Not enough stars! ⭐'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        },
                  onUnlockWithCoins: isUnlocked
                      ? null
                      : () {
                          if (game.unlockPackWithCoins(pack)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${pack.name} unlocked! 🎉'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Not enough coins! 🪙'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        },
                  difficulties: pack.shapes.map((s) => s.difficulty).toSet().toList(),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _PackCard extends StatelessWidget {
  final String name;
  final String icon;
  final int shapeCount;
  final int starCost;
  final int coinCost;
  final bool isUnlocked;
  final bool isDark;
  final VoidCallback? onUnlockWithStars;
  final VoidCallback? onUnlockWithCoins;
  final List<String> difficulties;

  const _PackCard({
    required this.name,
    required this.icon,
    required this.shapeCount,
    required this.starCost,
    required this.coinCost,
    required this.isUnlocked,
    required this.isDark,
    this.onUnlockWithStars,
    this.onUnlockWithCoins,
    required this.difficulties,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withOpacity(isUnlocked ? 0.8 : 0.4)
            : (isUnlocked ? Colors.white : Colors.grey.shade100),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isUnlocked
              ? (isDark ? AppColors.darkSurfaceBorder : Colors.black.withOpacity(0.05))
              : Colors.transparent,
        ),
        boxShadow: isUnlocked && !isDark
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isUnlocked
                      ? AppColors.coral.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    icon,
                    style: TextStyle(
                      fontSize: 28,
                      color: isUnlocked ? null : Colors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? (isUnlocked ? Colors.white : Colors.white38)
                                : (isUnlocked
                                    ? AppColors.lightTextPrimary
                                    : Colors.grey),
                          ),
                        ),
                        if (isUnlocked) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.check_circle,
                              size: 16, color: AppColors.success),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$shapeCount shapes',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.white38 : AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Difficulty tags
                    Row(
                      children: difficulties.map((d) {
                        Color tagColor;
                        switch (d) {
                          case 'hard':
                            tagColor = AppColors.error;
                            break;
                          case 'medium':
                            tagColor = AppColors.warning;
                            break;
                          default:
                            tagColor = AppColors.success;
                        }
                        return Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: tagColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            d[0].toUpperCase() + d.substring(1),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: tagColor,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              // Lock icon or unlock buttons
              if (!isUnlocked)
                const Icon(Icons.lock, color: Colors.grey, size: 24),
            ],
          ),

          // Unlock buttons (if locked)
          if (!isUnlocked && starCost > 0) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onUnlockWithStars,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.gold,
                      side: BorderSide(color: AppColors.gold.withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('⭐ $starCost Stars'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onUnlockWithCoins,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.warning,
                      side: BorderSide(color: AppColors.warning.withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('🪙 $coinCost Coins'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
