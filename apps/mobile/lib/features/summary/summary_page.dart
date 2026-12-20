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
            _ScopeSelector(scope: state.scope, onChanged: cubit.selectScope),
            const SizedBox(height: SpendlySpacing.md),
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
              _TotalsCard(summary: summary),
              const SizedBox(height: SpendlySpacing.lg),
              _CategoriesCard(
                summary: summary,
                month: state.month,
                scope: state.scope,
              ),
              const SizedBox(height: SpendlySpacing.lg),
              _UpcomingCard(summary: summary),
            ],
          ],
        ),
      ),
    );
  }
}

const _allScopes = 'ALL';

class _ScopeSelector extends StatelessWidget {
  const _ScopeSelector({required this.scope, required this.onChanged});

  final String? scope;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      showSelectedIcon: false,
      segments: [
        const ButtonSegment(value: _allScopes, label: Text('Tudo')),
        for (final MapEntry(:key, :value) in scopeLabels.entries)
          ButtonSegment(value: key, label: Text(value)),
      ],
      selected: {scope ?? _allScopes},
      onSelectionChanged: (selection) {
        final value = selection.single;
        onChanged(value == _allScopes ? null : value);
      },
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
        ],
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

class _CategoriesCard extends StatelessWidget {
  const _CategoriesCard({
    required this.summary,
    required this.month,
    required this.scope,
  });

  final MonthlySummary summary;
  final ReferenceMonth month;
  final String? scope;

  String get _emptyMessage => switch (scope) {
    'PERSONAL' => 'Nenhuma despesa pessoal em ${month.label}.',
    'SHARED' => 'Nenhuma despesa compartilhada em ${month.label}.',
    _ => 'Nenhuma despesa em ${month.label}.',
  };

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
