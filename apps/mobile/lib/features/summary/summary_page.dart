import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../expenses/expense_actions.dart';
import '../mascot/mood_card.dart';
import '../planning/planning_page.dart';
import 'commitments_card.dart';
import 'month_overview.dart';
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
      floatingActionButton: AddEntryButton(
        onExpense: openExpenseForm,
        onIncome: openIncomeForm,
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
              BudgetOverviewCard(
                summary: summary,
                onOpenPlanning: () =>
                    PlanningPage.open(context, month: widget.month),
              ),
              const SizedBox(height: SpendlySpacing.lg),
              IncomeExpenseRow(summary: summary),
              const SizedBox(height: SpendlySpacing.lg),
              AttentionCard(
                plan: state.plan,
                onOpenPlanning: () =>
                    PlanningPage.open(context, month: widget.month),
              ),
              MoodCard(month: state.month),
              CommitmentsSection(summary: summary),
            ],
          ],
        ),
      ),
    );
  }
}
