import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';

class CommitmentsCard extends StatefulWidget {
  const CommitmentsCard({required this.summary, super.key});

  final MonthlySummary summary;

  @override
  State<CommitmentsCard> createState() => _CommitmentsCardState();
}

class _CommitmentsCardState extends State<CommitmentsCard> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final installments = summary.nextMonthInstallments;
    final recurring = summary.nextMonthRecurring;
    final purchases = installments.purchases.toList();
    final items = recurring.items.toList();
    final monthName = ReferenceMonth.parse(summary.nextMonth).label
        .toLowerCase();
    final textTheme = Theme.of(context).textTheme;
    final secondary = textTheme.bodySmall?.copyWith(
      color: context.palette.textSecondary,
    );
    return SpendlyCard(
      title: 'Compromissos de $monthName',
      child: purchases.isEmpty && items.isEmpty
          ? Text(
              'Nenhuma parcela ou despesa fixa prevista para $monthName.',
              style: textTheme.bodyMedium?.copyWith(
                color: context.palette.textSecondary,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  formatBrl(summary.committedCents),
                  style: textTheme.headlineMedium,
                ),
                Text(
                  'Previsão de compromissos já conhecidos, não o saldo.',
                  style: secondary,
                ),
                const SizedBox(height: SpendlySpacing.md),
                _TotalRow(
                  label:
                      'Parcelas · ${purchases.length} '
                      '${purchases.length == 1 ? 'compra' : 'compras'}',
                  cents: installments.totalCents,
                ),
                _TotalRow(
                  label:
                      'Despesas fixas · ${items.length} '
                      '${items.length == 1 ? 'despesa' : 'despesas'}',
                  cents: recurring.totalCents,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => setState(() => _expanded = !_expanded),
                    child: Text(
                      _expanded ? 'Ocultar detalhes' : 'Ver detalhes',
                    ),
                  ),
                ),
                if (_expanded) ...[
                  if (purchases.isNotEmpty) ...[
                    Text('Parcelas', style: textTheme.titleSmall),
                    for (final purchase in purchases)
                      _PurchaseRow(purchase: purchase),
                  ],
                  if (items.isNotEmpty) ...[
                    const SizedBox(height: SpendlySpacing.md),
                    Text('Despesas fixas', style: textTheme.titleSmall),
                    for (final item in items) _RecurringRow(item: item),
                  ],
                ],
              ],
            ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.cents});

  final String label;
  final int cents;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: textTheme.bodyMedium)),
          Text(formatBrl(cents), style: textTheme.titleSmall),
        ],
      ),
    );
  }
}

class _PurchaseRow extends StatelessWidget {
  const _PurchaseRow({required this.purchase});

  final InstallmentPurchase purchase;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final progress = purchase.installmentCount > 0
        ? purchase.paidCount / purchase.installmentCount
        : 0.0;
    final detail = [
      '${purchase.paidCount}/${purchase.installmentCount} pagas',
      'próxima: ${purchase.nextNumber}ª parcela, vence ${formatDate(purchase.dueDate)}',
      if (purchase.remainingCount > 0) 'restam ${purchase.remainingCount}',
    ].join(' · ');
    return Semantics(
      label:
          '${purchase.description}, $detail, ${formatBrl(purchase.amountCents)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    purchase.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge,
                  ),
                ),
                const SizedBox(width: SpendlySpacing.sm),
                Text(
                  formatBrl(purchase.amountCents),
                  style: textTheme.titleSmall,
                ),
              ],
            ),
            Text(
              detail,
              style: textTheme.bodySmall?.copyWith(
                color: context.palette.textSecondary,
              ),
            ),
            const SizedBox(height: SpendlySpacing.xs),
            LinearProgressIndicator(value: progress, minHeight: 6),
          ],
        ),
      ),
    );
  }
}

class _RecurringRow extends StatelessWidget {
  const _RecurringRow({required this.item});

  final RecurringCommitment item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final due = 'vence ${formatDate(item.dueDate)}';
    return Semantics(
      label:
          '${item.description}, ${item.category.name}, $due, '
          '${formatBrl(item.amountCents)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge,
                  ),
                  Text(
                    '${item.category.name} · $due',
                    style: textTheme.bodySmall?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SpendlySpacing.sm),
            Text(formatBrl(item.amountCents), style: textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}

class AttentionCard extends StatelessWidget {
  const AttentionCard({required this.plan, super.key});

  final MonthlyPlan? plan;

  @override
  Widget build(BuildContext context) {
    final groups = (plan?.groups ?? const <GroupIndicator>[])
        .where((group) => group.status != GroupIndicatorStatusEnum.ON_TRACK)
        .toList();
    if (groups.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: SpendlySpacing.lg),
      child: SpendlyCard(
        title: 'Atenção neste mês',
        child: Column(
          children: [for (final group in groups) _AttentionRow(group: group)],
        ),
      ),
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({required this.group});

  final GroupIndicator group;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final name = switch (group.budgetGroup) {
      GroupIndicatorBudgetGroupEnum.NEEDS => 'Necessidades',
      GroupIndicatorBudgetGroupEnum.WANTS => 'Desejos',
      _ => 'Poupança',
    };
    final exceeded = group.status == GroupIndicatorStatusEnum.EXCEEDED;
    final title =
        '$name: ${exceeded ? 'passou do planejado' : 'perto do limite'}';
    final percent = (group.usedBasisPoints / 100).round();
    final detail = [
      '${formatBrl(group.usedCents)} de ${formatBrl(group.plannedCents)}',
      '$percent%',
      if (exceeded) 'excedeu ${formatBrl(-group.remainingCents)}',
    ].join(' · ');
    return Semantics(
      label: '$title, $detail',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 20,
              color: exceeded ? palette.danger : palette.textSecondary,
            ),
            const SizedBox(width: SpendlySpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.bodyLarge),
                  Text(
                    detail,
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
