import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../expenses/expense_details_sheet.dart';
import '../expenses/expense_form_page.dart';
import '../expenses/expense_labels.dart';
import 'tasks_cubit.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({required this.month, this.now = DateTime.now, super.key});

  final ReferenceMonth month;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          TasksCubit(context.read<ExpenseRepository>(), month)..load(),
      child: TasksView(month: month, now: now),
    );
  }
}

class TasksView extends StatefulWidget {
  const TasksView({required this.month, required this.now, super.key});

  final ReferenceMonth month;
  final DateTime Function() now;

  @override
  State<TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends State<TasksView> {
  @override
  void didUpdateWidget(TasksView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.month != widget.month) {
      context.read<TasksCubit>().load(widget.month);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openForm([Expense? expense]) async {
    final cubit = context.read<TasksCubit>();
    final saved = await ExpenseFormPage.open(
      context,
      initialDate: defaultExpenseDate(widget.month, widget.now()),
      expense: expense,
    );
    if (saved != true || !mounted) {
      return;
    }
    _showMessage('Despesa salva.');
    await cubit.load();
  }

  Future<void> _confirmDelete(Expense expense) async {
    final cubit = context.read<TasksCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir despesa?'),
        content: Text(
          '"${expense.description}" e todas as parcelas serão excluídas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: SpendlyColors.danger),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final failure = await cubit.delete(expense);
    if (mounted) {
      _showMessage(failure?.message ?? 'Despesa excluída.');
    }
  }

  void _openDetails(Expense expense) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => ExpenseDetailsSheet(
        expense: expense,
        onEdit: () {
          Navigator.of(sheetContext).pop();
          _openForm(expense);
        },
        onDelete: () {
          Navigator.of(sheetContext).pop();
          _confirmDelete(expense);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TasksCubit>().state;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Nova despesa'),
      ),
      body: RefreshIndicator(
        onRefresh: context.read<TasksCubit>().load,
        child: _buildBody(state),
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
                    'Nenhuma despesa em ${state.month.label}. '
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
              onTap: () => _openDetails(item.expense),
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
  const ExpenseTile({required this.item, required this.onTap, super.key});

  final MonthlyExpense item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final expense = item.expense;
    final installment = item.installment;
    final secondary = textTheme.bodySmall?.copyWith(
      color: SpendlyColors.textSecondary,
    );
    final scope = expense.scope.name;
    return SpendlyCard(
      onTap: onTap,
      padding: const EdgeInsets.all(SpendlySpacing.md),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: SpendlyColors.secondaryLight,
            foregroundColor: SpendlyColors.primaryDark,
            child: Icon(categoryIcon(expense.category.icon), size: 20),
          ),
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
                    color: SpendlyColors.textSecondary,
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
