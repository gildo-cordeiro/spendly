import 'package:material_ui/material_ui.dart';

import '../../core/date/reference_month.dart';
import '../theme/spendly_spacing.dart';

/// Seletor de mês e ano com setas para o mês anterior e o próximo.
class MonthPicker extends StatelessWidget {
  const MonthPicker({
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.compact = false,
    super.key,
  });

  final ReferenceMonth value;
  final ValueChanged<ReferenceMonth> onChanged;
  final ReferenceMonth? min;
  final ReferenceMonth? max;

  /// Mostra o mês abreviado ("dez. 2026"), para caber ao lado de outros controles.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final min = this.min;
    final max = this.max;
    final canGoBack = min == null || value.compareTo(min) > 0;
    final canGoForward = max == null || value.compareTo(max) < 0;
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Mês anterior',
          color: colorScheme.primary,
          onPressed: canGoBack ? () => onChanged(value.previous) : null,
          icon: const Icon(Icons.chevron_left),
        ),
        if (!compact) const SizedBox(width: SpendlySpacing.sm),
        Semantics(
          liveRegion: true,
          label: compact ? value.label : null,
          excludeSemantics: compact,
          child: Text(
            compact ? value.shortLabel : value.label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (!compact) const SizedBox(width: SpendlySpacing.sm),
        IconButton(
          tooltip: 'Próximo mês',
          color: colorScheme.primary,
          onPressed: canGoForward ? () => onChanged(value.next) : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
