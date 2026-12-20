import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../../core/format/share_format.dart';
import '../expenses/expense_actions.dart';
import '../expenses/expense_labels.dart';
import '../mascot/mood_card.dart';
import '../planning/planning_page.dart';
import 'commitments_card.dart';
import 'summary_cubit.dart';

class SummaryPage extends StatelessWidget {
  const SummaryPage({required this.month, this.now = DateTime.now, super.key});

  final ReferenceMonth month;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          SummaryCubit(context.read<ExpenseRepository>(), month)..load(),
      child: SummaryView(month: month, now: now),
    );
  }
}

class SummaryView extends StatefulWidget {
  const SummaryView({required this.month, required this.now, super.key});

  final ReferenceMonth month;
  final DateTime Function() now;

  @override
  State<SummaryView> createState() => _SummaryViewState();
}

class _SummaryViewState extends State<SummaryView> with ExpenseActions {
  @override
  ReferenceMonth get actionsMonth => widget.month;

  @override
  DateTime actionsNow() => widget.now();

  @override
  void didUpdateWidget(SummaryView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.month != widget.month) {
      context.read<SummaryCubit>().load(widget.month);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SummaryCubit>();
    final state = context.watch<SummaryCubit>().state;
    final summary = state.summary;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: openExpenseForm,
        icon: const Icon(Icons.add),
        label: const Text('Nova despesa'),
      ),
      body: RefreshIndicator(
        onRefresh: cubit.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            SpendlySpacing.lg,
            SpendlySpacing.lg,
            SpendlySpacing.lg,
            SpendlySpacing.xxl * 3,
          ),
          children: [
            if (state.status == SummaryStatus.loading)
              const Padding(
                padding: EdgeInsets.only(bottom: SpendlySpacing.md),
                child: LinearProgressIndicator(
                  semanticsLabel: 'Carregando resumo',
                ),
              ),
            if (state.status == SummaryStatus.failed && state.message != null)
              Padding(
                padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormAlert(state.message!),
                    TextButton(
                      onPressed: cubit.load,
                      child: const Text('Tentar de novo'),
                    ),
                  ],
                ),
              ),
            if (summary != null) ...[
              MoodCard(month: state.month),
              _TotalsCard(summary: summary),
              const SizedBox(height: SpendlySpacing.lg),
              AttentionCard(plan: state.plan),
              if (context.read<ExpenseRepository>().profile == 'COUPLE') ...[
                _RegistrantsCard(registrants: summary.byRegistrant.toList()),
                const SizedBox(height: SpendlySpacing.lg),
              ],
              if (summary.budget != null) ...[
                _BudgetCard(budget: summary.budget!),
                const SizedBox(height: SpendlySpacing.lg),
              ],
              _PlanCard(
                plan: state.plan,
                month: state.month,
                onOpen: () => PlanningPage.open(context, month: widget.month),
              ),
              const SizedBox(height: SpendlySpacing.lg),
              _CategoriesCard(summary: summary, month: state.month),
              const SizedBox(height: SpendlySpacing.lg),
              CommitmentsCard(summary: summary),
              const SizedBox(height: SpendlySpacing.lg),
              _UpcomingCard(summary: summary),
            ],
          ],
        ),
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(
      color: context.palette.textSecondary,
    );
    return SpendlyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Total gasto no mês', style: muted),
          const SizedBox(height: SpendlySpacing.xs),
          Text(
            formatBrl(summary.totalCents),
            style: textTheme.headlineMedium?.copyWith(
              color: context.palette.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: SpendlySpacing.md),
          Row(
            children: [
              Expanded(
                child: _Amount(
                  label: 'Pago',
                  cents: summary.paidCents,
                  color: context.palette.success,
                ),
              ),
              Expanded(
                child: _Amount(
                  label: 'Pendente',
                  cents: summary.pendingCents,
                  color: context.palette.textPrimary,
                ),
              ),
            ],
          ),
          if (summary.incomeCents != null) ...[
            const SizedBox(height: SpendlySpacing.md),
            _Amount(
              label: 'Receitas do mês',
              cents: summary.incomeCents!,
              color: context.palette.primary,
            ),
          ],
          if (summary.availableBalanceCents != null) ...[
            const SizedBox(height: SpendlySpacing.md),
            _Amount(
              label: 'Saldo disponível',
              cents: summary.availableBalanceCents!,
              color: summary.availableBalanceCents! < 0
                  ? context.palette.danger
                  : context.palette.success,
            ),
          ],
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.budget});

  final BudgetStatus budget;

  @override
  Widget build(BuildContext context) {
    final exceeded = budget.balanceCents < 0;
    final used = formatShare(budget.usedBasisPoints);
    final color = exceeded ? context.palette.danger : context.palette.primary;
    return SpendlyCard(
      title: 'Orçamento do mês',
      child: Semantics(
        label:
            'Orçamento de ${formatBrl(budget.amountCents)}, '
            '${exceeded ? 'estourado em ${formatBrl(-budget.balanceCents)}' : 'saldo de ${formatBrl(budget.balanceCents)}'}, '
            '$used usado',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _Amount(
                    label: 'Orçamento',
                    cents: budget.amountCents,
                    color: context.palette.textPrimary,
                  ),
                ),
                Expanded(
                  child: _Amount(
                    label: exceeded
                        ? 'Acima do orçamento'
                        : 'Restante do orçamento',
                    cents: exceeded
                        ? -budget.balanceCents
                        : budget.balanceCents,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: SpendlySpacing.md),
            _ProgressBar(basisPoints: budget.usedBasisPoints, color: color),
            const SizedBox(height: SpendlySpacing.xs),
            Text(
              '$used usado',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.basisPoints, required this.color});

  final int basisPoints;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: (basisPoints.clamp(0, 10000)) / 10000,
        minHeight: 8,
        color: color,
        backgroundColor: context.palette.accentSurface,
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.month,
    required this.onOpen,
  });

  final MonthlyPlan? plan;
  final ReferenceMonth month;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final plan = this.plan;
    return SpendlyCard(
      title: 'Método 50/30/20',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (plan == null)
            Text(
              'Informe a renda de ${month.label} para ver quanto cada grupo pode gastar.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.palette.textSecondary),
            )
          else ...[
            for (final group in plan.groups) _GroupIndicatorRow(group: group),
            if (plan.unclassifiedCents > 0)
              Padding(
                padding: const EdgeInsets.only(top: SpendlySpacing.sm),
                child: Text(
                  'Sem classificação: ${formatBrl(plan.unclassifiedCents)}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.palette.textSecondary),
                ),
              ),
          ],
          const SizedBox(height: SpendlySpacing.sm),
          TextButton(
            onPressed: onOpen,
            child: Text(
              plan == null ? 'Planejar o mês' : 'Editar planejamento',
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupIndicatorRow extends StatelessWidget {
  const _GroupIndicatorRow({required this.group});

  final GroupIndicator group;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final label = switch (group.budgetGroup) {
      GroupIndicatorBudgetGroupEnum.NEEDS => 'Necessidades',
      GroupIndicatorBudgetGroupEnum.WANTS => 'Desejos',
      _ => 'Poupança',
    };
    final exceeded = group.status == GroupIndicatorStatusEnum.EXCEEDED;
    final color = exceeded
        ? palette.danger
        : group.budgetGroup == GroupIndicatorBudgetGroupEnum.WANTS
        ? palette.secondary
        : palette.primary;
    final status = switch (group.status) {
      GroupIndicatorStatusEnum.EXCEEDED => 'acima do planejado',
      GroupIndicatorStatusEnum.NEAR_LIMIT => 'perto do limite',
      _ => 'dentro do planejado',
    };
    final used = formatBrl(group.usedCents);
    final planned = formatBrl(group.plannedCents);
    return Semantics(
      label:
          '$label, ${formatShare(group.basisPoints)} da renda: $used de '
          '$planned, $status',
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
                    '$label · ${formatShare(group.basisPoints)}',
                    style: textTheme.bodyLarge,
                  ),
                ),
                Text(
                  '$used de $planned',
                  style: textTheme.bodyMedium?.copyWith(
                    color: exceeded ? palette.danger : palette.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: SpendlySpacing.xs),
            _ProgressBar(basisPoints: group.usedBasisPoints, color: color),
          ],
        ),
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({
    required this.label,
    required this.cents,
    required this.color,
  });

  final String label;
  final int cents;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final amount = formatBrl(cents);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: context.palette.textSecondary,
            ),
          ),
          Text(amount, style: textTheme.titleMedium?.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _RegistrantsCard extends StatelessWidget {
  const _RegistrantsCard({required this.registrants});

  final List<RegistrantShare> registrants;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SpendlyCard(
      title: 'Quem registrou',
      child: registrants.isEmpty
          ? Text(
              'Nenhuma despesa do casal neste mês.',
              style: textTheme.bodyMedium?.copyWith(
                color: context.palette.textSecondary,
              ),
            )
          : Column(
              children: [
                for (final registrant in registrants)
                  _RegistrantRow(registrant: registrant),
              ],
            ),
    );
  }
}

