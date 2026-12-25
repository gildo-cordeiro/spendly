import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/money_format.dart';
import '../../core/format/share_format.dart';

Color changeColor(SpendlyPalette palette, int differenceCents) {
  if (differenceCents > 0) {
    return palette.danger;
  }
  return differenceCents < 0 ? palette.success : palette.textSecondary;
}

String changeLabel(CategoryChange change) => switch (change.trend) {
  CategoryChangeTrendEnum.NEW => 'Novo',
  CategoryChangeTrendEnum.NONE => 'Sem gasto',
  _ => formatChange(change.changeBasisPoints ?? 0),
};

class ChangeChip extends StatelessWidget {
  const ChangeChip({required this.change, super.key});

  final CategoryChange change;

  @override
  Widget build(BuildContext context) {
    final color = changeColor(context.palette, change.differenceCents);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SpendlySpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        changeLabel(change),
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class ChangesCard extends StatelessWidget {
  const ChangesCard({required this.comparison, super.key});

  final CategoryComparison comparison;

  @override
  Widget build(BuildContext context) {
    final increase = comparison.biggestIncrease;
    final decrease = comparison.biggestDecrease;
    if (increase == null && decrease == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
      child: SpendlyCard(
        title: 'O que mudou no mês',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (increase != null) _ChangeLine(change: increase, verb: 'subiu'),
            if (decrease != null) _ChangeLine(change: decrease, verb: 'caiu'),
          ],
        ),
      ),
    );
  }
}

class _ChangeLine extends StatelessWidget {
  const _ChangeLine({required this.change, required this.verb});

  final CategoryChange change;
  final String verb;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final difference = change.differenceCents;
    final amount =
        '${difference > 0 ? '+' : '−'} ${formatBrl(difference.abs())}';
    final percent = formatShare((change.changeBasisPoints ?? 0).abs());
    return Padding(
      padding: const EdgeInsets.only(top: SpendlySpacing.xs),
      child: Semantics(
        label: '${change.category.name} $verb $percent, $amount',
        excludeSemantics: true,
        child: Text.rich(
          TextSpan(
            style: textTheme.bodyMedium,
            children: [
              TextSpan(
                text: difference > 0 ? '▲ ' : '▼ ',
                style: TextStyle(color: changeColor(palette, difference)),
              ),
              TextSpan(
                text: change.category.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              TextSpan(text: ' $verb $percent '),
              TextSpan(
                text: '($amount)',
                style: TextStyle(color: palette.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
