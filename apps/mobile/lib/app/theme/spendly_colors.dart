import 'package:flutter/painting.dart';

/// Tokens de cor do Spendly (fonte: spec, seção 2).
/// Mantenha em sincronia com `apps/web/src/index.css`.
abstract final class SpendlyColors {
  static const primary = Color(0xFF5275D8);
  static const primaryDark = Color(0xFF202A44);
  static const secondary = Color(0xFFA995E8);
  static const secondaryLight = Color(0xFFF1EEFA);

  static const background = Color(0xFFF5F7FB);
  static const surface = Color(0xFFFFFFFF);

  static const textPrimary = Color(0xFF202A44);
  static const textSecondary = Color(0xFF727B91);

  static const border = Color(0xFFE9EAF0);

  static const success = Color(0xFF278B68);
  static const warning = Color(0xFFD99A36);
  static const danger = Color(0xFFD95C65);
}

/// Tokens do modo escuro: a mesma marca clareada para manter contraste AA sobre
/// fundos escuros.
abstract final class SpendlyDarkColors {
  static const primary = Color(0xFF8FA8F0);
  static const onPrimary = Color(0xFF10141F);
  static const secondary = Color(0xFFBBAAF0);
  static const accentSurface = Color(0xFF2B2948);
  static const onAccentSurface = Color(0xFFDCD3FA);

  static const background = Color(0xFF10141F);
  static const surface = Color(0xFF1A2030);

  static const textPrimary = Color(0xFFE7EAF3);
  static const textSecondary = Color(0xFFA3ABBF);

  static const border = Color(0xFF2E3648);

  static const success = Color(0xFF5CCB9F);
  static const warning = Color(0xFFE9B567);
  static const danger = Color(0xFFF08A92);
}
