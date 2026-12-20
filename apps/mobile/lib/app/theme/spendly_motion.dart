import 'package:material_ui/material_ui.dart';

/// Durações e curva padrão das animações do Spendly.
abstract final class SpendlyMotion {
  static const short = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 280);
  static const curve = Curves.easeOutCubic;
}
