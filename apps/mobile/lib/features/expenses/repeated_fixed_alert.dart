import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../../core/notification_import/repeated_fixed_expense.dart';

class RepeatedFixedAlert extends StatelessWidget {
  const RepeatedFixedAlert({
    required this.fixed,
    required this.onAlreadyRegistered,
    required this.onRegisterAnyway,
    super.key,
  });

  final RepeatedFixedExpense fixed;
  final VoidCallback onAlreadyRegistered;
  final VoidCallback onRegisterAnyway;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final day = formatDate(fixed.dueDate);
    final name = [fixed.description, ?fixed.cardName].join(' · ');
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(SpendlySpacing.lg),
        decoration: BoxDecoration(
          color: palette.warning.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(SpendlySpacing.radiusMd),
          border: Border.all(color: palette.warning),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Você já tem essa despesa fixa',
              style: textTheme.titleSmall?.copyWith(color: palette.textPrimary),
            ),
            const SizedBox(height: SpendlySpacing.xs),
            Text(
              'Parece ser a mesma cobrança. Lançar de novo vai contar duas '
              'vezes no mês.',
              style: textTheme.bodyMedium?.copyWith(color: palette.textPrimary),
            ),
            const SizedBox(height: SpendlySpacing.md),
            Container(
              padding: const EdgeInsets.all(SpendlySpacing.md),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(name, style: textTheme.bodyMedium)),
                  Text(
                    '${formatBrl(fixed.amountCents)} · '
                    '${day.substring(0, 5)}',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: SpendlySpacing.md),
            SpendlyButton(
              label: 'Já é essa, descartar aviso',
              expand: true,
              onPressed: onAlreadyRegistered,
            ),
            const SizedBox(height: SpendlySpacing.sm),
            SpendlyButton.secondary(
              label: 'Lançar mesmo assim',
              expand: true,
              onPressed: onRegisterAnyway,
            ),
          ],
        ),
      ),
    );
  }
}
