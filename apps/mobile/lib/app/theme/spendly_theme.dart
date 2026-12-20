import 'package:material_ui/material_ui.dart';

import 'spendly_colors.dart';
import 'spendly_palette.dart';
import 'spendly_spacing.dart';

abstract final class SpendlyTheme {
  static ThemeData light() => _build(SpendlyPalette.light, Brightness.light);

  static ThemeData dark() => _build(SpendlyPalette.dark, Brightness.dark);

  static ThemeData _build(SpendlyPalette p, Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: SpendlyColors.primary,
      brightness: brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      secondary: p.secondary,
      secondaryContainer: p.accentSurface,
      onSecondaryContainer: p.onAccentSurface,
      surface: p.surface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      outline: p.border,
      outlineVariant: p.border,
      error: p.danger,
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
      brightness: brightness,
      fontFamily: 'Inter',
      colorScheme: colorScheme,
      extensions: [p],
      scaffoldBackgroundColor: p.background,
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'Sora',
          color: p.primary,
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Sora',
          color: p.textPrimary,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Sora',
          color: p.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Sora',
          color: p.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: p.textPrimary),
        bodyMedium: TextStyle(color: p.textPrimary),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.accentSurface,
        elevation: 0,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? p.primary
                : p.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? p.onAccentSurface
                : p.textSecondary,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.border,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(SpendlySpacing.radiusLg),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(SpendlySpacing.radiusLg),
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        selectedColor: p.onAccentSurface,
        selectedTileColor: p.accentSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SpendlySpacing.xl,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        elevation: 2,
        highlightElevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(SpendlySpacing.radiusMd),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.textPrimary,
        contentTextStyle: TextStyle(color: p.surface),
        actionTextColor: p.accentSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(SpendlySpacing.radiusSm),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(SpendlySpacing.radiusMd),
          ),
          side: BorderSide(color: p.border),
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
          foregroundColor: p.primary,
          minimumSize: const Size(64, SpendlySpacing.minTouchTarget),
          padding: buttonPadding,
          shape: buttonShape,
          side: BorderSide(color: p.primary),
          textStyle: buttonTextStyle,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SpendlySpacing.lg,
          vertical: SpendlySpacing.md,
        ),
        labelStyle: TextStyle(color: p.textSecondary),
        hintStyle: TextStyle(color: p.textSecondary),
        border: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: p.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: p.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: p.danger, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surface,
        selectedColor: p.accentSurface,
        checkmarkColor: p.primary,
        labelStyle: WidgetStateTextStyle.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? TextStyle(color: p.onAccentSurface, fontWeight: FontWeight.w600)
              : TextStyle(color: p.textPrimary),
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected) ? p.primary : p.border,
          ),
        ),
        shape: const StadiumBorder(),
      ),
    );
  }
}
