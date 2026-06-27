import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/game_provider.dart';
import '../theme/colors.dart';
import '../widgets/drawing_canvas.dart';

/// Daily Challenge gameplay screen - one attempt, no timer.
class DailyGameScreen extends StatefulWidget {
  const DailyGameScreen({super.key});

  @override
  State<DailyGameScreen> createState() => _DailyGameScreenState();
}

class _DailyGameScreenState extends State<DailyGameScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  bool _hasDrawn = false;

  Size _getCanvasSize() {
    final box = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    return box?.size ?? const Size(300, 400);
  }

  void _onPanStart(DragStartDetails details) {
    final game = context.read<GameProvider>();
    if (!game.gameState.shapeActive || game.gameState.isDrawing) return;

    final box = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final localPos = box.globalToLocal(details.globalPosition);
    game.startDrawing(localPos);
    setState(() => _hasDrawn = true);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final game = context.read<GameProvider>();
    if (!game.gameState.isDrawing) return;

    final box = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final localPos = box.globalToLocal(details.globalPosition);
    final canvasSize = _getCanvasSize();

    game.addDrawPoint(localPos, canvasSize);

    if (!game.gameState.isDrawing) {
      // Drawing ended automatically due to line intersection rule
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/daily-result');
        }
      });
    }
  }

  void _onPanEnd(DragEndDetails details) {
    final game = context.read<GameProvider>();
    if (!game.gameState.isDrawing) return;

    final canvasSize = _getCanvasSize();
    game.endDailyDrawing(canvasSize);

    // Navigate to daily result
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/daily-result');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        final isDark = game.stats.isDarkTheme;
        final targetColor =
            isDark ? AppColors.darkTargetShape : AppColors.lightTargetShape;

        return Scaffold(
          body: Container(
            color: isDark ? AppColors.darkBg : AppColors.lightBg,
            child: SafeArea(
              child: Column(
                children: [
                  // Top bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.close,
                            color: isDark ? Colors.white54 : AppColors.lightTextSecondary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.teal.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 16, color: AppColors.teal),
                              const SizedBox(width: 8),
                              Text(
                                'Daily Challenge',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : AppColors.lightTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(width: 48), // Balance close button
                      ],
                    ),
                  ),

                  // Mystery shape text
                  Text(
                    'Today\'s Shape: ???',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white54 : AppColors.lightTextSecondary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Canvas
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final size = constraints.maxWidth < constraints.maxHeight
                              ? constraints.maxWidth
                              : constraints.maxHeight;

                          return Center(
                            child: Container(
                              width: size,
                              height: size,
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
                                child: Stack(
                                  children: [
                                    GestureDetector(
                                      onPanStart: _onPanStart,
                                      onPanUpdate: _onPanUpdate,
                                      onPanEnd: _onPanEnd,
                                      child: CustomPaint(
                                        key: _canvasKey,
                                        size: Size(size, size),
                                        painter: DrawingCanvas(
                                          targetPoints: game.currentShape?.points
                                                  .map((p) => Offset(p['x']!, p['y']!))
                                                  .toList() ??
                                              [],
                                          drawnPoints: game.drawnPoints,
                                          strokeColor: game.strokeColor,
                                          targetColor: targetColor,
                                          showDashed: true,
                                        ),
                                      ),
                                    ),

                                    // Start prompt
                                    if (!_hasDrawn)
                                      Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.touch_app,
                                              size: 48,
                                              color: isDark
                                                  ? Colors.white12
                                                  : Colors.black12,
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Press and trace the shape',
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: isDark
                                                    ? Colors.white24
                                                    : Colors.black26,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Bottom hint
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      children: [
                        Text(
                          'One chance — make it count!',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white30 : Colors.black26,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.local_fire_department,
                                size: 16,
                                color: AppColors.coral.withOpacity(0.6)),
                            const SizedBox(width: 4),
                            Text(
                              'Streak: ${game.stats.currentDailyStreak}',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.coral.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
