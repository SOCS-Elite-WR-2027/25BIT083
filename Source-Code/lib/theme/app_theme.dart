import "package:material_ui/material_ui.dart";
import "tokens.dart";

class AppTheme {
  static const Color seed = Color(0xFF3F6C5B);

  static const Color _warning = Color(0xFFB26A00);
  static const Color _warningContainer = Color(0xFFFFDDB3);
  static const Color _onWarningContainer = Color(0xFF3A2000);
  static const Color _success = Color(0xFF2E7D5B);
  static const Color _successContainer = Color(0xFFCFE9D9);

  static ColorScheme lightScheme() {
    final base = ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light);
    return base.copyWith(
      error: const Color(0xFFBA1A1A),
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),
      tertiary: const Color(0xFF5B6B8C),
      tertiaryContainer: const Color(0xFFDCE6F7),
      onTertiaryContainer: const Color(0xFF1A2740),
    );
  }

  static ColorScheme darkScheme() {
    final base = ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark);
    return base.copyWith(
      error: const Color(0xFFFFB4AB),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),
      tertiary: const Color(0xFFB7C7E6),
      tertiaryContainer: const Color(0xFF3D4D66),
      onTertiaryContainer: const Color(0xFFDCE6F7),
    );
  }

  static TextTheme _textTheme(ColorScheme scheme) {
    return TextTheme(
      headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: scheme.onSurface, height: 1.25),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: scheme.onSurface, height: 1.3),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: scheme.onSurface, height: 1.35),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: scheme.onSurface, height: 1.35),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: scheme.onSurface, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: scheme.onSurface, height: 1.45),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: scheme.onSurfaceVariant, height: 1.4),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: scheme.onSurface, height: 1.3),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant, height: 1.3),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: scheme.onSurfaceVariant, height: 1.3),
    );
  }

  static ThemeData light() {
    final scheme = lightScheme();
    return _build(scheme);
  }

  static ThemeData dark() {
    final scheme = darkScheme();
    return _build(scheme);
  }

  static ThemeData _build(ColorScheme scheme) {
    final text = _textTheme(scheme);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.chip),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: text.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
    );
  }

  // Semantic status colors exposed for widgets that need them.
  static Color warning(Brightness b) => b == Brightness.dark ? const Color(0xFFFFB960) : _warning;
  static Color warningContainer(Brightness b) => b == Brightness.dark ? const Color(0xFF5C3700) : _warningContainer;
  static Color onWarningContainer(Brightness b) => b == Brightness.dark ? const Color(0xFFFFDDB3) : _onWarningContainer;
  static Color success(Brightness b) => b == Brightness.dark ? const Color(0xFF7DD6A8) : _success;
  static Color successContainer(Brightness b) => b == Brightness.dark ? const Color(0xFF1F4D38) : _successContainer;
}
