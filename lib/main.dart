import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'game/game_provider.dart';
import 'models/shape.dart';

// Shape packs
import 'data/shapes/basics.dart';
import 'data/shapes/animals.dart';
import 'data/shapes/nature.dart';
import 'data/shapes/food_drink.dart';
import 'data/shapes/home_objects.dart';
import 'data/shapes/vehicles.dart';
import 'data/shapes/space.dart';
import 'data/shapes/weather.dart';
import 'data/shapes/landmarks.dart';
import 'data/shapes/sports.dart';
import 'data/shapes/music_arts.dart';
import 'data/shapes/fantasy.dart';
import 'data/shapes/tools_tech.dart';
import 'data/shapes/clothing.dart';
import 'data/shapes/ocean.dart';
import 'data/shapes/insects.dart';
import 'data/shapes/holidays.dart';
import 'data/shapes/symbols.dart';
import 'data/shapes/legends.dart';

// Screens
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/endless_game_screen.dart';
import 'screens/daily_game_screen.dart';
import 'screens/result_screen.dart';
import 'screens/daily_result_screen.dart';
import 'screens/packs_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stats_screen.dart';

/// All shape packs registered in the game.
/// Add new packs here as they are created.
final List<ShapePack> allShapePacks = [
  basicsPack,
  animalsPack,
  naturePack,
  foodDrinkPack,
  homeObjectsPack,
  vehiclesPack,
  spacePack,
  weatherPack,
  landmarksPack,
  sportsPack,
  musicArtsPack,
  fantasyPack,
  toolsTechPack,
  clothingPack,
  oceanPack,
  insectsPack,
  holidaysPack,
  symbolsPack,
  legendsPack,
];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait on mobile (allow landscape on desktop)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0D0D0D),
    ),
  );

  // Initialize game provider
  final gameProvider = GameProvider();
  await gameProvider.init(allShapePacks);

  runApp(OneStrokeApp(gameProvider: gameProvider));
}

class OneStrokeApp extends StatelessWidget {
  final GameProvider gameProvider;

  const OneStrokeApp({super.key, required this.gameProvider});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gameProvider,
      child: Consumer<GameProvider>(
        builder: (context, game, _) {
          return MaterialApp(
            title: 'One Stroke',
            debugShowCheckedModeBanner: false,
            theme: game.stats.isDarkTheme
                ? AppTheme.darkTheme()
                : AppTheme.lightTheme(),
            initialRoute: '/splash',
            routes: {
              '/splash': (context) => const SplashScreen(),
              '/onboarding': (context) => OnboardingScreen(provider: game),
              '/home': (context) {
                // Check if onboarding is needed
                if (!game.stats.onboardingCompleted) {
                  return OnboardingScreen(provider: game);
                }
                return const HomeScreen();
              },
              '/endless': (context) => const EndlessGameScreen(),
              '/daily': (context) => const DailyGameScreen(),
              '/result': (context) => const ResultScreen(),
              '/daily-result': (context) => const DailyResultScreen(),
              '/packs': (context) => const PacksScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/stats': (context) => const StatsScreen(),
            },
          );
        },
      ),
    );
  }
}
