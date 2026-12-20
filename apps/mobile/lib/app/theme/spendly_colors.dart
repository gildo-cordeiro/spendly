import 'package:flutter/painting.dart';

/// Tokens de cor do Spendly (fonte: documento Upgrade, identidade 2.0).
/// Mantenha em sincronia com `apps/web/src/index.css`.
abstract final class SpendlyColors {
  static const primary = Color(0xFF7058C8);
  static const primaryDark = Color(0xFF20243A);
  static const secondary = Color(0xFFA99AE8);
  static const secondaryLight = Color(0xFFE9E5F8);

  static const background = Color(0xFFF5F6FA);
  static const surface = Color(0xFFFFFFFF);

  static const textPrimary = Color(0xFF20243A);
  static const textSecondary = Color(0xFF727B91);

  static const border = Color(0xFFE9EAF0);

  static const success = Color(0xFF278B68);
  static const warning = Color(0xFFD99A36);
  static const danger = Color(0xFFD95C65);
}

/// Tokens do modo escuro: a mesma marca clareada para manter contraste AA sobre
/// fundos escuros.
abstract final class SpendlyDarkColors {
  static const primary = Color(0xFFB3A5F0);
  static const onPrimary = Color(0xFF14121F);
  static const secondary = Color(0xFFC9BEF4);
  static const accentSurface = Color(0xFF2C2745);
  static const onAccentSurface = Color(0xFFDDD6FA);

  static const background = Color(0xFF14121F);
  static const surface = Color(0xFF1D1A2B);

  static const textPrimary = Color(0xFFECEAF5);
  static const textSecondary = Color(0xFFADA9C4);

  static const border = Color(0xFF332F47);

  static const success = Color(0xFF5CCB9F);
  static const warning = Color(0xFFE9B567);
  static const danger = Color(0xFFF08A92);
}
