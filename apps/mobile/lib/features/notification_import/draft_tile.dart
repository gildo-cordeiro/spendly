import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../../core/notification_import/purchase_draft.dart';
import '../../core/notification_import/repeated_fixed_expense.dart';

class WarningTag extends StatelessWidget {
  const WarningTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final warning = context.palette.warning;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: warning.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SpendlySpacing.sm,
          vertical: SpendlySpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_amber_rounded, size: 14, color: warning),
            const SizedBox(width: SpendlySpacing.xs),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: context.palette.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DraftTile extends StatelessWidget {
  const DraftTile({
    required this.draft,
    required this.onTap,
    required this.onDismiss,
    this.repeated,
    super.key,
  });

  final PurchaseDraft draft;
  final VoidCallback onTap;
  final VoidCallback onDismiss;
  final RepeatedFixedExpense? repeated;

  @override
  Widget build(BuildContext context) {
    final success = context.palette.success;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: draft.isIncome ? Icon(Icons.add, color: success) : null,
      title: Text(draft.description),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${draft.bank.label} · ${formatDate(draft.date.toDate())}'
            '${draft.isIncome ? ' · Receita' : ''}',
          ),
          if (repeated case final fixed?) ...[
            const SizedBox(height: SpendlySpacing.xs),
            WarningTag('Parece a fixa ${fixed.description}'),
          ],
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            draft.isIncome
                ? '+ ${formatBrl(draft.amountCents)}'
                : formatBrl(draft.amountCents),
            style: draft.isIncome ? TextStyle(color: success) : null,
          ),
          IconButton(
            tooltip: 'Descartar',
            icon: const Icon(Icons.close),
            onPressed: onDismiss,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
