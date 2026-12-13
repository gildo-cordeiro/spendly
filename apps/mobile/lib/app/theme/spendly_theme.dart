import 'package:material_ui/material_ui.dart';

import 'spendly_colors.dart';

abstract final class SpendlyTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: SpendlyColors.primary,
      primary: SpendlyColors.primary,
      secondary: SpendlyColors.secondary,
      surface: SpendlyColors.surface,
      onSurface: SpendlyColors.textPrimary,
      error: SpendlyColors.danger,
    );
    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SpendlyColors.background,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: SpendlyColors.primary,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(color: SpendlyColors.textSecondary),
      ),
      cardTheme: const CardThemeData(
        color: SpendlyColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: SpendlyColors.border),
        ),
      ),
    );
  }
}