class _RegistrantRow extends StatelessWidget {
  const _RegistrantRow({required this.registrant});

  final RegistrantShare registrant;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final amount = formatBrl(registrant.totalCents);
    final percent = formatShare(registrant.shareBasisPoints);
    return Semantics(
      label: '${registrant.name}: $amount, $percent do total',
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
                    registrant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge,
                  ),
                ),
                const SizedBox(width: SpendlySpacing.sm),
                Text(amount, style: textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: SpendlySpacing.xs),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      SpendlySpacing.radiusPill,
                    ),
                    child: LinearProgressIndicator(
                      value: registrant.shareBasisPoints / 10000,
                      minHeight: 6,
                      color: context.palette.primary,
                      backgroundColor: context.palette.border,
                    ),
                  ),
                ),
                const SizedBox(width: SpendlySpacing.sm),
                Text(
                  percent,
                  style: textTheme.bodySmall?.copyWith(
                    color: context.palette.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoriesCard extends StatelessWidget {
  const _CategoriesCard({required this.summary, required this.month});

  final MonthlySummary summary;
  final ReferenceMonth month;
  String get _emptyMessage => 'Nenhuma despesa em ${month.label}.';

  @override
  Widget build(BuildContext context) {
    final shares = summary.byCategory;
    return SpendlyCard(
      title: 'Por categoria',
      child: shares.isEmpty
          ? Text(
              _emptyMessage,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.palette.textSecondary),
            )
          : Column(
              children: [
                for (final share in shares) _CategoryShareRow(share: share),
              ],
            ),
    );
  }
}

class _CategoryShareRow extends StatelessWidget {
  const _CategoryShareRow({required this.share});

  final CategoryShare share;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final category = share.category;
    final amount = formatBrl(share.totalCents);
    final percent = formatShare(share.shareBasisPoints);
    return Semantics(
      label: '${category.name}: $amount, $percent do total',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.sm),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: context.palette.accentSurface,
              foregroundColor: context.palette.primary,
              child: Icon(categoryIcon(category.icon), size: 20),
            ),
            const SizedBox(width: SpendlySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyLarge,
                        ),
                      ),
                      const SizedBox(width: SpendlySpacing.sm),
                      Text(amount, style: textTheme.titleSmall),
                    ],
                  ),
                  const SizedBox(height: SpendlySpacing.xs),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            SpendlySpacing.radiusPill,
                          ),
                          child: LinearProgressIndicator(
                            value: share.shareBasisPoints / 10000,
                            minHeight: 6,
                            color: context.palette.primary,
                            backgroundColor: context.palette.border,
                          ),
                        ),
                      ),
                      const SizedBox(width: SpendlySpacing.sm),
                      Text(
                        percent,
                        style: textTheme.bodySmall?.copyWith(
                          color: context.palette.textSecondary,
                        ),
                      ),
                    ],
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

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    final upcoming = summary.upcomingInstallments;
    return SpendlyCard(
      title: 'Próximas parcelas',
      child: upcoming.isEmpty
          ? Text(
              'Nenhuma parcela pendente nos próximos meses.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: context.palette.textSecondary),
            )
          : Column(
              children: [
                for (final (index, item) in upcoming.indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  _UpcomingRow(item: item),
                ],
              ],
            ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({required this.item});

  final UpcomingInstallment item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final amount = formatBrl(item.amountCents);
    final installment = 'Parcela ${item.number} de ${item.installmentCount}';
    final due = 'vence ${formatDate(item.dueDate)}';
    return Semantics(
      label:
          '${item.description}, $installment, ${item.category.name}, '
          '$due, $amount',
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
                    [installment, item.category.name, due].join(' · '),
                    style: textTheme.bodySmall?.copyWith(
                      color: context.palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SpendlySpacing.sm),
            Text(amount, style: textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}
