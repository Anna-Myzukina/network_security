import 'package:flutter/material.dart';

import 'client.dart';
import 'screens/home_network_monitor_screen.dart';
import 'theme/liquid_glass_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const MyApp());
}

ThemeData _buildLiquidGlassLightTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: LiquidGlassTokens.pearlBgTop,
    colorScheme: ColorScheme.fromSeed(
      seedColor: LiquidGlassTokens.cyanPearl,
      brightness: Brightness.light,
      surface: LiquidGlassTokens.pearlBgBottom,
    ),
  );
}

ThemeData _buildLiquidGlassDarkTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: LiquidGlassTokens.voidBgTop,
    colorScheme: ColorScheme.fromSeed(
      seedColor: LiquidGlassTokens.cyanBio,
      brightness: Brightness.dark,
      surface: LiquidGlassTokens.voidBgBottom,
    ),
  );
}

final ValueNotifier<ThemeMode> appThemeModeNotifier = ValueNotifier<ThemeMode>(
  ThemeMode.system,
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeModeNotifier,
      builder: (context, currentMode, _) {
        return MaterialApp(
          title: 'AetherGlass Home Network Sentinel',
          debugShowCheckedModeBanner: false,
          theme: _buildLiquidGlassLightTheme(),
          darkTheme: _buildLiquidGlassDarkTheme(),
          themeMode: currentMode,
          home: const HomeNetworkMonitorScreen(),
        );
      },
    );
  }
}
