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
              _BudgetSection(
                key: ValueKey('budget-${state.revision}'),
                state: state,
              ),
              const SizedBox(height: SpendlySpacing.lg),
              _PlanSection(
                key: ValueKey('plan-${state.revision}'),
                state: state,
              ),
              const SizedBox(height: SpendlySpacing.lg),
              _IncomeSection(state: state),
            ],
          ],
        ),
      ),
    );
  }
}

class _BudgetSection extends StatefulWidget {
  const _BudgetSection({required this.state, super.key});

  final PlanningState state;

  @override
  State<_BudgetSection> createState() => _BudgetSectionState();
}

class _BudgetSectionState extends State<_BudgetSection> {
  int? _cents;

  @override
  void initState() {
    super.initState();
    _cents = widget.state.budget?.amountCents;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PlanningCubit>();
    final enabled = !widget.state.busy;
    final cents = _cents;
    return SpendlyCard(
      title: 'Orçamento do mês',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MoneyField(
            label: 'Orçamento',
            initialCents: widget.state.budget?.amountCents,
            enabled: enabled,
            onChanged: (value) => setState(() => _cents = value),
          ),
          const SizedBox(height: SpendlySpacing.md),
          SpendlyButton(
            label: 'Salvar orçamento',
            onPressed: enabled && cents != null && cents > 0
                ? () => cubit.saveBudget(cents)
                : null,
          ),
          const SizedBox(height: SpendlySpacing.sm),
          Wrap(
            spacing: SpendlySpacing.sm,
            children: [
              TextButton(
                onPressed: enabled ? cubit.repeatBudget : null,
                child: const Text('Repetir do mês anterior'),
              ),
              if (widget.state.budget != null)
                TextButton(
                  onPressed: enabled ? cubit.removeBudget : null,
                  child: const Text('Remover'),
                ),
            ],
          ),
        ],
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
  int? _income;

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
    _income = widget.state.plan?.incomeCents;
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
    final income = _income;
    if (income == null || needs == null || wants == null || savings == null) {
      return;
    }
    context.read<PlanningCubit>().savePlan(
      PlanRequest(
        (b) => b
          ..incomeCents = income
          ..needsBasisPoints = needs
          ..wantsBasisPoints = wants
          ..savingsBasisPoints = savings,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PlanningCubit>();
    final enabled = !widget.state.busy;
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
    final income = _income;
    return SpendlyCard(
      title: 'Renda e método 50/30/20',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MoneyField(
            label: 'Renda do mês',
            initialCents: widget.state.plan?.incomeCents,
            enabled: enabled,
            onChanged: (value) => setState(() => _income = value),
          ),
          const SizedBox(height: SpendlySpacing.md),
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
            onPressed: enabled && income != null && income > 0 ? _save : null,
          ),
          const SizedBox(height: SpendlySpacing.sm),
          Wrap(
            spacing: SpendlySpacing.sm,
            children: [
              TextButton(
                onPressed: enabled ? cubit.repeatPlan : null,
                child: const Text('Repetir do mês anterior'),
              ),
              if (widget.state.plan != null)
                TextButton(
                  onPressed: enabled ? cubit.removePlan : null,
                  child: const Text('Remover'),
                ),
            ],
          ),
        ],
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
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(income.description),
              subtitle: Text(formatDate(income.date)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(formatBrl(income.amountCents)),
                  IconButton(
                    tooltip: 'Excluir ${income.description}',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: enabled
                        ? () => _confirmDelete(context, income)
                        : null,
                  ),
                ],
              ),
              onTap: enabled ? () => _openForm(context, income) : null,
            ),
        ],
      ),
    );
  }
}
