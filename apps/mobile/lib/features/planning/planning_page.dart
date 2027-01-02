import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../expenses/expense_form_page.dart';
import '../expenses/expense_labels.dart' show defaultExpenseDate;
import '../incomes/income_form_page.dart';
import 'forecast_section.dart';
import 'percent_input.dart';
import 'planning_cubit.dart';

class PlanningPage extends StatelessWidget {
  const PlanningPage({
    required this.month,
    this.now = DateTime.now,
    this.embedded = false,
    super.key,
  });

  final ReferenceMonth month;
  final DateTime Function() now;
  final bool embedded;

  static Future<void> open(
    BuildContext context, {
    required ReferenceMonth month,
  }) {
    return Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => PlanningPage(month: month)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PlanningCubit(
        context.read<ExpenseRepository>(),
        month,
        watchChanges: embedded,
      )..load(),
      child: PlanningView(now: now, embedded: embedded),
    );
  }
}

class PlanningView extends StatelessWidget {
  const PlanningView({required this.now, this.embedded = false, super.key});

  final DateTime Function() now;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PlanningCubit>();
    final state = context.watch<PlanningCubit>().state;
    final loaded = state.status != PlanningStatus.loading || state.revision > 0;
    return Scaffold(
      floatingActionButton: embedded
          ? AddEntryButton(
              onExpense: () => ExpenseFormPage.open(
                context,
                initialDate: defaultExpenseDate(state.month, now()),
              ),
              onIncome: () => IncomeFormPage.open(
                context,
                initialDate: defaultExpenseDate(state.month, now()),
              ),
            )
          : null,
      appBar: embedded
          ? null
          : AppBar(title: Text('Planejamento de ${state.month.label}')),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              SpendlySpacing.lg,
              SpendlySpacing.lg,
              SpendlySpacing.lg,
              SpendlySpacing.xxl * 3,
            ),
            children: [
              if (state.status == PlanningStatus.loading || state.busy)
                const Padding(
                  padding: EdgeInsets.only(bottom: SpendlySpacing.md),
                  child: LinearProgressIndicator(
                    semanticsLabel: 'Carregando planejamento',
                  ),
                ),
              if (state.message != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
                  child: state.error
                      ? FormAlert(state.message!)
                      : Text(
                          state.message!,
                          style: TextStyle(color: context.palette.success),
                        ),
                ),
              if (state.status == PlanningStatus.failed && state.revision == 0)
                TextButton(
                  onPressed: cubit.load,
                  child: const Text('Tentar de novo'),
                ),
              if (loaded && state.revision > 0) ...[
                _PlanSection(
                  key: ValueKey('plan-${state.revision}'),
                  state: state,
                ),
                const SizedBox(height: SpendlySpacing.lg),
                if (state.forecast != null) ...[
                  ForecastSection(
                    forecast: state.forecast!,
                    month: state.month,
                    closed:
                        state.month.compareTo(ReferenceMonth.fromDate(now())) <
                        0,
                  ),
                  const SizedBox(height: SpendlySpacing.lg),
                ],
                _IncomeSection(state: state),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanSection extends StatefulWidget {
  const _PlanSection({required this.state, super.key});

  final PlanningState state;

  @override
  State<_PlanSection> createState() => _PlanSectionState();
}

class _PlanSectionState extends State<_PlanSection> {
  late final TextEditingController _needs;
  late final TextEditingController _wants;
  late final TextEditingController _savings;
  var _adjusting = false;

  @override
  void initState() {
    super.initState();
    final groups = {
      for (final group in widget.state.plan?.groups ?? const <GroupIndicator>[])
        group.budgetGroup: group.basisPoints,
    };
    String text(GroupIndicatorBudgetGroupEnum group, int fallback) =>
        percentFieldText(groups[group] ?? fallback);
    _needs = TextEditingController(
      text: text(GroupIndicatorBudgetGroupEnum.NEEDS, 5000),
    );
    _wants = TextEditingController(
      text: text(GroupIndicatorBudgetGroupEnum.WANTS, 3000),
    );
    _savings = TextEditingController(
      text: text(GroupIndicatorBudgetGroupEnum.SAVINGS, 2000),
    );
  }

  @override
  void dispose() {
    _needs.dispose();
    _wants.dispose();
    _savings.dispose();
    super.dispose();
  }

  void _save() {
    final needs = parsePercentBasisPoints(_needs.text);
    final wants = parsePercentBasisPoints(_wants.text);
    final savings = parsePercentBasisPoints(_savings.text);
    if (needs == null || wants == null || savings == null) {
      return;
    }
    context.read<PlanningCubit>().savePlan(
      PlanRequest(
        (b) => b
          ..needsBasisPoints = needs
          ..wantsBasisPoints = wants
          ..savingsBasisPoints = savings,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.state.busy;
    final plan = widget.state.plan;
    final indicators = [
      for (final group in plan?.groups ?? const <GroupIndicator>[])
        if (group.budgetGroup != GroupIndicatorBudgetGroupEnum.UNCLASSIFIED)
          group,
    ];
    return SpendlyCard(
      title: 'Método 50/30/20',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _PlanTotal(
                    label: 'Renda do mês',
                    hint: 'soma das receitas',
                    cents: plan?.incomeCents ?? 0,
                  ),
                ),
                const SizedBox(width: SpendlySpacing.sm),
                Expanded(
                  child: _PlanTotal(
                    label: 'Teto de gastos',
                    hint: 'necessidades + desejos',
                    cents: plan?.spendingCeilingCents ?? 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SpendlySpacing.md),
          for (final group in indicators) _GroupUsage(group: group),
          if ((plan?.unclassifiedCents ?? 0) > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
              child: Text(
                'Sem classificação: ${formatBrl(plan!.unclassifiedCents)}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.palette.textSecondary),
              ),
            ),
          const Divider(height: SpendlySpacing.lg),
          Semantics(
            button: true,
            expanded: _adjusting,
            child: InkWell(
              onTap: () => setState(() => _adjusting = !_adjusting),
              borderRadius: BorderRadius.circular(SpendlySpacing.radiusSm),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: SpendlySpacing.minTouchTarget,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _adjusting ? 'Fechar' : 'Ajustar percentuais',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    Icon(
                      _adjusting ? Icons.expand_less : Icons.expand_more,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_adjusting) _editor(enabled),
        ],
      ),
    );
  }

  Widget _editor(bool enabled) {
    final cubit = context.read<PlanningCubit>();
    final percentFormatters = [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
    ];
    Widget percentField(String label, TextEditingController controller) =>
        Expanded(
          child: SpendlyTextField(
            label: label,
            controller: controller,
            suffixIcon: const Icon(Icons.percent, size: 18),
            enabled: enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: percentFormatters,
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: SpendlySpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            percentField('Necessidades', _needs),
            const SizedBox(width: SpendlySpacing.sm),
            percentField('Desejos', _wants),
            const SizedBox(width: SpendlySpacing.sm),
            percentField('Poupança', _savings),
          ],
        ),
        const SizedBox(height: SpendlySpacing.md),
        SpendlyButton(
          label: 'Salvar planejamento',
          onPressed: enabled ? _save : null,
        ),
        const SizedBox(height: SpendlySpacing.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: enabled ? cubit.repeatPlan : null,
              child: const Text('Repetir do mês anterior'),
            ),
            TextButton(
              onPressed: enabled ? cubit.restoreDefaultPlan : null,
              child: const Text('Restaurar 50/30/20'),
            ),
          ],
        ),
      ],
    );
  }
}

class _PlanTotal extends StatelessWidget {
  const _PlanTotal({
    required this.label,
    required this.hint,
    required this.cents,
  });

