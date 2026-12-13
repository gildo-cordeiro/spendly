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
