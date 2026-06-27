import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/game_provider.dart';
import '../theme/colors.dart';
import '../data/constants.dart';

/// Settings screen with toggles and customization options.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        final isDark = game.stats.isDarkTheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
            backgroundColor: Colors.transparent,
          ),
          body: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBg : AppColors.lightBg,
            ),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Sound
                _SettingsTile(
                  icon: Icons.volume_up,
                  title: 'Sound Effects',
                  isDark: isDark,
                  trailing: Switch(
                    value: game.stats.soundEnabled,
                    onChanged: (_) => game.toggleSound(),
                    activeColor: AppColors.coral,
                  ),
                ),

                // Haptics
                _SettingsTile(
                  icon: Icons.vibration,
                  title: 'Haptic Feedback',
                  isDark: isDark,
                  trailing: Switch(
                    value: game.stats.hapticEnabled,
                    onChanged: (_) => game.toggleHaptics(),
                    activeColor: AppColors.coral,
                  ),
                ),

                // Theme
                _SettingsTile(
                  icon: isDark ? Icons.dark_mode : Icons.light_mode,
                  title: isDark ? 'Dark Theme' : 'Light Theme',
                  isDark: isDark,
                  trailing: Switch(
                    value: game.stats.isDarkTheme,
                    onChanged: (_) => game.toggleTheme(),
                    activeColor: AppColors.coral,
                  ),
                ),

                // Left-handed
                _SettingsTile(
                  icon: Icons.pan_tool,
                  title: 'Left-Handed Mode',
                  isDark: isDark,
                  trailing: Switch(
                    value: game.stats.leftHandedMode,
                    onChanged: (_) => game.toggleLeftHanded(),
                    activeColor: AppColors.coral,
                  ),
                ),

                const SizedBox(height: 24),

                // Stroke Color
                Text(
                  'Stroke Color',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: List.generate(StrokeColors.options.length, (i) {
                    final option = StrokeColors.options[i];
                    final isSelected = game.stats.selectedColorIndex == i;
                    final isUnlocked = option.unlockedByDefault ||
                        game.stats.unlockedColors.contains(option.name.toLowerCase());

                    return GestureDetector(
                      onTap: () {
                        if (isUnlocked) {
                          game.setStrokeColor(i);
                        } else {
                          // Try to buy with coins
                          if (game.stats.coins >= option.coinCost) {
                            game.stats.coins -= option.coinCost;
                            game.stats.unlockedColors
                                .add(option.name.toLowerCase());
                            game.setStrokeColor(i);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${option.name} unlocked!'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    '${option.name} costs ${option.coinCost} coins'),
                                backgroundColor: AppColors.warning,
                              ),
                            );
                          }
                        }
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isUnlocked
                                  ? option.color
                                  : option.color.withOpacity(0.3),
                              border: isSelected
                                  ? Border.all(color: Colors.white, width: 3)
                                  : null,
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: option.color.withOpacity(0.5),
                                        blurRadius: 12,
                                      ),
                                    ]
                                  : [],
                            ),
                            child: !isUnlocked
                                ? const Icon(Icons.lock,
                                    size: 18, color: Colors.white54)
                                : null,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            option.name,
                            style: TextStyle(
                              fontSize: 10,
                              color:
                                  isDark ? Colors.white54 : AppColors.lightTextSecondary,
                            ),
                          ),
                          if (!isUnlocked)
                            Text(
                              '${option.coinCost}🪙',
                              style: const TextStyle(
                                fontSize: 9,
                                color: AppColors.warning,
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 40),

                // Reset Progress
                Center(
                  child: TextButton.icon(
                    onPressed: () => _showResetDialog(context, game),
                    icon: const Icon(Icons.delete_outline,
                        size: 18, color: AppColors.error),
                    label: const Text(
                      'Reset All Progress',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Version
                Center(
                  child: Text(
                    'One Stroke v1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white24 : Colors.black26,
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showResetDialog(BuildContext context, GameProvider game) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Reset Progress',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This will delete all your stats, unlocked packs, and coins. This cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              game.resetProgress();
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/home',
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget trailing;
  final bool isDark;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withOpacity(0.5)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: isDark ? Colors.white54 : AppColors.lightTextSecondary,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.white : AppColors.lightTextPrimary,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