  final String label;
  final String hint;
  final int cents;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = textTheme.bodySmall?.copyWith(
      color: context.palette.textSecondary,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.accentSurface,
        borderRadius: BorderRadius.circular(SpendlySpacing.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SpendlySpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: secondary),
            const SizedBox(height: SpendlySpacing.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatBrl(cents),
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: SpendlySpacing.xs),
            Text(hint, style: secondary),
          ],
        ),
      ),
    );
  }
}

class _GroupUsage extends StatelessWidget {
  const _GroupUsage({required this.group});

  final GroupIndicator group;

  static String _name(GroupIndicatorBudgetGroupEnum group) => switch (group) {
    GroupIndicatorBudgetGroupEnum.NEEDS => 'Necessidades',
    GroupIndicatorBudgetGroupEnum.WANTS => 'Desejos',
    _ => 'Poupança',
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final color = switch (group.status) {
      GroupIndicatorStatusEnum.EXCEEDED => palette.danger,
      GroupIndicatorStatusEnum.NEAR_LIMIT => palette.warning,
      _ => palette.primary,
    };
    final used = '${percentFieldText(group.usedBasisPoints)}% usado';
    final secondary = textTheme.bodySmall?.copyWith(
      color: palette.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
      child: Semantics(
        container: true,
        label:
            '${_name(group.budgetGroup)}, '
            '${percentFieldText(group.basisPoints)}%, $used',
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _name(group.budgetGroup),
                      style: textTheme.titleSmall,
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.accentSurface,
                      borderRadius: BorderRadius.circular(
                        SpendlySpacing.radiusPill,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SpendlySpacing.sm,
                        vertical: 2,
                      ),
                      child: Text(
                        '${percentFieldText(group.basisPoints)}%',
                        style: textTheme.labelMedium?.copyWith(
                          color: palette.onAccentSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SpendlySpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${formatBrl(group.usedCents)} de '
                      '${formatBrl(group.plannedCents)}',
                      style: secondary,
                    ),
                  ),
                  Text(used, style: secondary?.copyWith(color: color)),
                ],
              ),
              const SizedBox(height: SpendlySpacing.xs),
              ClipRRect(
                borderRadius: BorderRadius.circular(SpendlySpacing.radiusPill),
                child: LinearProgressIndicator(
                  value: (group.usedBasisPoints / 10000).clamp(0.0, 1.0),
                  minHeight: 7,
                  color: color,
                  backgroundColor: palette.accentSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IncomeSection extends StatelessWidget {
  const _IncomeSection({required this.state});

  final PlanningState state;

  Future<void> _openForm(BuildContext context, Income income) async {
    final cubit = context.read<PlanningCubit>();
    final saved = await IncomeFormPage.open(
      context,
      initialDate: income.date,
      income: income,
    );
    if (saved ?? false) {
      await cubit.load();
    }
  }

  Future<void> _confirmDelete(BuildContext context, Income income) async {
    final cubit = context.read<PlanningCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Excluir ${income.description}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Excluir receita'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await cubit.removeIncome(income.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !state.busy;
    return SpendlyCard(
      title: 'Receitas',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.incomes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.sm),
              child: Text(
                'Nenhuma receita em ${state.month.label}. '
                'Use o botão + para lançar uma.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.palette.textSecondary),
              ),
            ),
          for (final income in state.incomes)
            _IncomeRow(
              income: income,
              onTap: enabled ? () => _openForm(context, income) : null,
              onDelete: enabled ? () => _confirmDelete(context, income) : null,
            ),
        ],
      ),
    );
  }
}

class _IncomeRow extends StatelessWidget {
  const _IncomeRow({
    required this.income,
    required this.onTap,
    required this.onDelete,
  });

  final Income income;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Divider(height: 1, color: context.palette.border),
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.only(left: SpendlySpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: SpendlySpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(income.description, style: textTheme.titleSmall),
                        Text(
                          formatDate(income.date),
                          style: textTheme.bodySmall?.copyWith(
                            color: context.palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: SpendlySpacing.sm),
                Text(
                  formatBrl(income.amountCents),
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  tooltip: 'Excluir ${income.description}',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
