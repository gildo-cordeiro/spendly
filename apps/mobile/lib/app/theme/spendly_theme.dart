import 'package:material_ui/material_ui.dart';

import 'spendly_colors.dart';
import 'spendly_spacing.dart';

abstract final class SpendlyTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: SpendlyColors.primary,
      primary: SpendlyColors.primary,
      onPrimary: SpendlyColors.surface,
      secondary: SpendlyColors.secondary,
      secondaryContainer: SpendlyColors.secondaryLight,
      onSecondaryContainer: SpendlyColors.primaryDark,
      surface: SpendlyColors.surface,
      onSurface: SpendlyColors.textPrimary,
      onSurfaceVariant: SpendlyColors.textSecondary,
      outline: SpendlyColors.border,
      outlineVariant: SpendlyColors.border,
      error: SpendlyColors.danger,
    );
    const buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(SpendlySpacing.radiusSm)),
    );
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: SpendlySpacing.xl,
      vertical: SpendlySpacing.md,
    );
    const buttonTextStyle = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );
    const fieldRadius = BorderRadius.all(
      Radius.circular(SpendlySpacing.radiusSm),
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SpendlyColors.background,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: SpendlyColors.primary,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: SpendlyColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: SpendlyColors.textPrimary),
        bodyMedium: TextStyle(color: SpendlyColors.textPrimary),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: SpendlyColors.background,
        foregroundColor: SpendlyColors.textPrimary,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: SpendlyColors.surface,
      ),
      cardTheme: const CardThemeData(
        color: SpendlyColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(SpendlySpacing.radiusMd),
          ),
          side: BorderSide(color: SpendlyColors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(64, SpendlySpacing.minTouchTarget),
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonTextStyle,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SpendlyColors.primary,
          minimumSize: const Size(64, SpendlySpacing.minTouchTarget),
          padding: buttonPadding,
          shape: buttonShape,
          side: const BorderSide(color: SpendlyColors.primary),
          textStyle: buttonTextStyle,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: SpendlyColors.surface,
        contentPadding: EdgeInsets.symmetric(
          horizontal: SpendlySpacing.lg,
          vertical: SpendlySpacing.md,
        ),
        labelStyle: TextStyle(color: SpendlyColors.textSecondary),
        hintStyle: TextStyle(color: SpendlyColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: SpendlyColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: SpendlyColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: SpendlyColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: SpendlyColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: SpendlyColors.danger, width: 2),
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: SpendlyColors.surface,
        selectedColor: SpendlyColors.secondaryLight,
        checkmarkColor: SpendlyColors.primaryDark,
        labelStyle: TextStyle(color: SpendlyColors.textPrimary),
        side: BorderSide(color: SpendlyColors.border),
        shape: StadiumBorder(),
      ),
    );
  }
}
