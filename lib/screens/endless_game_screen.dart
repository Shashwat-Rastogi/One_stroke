import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/game_provider.dart';
import '../theme/colors.dart';
import '../widgets/drawing_canvas.dart';
import '../widgets/game_widgets.dart';
import '../data/constants.dart';

/// Endless Mode gameplay screen with timer, scoring, and continuous shapes.
class EndlessGameScreen extends StatefulWidget {
  const EndlessGameScreen({super.key});

  @override
  State<EndlessGameScreen> createState() => _EndlessGameScreenState();
}

class _EndlessGameScreenState extends State<EndlessGameScreen>
    with TickerProviderStateMixin {
  late AnimationController _timerController;
  DateTime? _lastTick;
  bool _showResult = false;
  double? _lastShapeAccuracy;
  String? _lastShapeGrade;

  // Key for getting canvas size
  final GlobalKey _canvasKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Timer ticker
    _timerController = AnimationController(
      vsync: this,
      duration: const Duration(hours: 1), // Runs indefinitely
    )..addListener(_onTick);
    _timerController.forward();
    _lastTick = DateTime.now();
  }

  void _onTick() {
    final game = context.read<GameProvider>();
    if (!game.isTimerRunning) {
      _timerController.stop();
      // Navigate to result
      Future.microtask(() {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/result');
        }
      });
      return;
    }

    final now = DateTime.now();
    final delta = (now.difference(_lastTick!).inMilliseconds / 1000.0);
    _lastTick = now;
    game.updateTimer(delta);
  }

  @override
  void dispose() {
    _timerController.dispose();
    super.dispose();
  }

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
      setState(() {
        _lastShapeAccuracy = game.lastAccuracy;
        _lastShapeGrade = game.lastGrade;
        _showResult = true;
      });

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() => _showResult = false);
        }
      });
    }
  }

  void _onPanEnd(DragEndDetails details) {
    final game = context.read<GameProvider>();
    if (!game.gameState.isDrawing) return;

    final canvasSize = _getCanvasSize();
    game.endDrawing(canvasSize);

    // Show brief result flash
    setState(() {
      _lastShapeAccuracy = game.lastAccuracy;
      _lastShapeGrade = game.lastGrade;
      _showResult = true;
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _showResult = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        final isDark = game.stats.isDarkTheme;
        final targetColor = isDark ? AppColors.darkTargetShape : AppColors.lightTargetShape;

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBg : AppColors.lightBg,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Top HUD: Timer, Score, Combo
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TimerDisplay(
                          timeRemaining: game.gameState.timeRemaining,
                        ),
                        // Score
                        Text(
                          '${game.gameState.score}',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : AppColors.lightTextPrimary,
                          ),
                        ),
                        ComboIndicator(
                          combo: game.gameState.combo,
                          multiplier: game.gameState.comboMultiplier,
                        ),
                      ],
                    ),
                  ),

                  // Shapes completed counter
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${game.gameState.shapesCompleted} shapes',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.white38 : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Canvas area
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // Keep square aspect ratio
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
                                boxShadow: isDark
                                    ? []
                                    : [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 20,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Stack(
                                  children: [
                                    // Drawing canvas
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

                                    // Brief result flash
                                    if (_showResult && _lastShapeGrade != null)
                                      Center(
                                        child: AnimatedOpacity(
                                          opacity: _showResult ? 1.0 : 0.0,
                                          duration: const Duration(milliseconds: 200),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 24,
                                              vertical: 12,
                                            ),
                                            decoration: BoxDecoration(
                                              color: GameConstants.gradeColor(
                                                      _lastShapeGrade!)
                                                  .withOpacity(0.9),
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            child: Text(
                                              '$_lastShapeGrade  ${_lastShapeAccuracy?.round()}%',
                                              style: const TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.w800,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),

                                    // "Start drawing" prompt
                                    if (!game.gameState.isDrawing &&
                                        game.gameState.shapeActive &&
                                        game.drawnPoints.isEmpty)
                                      Center(
                                        child: Text(
                                          'Trace the shape!',
                                          style: TextStyle(
                                            fontSize: 18,
                                            color: isDark
                                                ? Colors.white24
                                                : Colors.black26,
                                          ),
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
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      "Don't lift your finger!",
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.white24 : Colors.black26,
                      ),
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
