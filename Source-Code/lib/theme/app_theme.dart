import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const civicBlue = Color(0xFF1565C0);
  static const skyBlue = Color(0xFF1E88E5);
  static const softBlueTint = Color(0xFFEAF2FF);
  static const crispWhite = Color(0xFFFFFFFF);
  static const offWhiteCanvas = Color(0xFFF6F9FF);

  static ThemeData get light {
    final base = ColorScheme.fromSeed(
      seedColor: civicBlue,
      primary: civicBlue,
      secondary: skyBlue,
      surface: crispWhite,
      brightness: Brightness.light,
    );
    final scheme = base.copyWith(
      primary: civicBlue,
      onPrimary: crispWhite,
      primaryContainer: softBlueTint,
      onPrimaryContainer: const Color(0xFF0B3C78),
      secondary: skyBlue,
      onSecondary: crispWhite,
      secondaryContainer: const Color(0xFFE1F0FF),
      onSecondaryContainer: const Color(0xFF0E4B8A),
      surface: crispWhite,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: offWhiteCanvas,
      appBarTheme: AppBarTheme(
        backgroundColor: crispWhite,
        foregroundColor: const Color(0xFF0F2544),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: crispWhite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFDCE7F7)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: crispWhite,
        selectedColor: softBlueTint,
        side: const BorderSide(color: Color(0xFFDCE7F7)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: crispWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFC9D9F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDCE7F7)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: civicBlue, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: civicBlue,
          foregroundColor: crispWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: civicBlue,
          side: const BorderSide(color: Color(0xFFBBD0EE)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: civicBlue,
        foregroundColor: crispWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 3,
        backgroundColor: crispWhite,
        surfaceTintColor: Colors.transparent,
        indicatorColor: softBlueTint,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: civicBlue);
          }
          return const IconThemeData(color: Color(0xFF5C708D));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: civicBlue,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: Color(0xFF5C708D),
            fontWeight: FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: civicBlue,
      secondary: skyBlue,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0C1524),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF101C2E),
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF152338),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.35)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF152338),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 2,
        backgroundColor: const Color(0xFF101C2E),
        indicatorColor: scheme.primaryContainer,
      ),
    );
  }
}
