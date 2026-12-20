import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../expenses/category_picker.dart';
import '../expenses/expense_actions.dart';
import '../expenses/expense_labels.dart';
import 'tasks_cubit.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({this.now = DateTime.now, super.key});

  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          TasksCubit(context.read<ExpenseRepository>(), now)..load(),
      child: TasksView(now: now),
    );
  }
}

class TasksView extends StatefulWidget {
  const TasksView({required this.now, super.key});

  final DateTime Function() now;

  @override
  State<TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends State<TasksView> with ExpenseActions {
  late final AppLifecycleListener _lifecycle;
  Timer? _midnight;

  @override
  ReferenceMonth get actionsMonth => ReferenceMonth.fromDate(widget.now());

  @override
  DateTime actionsNow() => widget.now();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: context.read<TasksCubit>().refreshIfDayChanged,
    );
    _scheduleMidnightRefresh();
  }

  void _scheduleMidnightRefresh() {
    final now = widget.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(
      tomorrow.difference(now) + const Duration(seconds: 1),
      () {
        context.read<TasksCubit>().refreshIfDayChanged();
        _scheduleMidnightRefresh();
      },
    );
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TasksCubit>().state;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: openExpenseForm,
        icon: const Icon(Icons.add),
        label: const Text('Nova despesa'),
      ),
      body: RefreshIndicator(
        onRefresh: context.read<TasksCubit>().load,
        child: AnimatedSwitcher(
          duration: SpendlyMotion.medium,
          switchInCurve: SpendlyMotion.curve,
          child: KeyedSubtree(
            key: ValueKey(state.expenses.isEmpty ? state.status : 'list'),
            child: _buildBody(state),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(TasksState state) {
    final expenses = state.expenses;
    if (expenses.isEmpty) {
      return CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: switch (state.status) {
              TasksStatus.loading => const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Carregando despesas',
                ),
              ),
              TasksStatus.failed => _LoadError(
                message: state.message ?? 'Não foi possível carregar.',
                onRetry: context.read<TasksCubit>().load,
              ),
              TasksStatus.loaded => EmptyState(
                icon: Icons.receipt_long_outlined,
                message:
                    'Nenhuma despesa para hoje, ${formatDate(state.day)}. '
                    'Toque em Nova despesa para registrar.',
              ),
            },
          ),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        SpendlySpacing.lg,
        SpendlySpacing.xxl * 3,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
          child: Text(
            'Hoje, ${formatDate(state.day)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (state.status == TasksStatus.loading)
          const Padding(
            padding: EdgeInsets.only(bottom: SpendlySpacing.md),
            child: LinearProgressIndicator(
              semanticsLabel: 'Atualizando despesas',
            ),
          ),
        if (state.status == TasksStatus.failed && state.message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: SpendlySpacing.md),
            child: FormAlert(state.message!),
          ),
        for (final item in expenses)
          Padding(
            padding: const EdgeInsets.only(bottom: SpendlySpacing.sm),
            child: ExpenseTile(
              item: item,
              note: item.installment.dueDate == state.day
                  ? null
                  : 'Registrada hoje · vence '
                        '${formatDate(item.installment.dueDate)}',
              onTap: () => openExpenseDetails(item.expense),
            ),
          ),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        EmptyState(icon: Icons.cloud_off_outlined, message: message),
        SpendlyButton.secondary(
          label: 'Tentar de novo',
          icon: Icons.refresh,
          onPressed: onRetry,
        ),
      ],
    );
  }
}

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    required this.item,
    required this.onTap,
    this.note,
    super.key,
  });

  final MonthlyExpense item;
  final VoidCallback onTap;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final expense = item.expense;
    final installment = item.installment;
    final secondary = textTheme.bodySmall?.copyWith(
      color: context.palette.textSecondary,
    );
    final scope = expense.scope.name;
    return SpendlyCard(
      onTap: onTap,
      padding: const EdgeInsets.all(SpendlySpacing.md),
      child: Row(
        children: [
          CategoryAvatar(category: expense.category, size: 40),
          const SizedBox(width: SpendlySpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                Text(
                  [
                    expense.category.name,
                    paymentMethodLabels[expense.paymentMethod.name] ??
                        expense.paymentMethod.name,
                    formatDate(expense.date),
                  ].join(' · '),
                  style: secondary,
                ),
                if (expense.installmentCount > 1)
                  Text(
                    'Parcela ${installment.number} de '
                    '${expense.installmentCount} · total '
                    '${formatBrl(expense.amountCents)}',
                    style: secondary,
                  ),
                if (note case final note?) Text(note, style: secondary),
              ],
            ),
          ),
          const SizedBox(width: SpendlySpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatBrl(installment.amountCents),
                style: textTheme.titleMedium,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    scopeIcon(scope),
                    size: 16,
                    color: context.palette.textSecondary,
                  ),
                  const SizedBox(width: SpendlySpacing.xs),
                  Text(scopeLabels[scope] ?? scope, style: secondary),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
