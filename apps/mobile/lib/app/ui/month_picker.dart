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
    super.key,
  });

  final ReferenceMonth value;
  final ValueChanged<ReferenceMonth> onChanged;
  final ReferenceMonth? min;
  final ReferenceMonth? max;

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
        const SizedBox(width: SpendlySpacing.sm),
        Semantics(
          liveRegion: true,
          child: Text(
            value.label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(width: SpendlySpacing.sm),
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
