import 'package:material_ui/material_ui.dart';

import 'spendly_colors.dart';

/// Cores da marca resolvidas para o tema atual (claro ou escuro). Nas telas,
/// use `context.palette` em vez dos tokens fixos de [SpendlyColors].
@immutable
class SpendlyPalette extends ThemeExtension<SpendlyPalette> {
  const SpendlyPalette({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.accentSurface,
    required this.onAccentSurface,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.danger,
  });

  static const light = SpendlyPalette(
    primary: SpendlyColors.primary,
    onPrimary: SpendlyColors.surface,
    secondary: SpendlyColors.secondary,
    accentSurface: SpendlyColors.secondaryLight,
    onAccentSurface: SpendlyColors.primaryDark,
    background: SpendlyColors.background,
    surface: SpendlyColors.surface,
    textPrimary: SpendlyColors.textPrimary,
    textSecondary: SpendlyColors.textSecondary,
    border: SpendlyColors.border,
    success: SpendlyColors.success,
    warning: SpendlyColors.warning,
    danger: SpendlyColors.danger,
  );

  static const dark = SpendlyPalette(
    primary: SpendlyDarkColors.primary,
    onPrimary: SpendlyDarkColors.onPrimary,
    secondary: SpendlyDarkColors.secondary,
    accentSurface: SpendlyDarkColors.accentSurface,
    onAccentSurface: SpendlyDarkColors.onAccentSurface,
    background: SpendlyDarkColors.background,
    surface: SpendlyDarkColors.surface,
    textPrimary: SpendlyDarkColors.textPrimary,
    textSecondary: SpendlyDarkColors.textSecondary,
    border: SpendlyDarkColors.border,
    success: SpendlyDarkColors.success,
    warning: SpendlyDarkColors.warning,
    danger: SpendlyDarkColors.danger,
  );

  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color accentSurface;
  final Color onAccentSurface;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color warning;
  final Color danger;

  @override
  SpendlyPalette copyWith({
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? accentSurface,
    Color? onAccentSurface,
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? warning,
    Color? danger,
  }) => SpendlyPalette(
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    secondary: secondary ?? this.secondary,
    accentSurface: accentSurface ?? this.accentSurface,
    onAccentSurface: onAccentSurface ?? this.onAccentSurface,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    border: border ?? this.border,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
  );

  @override
  SpendlyPalette lerp(SpendlyPalette? other, double t) {
    if (other == null) return this;
    return SpendlyPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      accentSurface: Color.lerp(accentSurface, other.accentSurface, t)!,
      onAccentSurface: Color.lerp(onAccentSurface, other.onAccentSurface, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension SpendlyPaletteContext on BuildContext {
  SpendlyPalette get palette =>
      Theme.of(this).extension<SpendlyPalette>() ?? SpendlyPalette.light;
}
