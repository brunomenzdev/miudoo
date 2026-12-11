import 'package:material_ui/material_ui.dart';

abstract final class T {
  static const paper = Color(0xFFF3EEE3);
  static const ink = Color(0xFF292D27);
  static const forest = Color(0xFF354C35);
  static const sage = Color(0xFFDCE3D1);
  static const clay = Color(0xFF8B4D2F);
  static const muted = Color(0xFF596052);
  static const line = Color(0xFFD2D1C3);
  static const error = Color(0xFF9E3329);
  static const small = 8.0;
  static const gap = 16.0;
  static const inset = 24.0;
  static const section = 32.0;
  static const radius = 14.0;

  static ThemeData get theme {
    final colors =
        ColorScheme.fromSeed(
          seedColor: forest,
          brightness: Brightness.light,
        ).copyWith(
          primary: forest,
          onPrimary: Colors.white,
          surface: paper,
          onSurface: ink,
          secondary: clay,
          error: error,
          outline: muted,
        );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Manrope',
      colorScheme: colors,
      scaffoldBackgroundColor: paper,
      visualDensity: VisualDensity.standard,
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontFamily: 'Fraunces',
          fontSize: 40,
          height: 1.08,
          letterSpacing: -1.3,
          color: ink,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Fraunces',
          fontSize: 30,
          height: 1.16,
          letterSpacing: -.5,
          color: ink,
        ),
        titleLarge: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: ink,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          height: 1.4,
          color: ink,
        ),
        bodyLarge: TextStyle(fontSize: 17, height: 1.55, color: ink),
        bodyMedium: TextStyle(fontSize: 15, height: 1.5, color: muted),
        labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        labelSmall: TextStyle(
          fontSize: 11,
          letterSpacing: 1.6,
          fontWeight: FontWeight.w700,
          color: muted,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 54),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(T.radius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: .45),
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: muted),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: paper,
        indicatorColor: sage,
        height: 76,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      dividerTheme: const DividerThemeData(
        color: line,
        thickness: 1,
        space: 32,
      ),
      chipTheme: const ChipThemeData(side: BorderSide.none),
    );
  }
}
