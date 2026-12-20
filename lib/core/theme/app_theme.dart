import 'package:material_ui/material_ui.dart';

import 'kotoba_colors.dart';

class AppTheme {
  const AppTheme._();

  static const Color _seedLight = Color(0xFF27695E);
  static const Color _accentLight = Color(0xFFD46B38);
  static const Color _bgLight = Color(0xFFFAF7F2);
  static const Color _surfaceLight = Color(0xFFFFFFFF);
  static const Color _bgDark = Color(0xFF141716);
  static const Color _surfaceDark = Color(0xFF1D2220);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedLight,
      brightness: Brightness.light,
    ).copyWith(
      primary: _seedLight,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFD5EAE5),
      onPrimaryContainer: const Color(0xFF103730),
      secondary: _accentLight,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFFCE4D8),
      onSecondaryContainer: const Color(0xFF5A250C),
      surface: _bgLight,
      onSurface: const Color(0xFF1E2422),
      onSurfaceVariant: const Color(0xFF59635F),
      surfaceContainerLowest: _surfaceLight,
      surfaceContainerLow: const Color(0xFFF5F1E9),
      surfaceContainer: const Color(0xFFEEE9DF),
      surfaceContainerHigh: const Color(0xFFE7E1D5),
      surfaceContainerHighest: const Color(0xFFE0D9CC),
      outlineVariant: const Color(0xFFDCD5C8),
      error: const Color(0xFFC23B32),
      onError: Colors.white,
      errorContainer: const Color(0xFFFDE3E1),
      onErrorContainer: const Color(0xFF6B1813),
    );

    return _buildTheme(colorScheme, KotobaColors.light);
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedLight,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF7ECAC0),
      onPrimary: const Color(0xFF0A3029),
      primaryContainer: const Color(0xFF1B4B42),
      onPrimaryContainer: const Color(0xFFCDEEE7),
      secondary: const Color(0xFFE88D60),
      onSecondary: const Color(0xFF431804),
      secondaryContainer: const Color(0xFF572B16),
      onSecondaryContainer: const Color(0xFFFADCCF),
      surface: _bgDark,
      onSurface: const Color(0xFFEBE7DF),
      onSurfaceVariant: const Color(0xFFA7B0AC),
      surfaceContainerLowest: const Color(0xFF101312),
      surfaceContainerLow: _surfaceDark,
      surfaceContainer: const Color(0xFF232926),
      surfaceContainerHigh: const Color(0xFF2A312E),
      surfaceContainerHighest: const Color(0xFF333B37),
      outlineVariant: const Color(0xFF353D3A),
      error: const Color(0xFFF29089),
      onError: const Color(0xFF59100C),
      errorContainer: const Color(0xFF511C19),
      onErrorContainer: const Color(0xFFFCDAD7),
    );

    return _buildTheme(colorScheme, KotobaColors.dark);
  }

  static ThemeData _buildTheme(
    ColorScheme colorScheme,
    KotobaColors kotobaColors,
  ) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final baseText = Typography.material2021(
      colorScheme: colorScheme,
    ).black.apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        );

    final textTheme = baseText.copyWith(
      displaySmall: baseText.displaySmall?.copyWith(
        fontSize: 38,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      titleSmall: baseText.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(fontSize: 16, height: 1.35),
      bodyMedium: baseText.bodyMedium?.copyWith(fontSize: 14, height: 1.35),
      labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      extensions: [kotobaColors],
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: isDark ? colorScheme.surfaceContainerLow : _surfaceLight,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: kotobaColors.cardBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor:
            isDark ? colorScheme.surfaceContainerLow : _surfaceLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: kotobaColors.cardBorder, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedColor: colorScheme.primaryContainer,
        side: BorderSide(color: kotobaColors.cardBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        labelStyle: textTheme.labelLarge,
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onPrimaryContainer,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(
        color: kotobaColors.cardBorder,
        space: 1,
        thickness: 1,
      ),
    );
  }
}