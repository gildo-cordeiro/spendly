import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';

class CommitmentsSection extends StatelessWidget {
  const CommitmentsSection({required this.summary, super.key});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = context.palette.textSecondary;
    final monthLabel = ReferenceMonth.parse(summary.nextMonth).label;
    final purchases = summary.nextMonthInstallments.purchases.toList();
    final items = summary.nextMonthRecurring.items.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'COMPROMISSOS DO PRÓXIMO MÊS',
          style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(monthLabel, style: textTheme.bodySmall?.copyWith(color: muted)),
        const SizedBox(height: SpendlySpacing.md),
        _CommitmentCard(
          title: 'Parcelas',
          cents: summary.nextMonthInstallments.totalCents,
          summaryText: purchases.isEmpty
              ? 'Nenhuma parcela prevista'
              : '${purchases.length} '
                    '${purchases.length == 1 ? 'compra parcelada prevista' : 'compras parceladas previstas'}',
          hasDetails: purchases.isNotEmpty,
          details: [
            for (final purchase in purchases) _PurchaseRow(purchase: purchase),
          ],
        ),
        const SizedBox(height: SpendlySpacing.md),
        _CommitmentCard(
          title: 'Despesas fixas',
          cents: summary.nextMonthRecurring.totalCents,
          summaryText: items.isEmpty
              ? 'Nenhuma despesa fixa prevista'
              : '${items.length} '
                    '${items.length == 1 ? 'despesa recorrente prevista' : 'despesas recorrentes previstas'}',
          hasDetails: items.isNotEmpty,
          details: [for (final item in items) _RecurringRow(item: item)],
        ),
        const SizedBox(height: SpendlySpacing.md),
        Semantics(
          label:
              'Total comprometido em $monthLabel: '
              '${formatBrl(summary.committedCents)}, previsão',
          excludeSemantics: true,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Total comprometido (previsão)',
                  style: textTheme.bodyMedium?.copyWith(color: muted),
                ),
              ),
              Text(
                formatBrl(summary.committedCents),
                style: textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CommitmentCard extends StatefulWidget {
  const _CommitmentCard({
    required this.title,
    required this.cents,
    required this.summaryText,
    required this.hasDetails,
    required this.details,
  });

  final String title;
  final int cents;
  final String summaryText;
  final bool hasDetails;
  final List<Widget> details;

  @override
  State<_CommitmentCard> createState() => _CommitmentCardState();
}

class _CommitmentCardState extends State<_CommitmentCard> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    return SpendlyCard(
      onTap: widget.hasDetails
          ? () => setState(() => _expanded = !_expanded)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(widget.title, style: textTheme.titleMedium)),
              Text(
                formatBrl(widget.cents),
                style: textTheme.titleMedium?.copyWith(
                  color: palette.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: SpendlySpacing.sm),
          Text(
            widget.hasDetails
                ? '${widget.summaryText} · ${_expanded ? 'Ocultar detalhes' : 'Ver detalhes →'}'
                : widget.summaryText,
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
          if (_expanded) ...[
            const SizedBox(height: SpendlySpacing.sm),
            ...widget.details,
          ],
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
  const AttentionCard({
    required this.plan,
    required this.onOpenPlanning,
    super.key,
  });

  final MonthlyPlan? plan;
  final VoidCallback onOpenPlanning;

  @override
  Widget build(BuildContext context) {
    final plan = this.plan;
    final groups = (plan?.groups ?? const <GroupIndicator>[])
        .where((group) => group.status != GroupIndicatorStatusEnum.ON_TRACK)
        .toList();
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodyMedium?.copyWith(
      color: context.palette.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: SpendlySpacing.lg),
      child: SpendlyCard(
        title: 'Atenção neste mês',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (plan == null || plan.incomeCents == 0) ...[
              Text(
                'Cadastre as receitas do mês para receber alertas do 50/30/20.',
                style: muted,
              ),
              TextButton(
                onPressed: onOpenPlanning,
                child: const Text('Ver planejamento'),
              ),
            ] else if (groups.isEmpty)
              Text(
                'Nada pede atenção agora. Tudo dentro do planejado.',
                style: muted,
              )
            else
              for (final group in groups) _AttentionRow(group: group),
          ],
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
