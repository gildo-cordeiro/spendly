import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../app/ui/ui.dart';
import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/format/date_format.dart';
import '../../core/format/money_format.dart';
import '../expenses/category_picker.dart';
import '../expenses/expense_actions.dart';
import '../expenses/expense_labels.dart';
import '../incomes/income_details_sheet.dart';
import '../incomes/income_form_page.dart';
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
  Date? get actionsInitialDate => context.read<TasksCubit>().state.day;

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

  Future<String?> _incomeCategoryName(Income income) async {
    final id = income.categoryId;
    if (id == null) {
      return null;
    }
    try {
      final categories = await context.read<ExpenseRepository>().listCategories(
        includeArchived: true,
        kind: CategoryKind.income,
      );
      return categories
          .where((category) => category.id == id)
          .firstOrNull
          ?.name;
    } on ApiFailure {
      return null;
    }
  }

  Future<void> _openIncome(Income income) async {
    final categoryName = _incomeCategoryName(income);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => FutureBuilder<String?>(
        future: categoryName,
        builder: (_, snapshot) => IncomeDetailsSheet(
          income: income,
          categoryName: snapshot.data,
          onEdit: () {
            Navigator.of(sheetContext).pop();
            _editIncome(income);
          },
          onDelete: () {
            Navigator.of(sheetContext).pop();
            _confirmDeleteIncome(income);
          },
        ),
      ),
    );
  }

  Future<void> _editIncome(Income income) async {
    final saved = await IncomeFormPage.open(
      context,
      initialDate: income.date,
      income: income,
    );
    if (saved == true && mounted) {
      showMessage('Receita salva.');
    }
  }

  Future<void> _confirmDeleteIncome(Income income) async {
    final repository = context.read<ExpenseRepository>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Excluir ${income.description}?'),
        content: income.recurring
            ? const Text(
                'Só esta receita será excluída. As dos outros meses '
                'continuam.',
              )
            : null,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: dialogContext.palette.danger,
            ),
            child: const Text('Excluir receita'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      await repository.deleteIncome(income.id);
      if (mounted) {
        showMessage('Receita excluída.');
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        showMessage(failure.message);
      }
    }
  }

  void _openInvoice(DayInvoice invoice, TasksState state) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => InvoiceSheet(
        invoice: invoice,
        day: state.day,
        onOpenPurchase: (expense) {
          Navigator.of(sheetContext).pop();
          openExpenseDetails(expense);
        },
        onPay: () {
          Navigator.of(sheetContext).pop();
          _confirmInvoicePaid(invoice);
        },
        onUndo: () {
          Navigator.of(sheetContext).pop();
          _setInvoicePaid(invoice, paid: false);
        },
      ),
    );
  }

  Future<void> _confirmInvoicePaid(DayInvoice invoice) async {
    final month = ReferenceMonth.parse(invoice.summary.month);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Marcar a fatura como paga?'),
        content: Text(
          'Fatura ${invoice.card.name} de ${month.label}, '
          '${formatBrl(invoice.summary.amountCents)}. '
          'As ${invoice.purchases.length} compras serão marcadas como pagas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Pagar fatura'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _setInvoicePaid(invoice, paid: true);
    }
  }

  Future<void> _setInvoicePaid(DayInvoice invoice, {required bool paid}) async {
    final cubit = context.read<TasksCubit>();
    final result = await cubit.setInvoicePaid(invoice, paid: paid);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(result.message),
          action: paid && result.ok
              ? SnackBarAction(
                  label: 'Desfazer',
                  onPressed: () => _setInvoicePaid(invoice, paid: false),
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TasksCubit>().state;
    final cubit = context.read<TasksCubit>();
    return Scaffold(
      floatingActionButton: AddEntryButton(
        onExpense: openExpenseForm,
        onIncome: openIncomeForm,
      ),
      body: Column(
        children: [
          _DayBar(
            state: state,
            onPrevious: cubit.previousDay,
            onNext: cubit.nextDay,
            onToday: cubit.goToToday,
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity > _swipeVelocity) cubit.previousDay();
                if (velocity < -_swipeVelocity) cubit.nextDay();
              },
              child: RefreshIndicator(
                onRefresh: cubit.load,
                child: AnimatedSwitcher(
                  duration: SpendlyMotion.medium,
                  switchInCurve: SpendlyMotion.curve,
                  child: KeyedSubtree(
                    key: ValueKey(
                      '${state.day}-'
                      '${state.expenses.isEmpty && state.incomes.isEmpty ? state.status : 'list'}',
                    ),
                    child: _buildBody(state),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(TasksState state) {
    final expenses = state.expenses;
    if (expenses.isEmpty && state.incomes.isEmpty) {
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
                message: state.isToday
                    ? 'Nenhuma despesa para hoje, ${formatDate(state.day)}. '
                          'Toque em Nova despesa para registrar.'
                    : 'Nenhuma despesa em ${formatDate(state.day)}.',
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
          child: Row(
            children: [
              const Spacer(),
              Text(
                state.entryCount == 1 ? '1 item' : '${state.entryCount} itens',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.palette.textSecondary),
              ),
            ],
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
        for (final income in state.incomes)
          Padding(
            padding: const EdgeInsets.only(bottom: SpendlySpacing.sm),
            child: IncomeTile(income: income, onTap: () => _openIncome(income)),
          ),
        for (final invoice in state.dayInvoices)
          Padding(
            padding: const EdgeInsets.only(bottom: SpendlySpacing.sm),
            child: InvoiceTile(
              invoice: invoice,
              onTap: () => _openInvoice(invoice, state),
            ),
          ),
        for (final item in state.looseExpenses)
          Padding(
            padding: const EdgeInsets.only(bottom: SpendlySpacing.sm),
            child: ExpenseTile(
              item: item,
              day: state.day,
              isToday: state.isToday,
              onTap: () => openExpenseDetails(item.expense),
            ),
          ),
      ],
    );
  }
}

const _swipeVelocity = 300;

const _weekdays = [
  'segunda-feira',
  'terça-feira',
  'quarta-feira',
  'quinta-feira',
  'sexta-feira',
  'sábado',
  'domingo',
];

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.state,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  final TasksState state;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  String get _title {
    final date = formatDate(state.day);
    final difference = DateTime(state.day.year, state.day.month, state.day.day)
        .difference(
          DateTime(state.today.year, state.today.month, state.today.day),
        )
        .inDays;
    return switch (difference) {
      0 => 'Hoje, $date',
      -1 => 'Ontem, $date',
      1 => 'Amanhã, $date',
      _ => date,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final weekday =
        _weekdays[DateTime(
              state.day.year,
              state.day.month,
              state.day.day,
            ).weekday -
            1];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SpendlySpacing.lg,
        SpendlySpacing.md,
        SpendlySpacing.lg,
        0,
      ),
      child: SpendlyCard(
        padding: const EdgeInsets.all(SpendlySpacing.xs),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Dia anterior',
              icon: const Icon(Icons.chevron_left),
              onPressed: onPrevious,
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_title, style: textTheme.titleMedium),
                  Text(
                    weekday,
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  if (!state.isToday)
                    TextButton(
                      onPressed: onToday,
                      child: const Text('Voltar para hoje'),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Próximo dia',
              icon: const Icon(Icons.chevron_right),
              onPressed: onNext,
            ),
          ],
        ),
      ),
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

class IncomeTile extends StatelessWidget {
  const IncomeTile({required this.income, required this.onTap, super.key});

  final Income income;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    return MergeSemantics(
      child: SpendlyCard(
        onTap: onTap,
        padding: const EdgeInsets.all(SpendlySpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: palette.success.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.add, color: palette.success),
            ),
            const SizedBox(width: SpendlySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    income.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  Text(
                    income.recurring ? 'Receita fixa' : 'Receita',
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SpendlySpacing.sm),
            Text(
              '+ ${formatBrl(income.amountCents)}',
              style: textTheme.titleMedium?.copyWith(color: palette.success),
            ),
          ],
        ),
      ),
    );
  }
}

class InvoiceTile extends StatelessWidget {
  const InvoiceTile({required this.invoice, required this.onTap, super.key});

  final DayInvoice invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final digits = invoice.card.lastDigits;
    final count = invoice.purchases.length;
    return MergeSemantics(
      child: SpendlyCard(
        onTap: onTap,
        padding: const EdgeInsets.all(SpendlySpacing.md),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: palette.accentSurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.credit_card, color: palette.onAccentSurface),
            ),
            const SizedBox(width: SpendlySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Fatura ${invoice.card.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: SpendlySpacing.sm),
                      Text(
                        formatBrl(invoice.summary.amountCents),
                        softWrap: false,
                        style: textTheme.titleMedium,
                      ),
                    ],
                  ),
                  Text(
                    [
                      if (digits != null) '•••• $digits',
                      count == 1 ? '1 compra' : '$count compras',
                    ].join(' · '),
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: SpendlySpacing.sm),
                    child: invoice.paid
                        ? _Badge(
                            label: 'Fatura paga',
                            background: palette.success.withValues(alpha: 0.16),
                            foreground: palette.success,
                          )
                        : _Badge(
                            label: 'Vence neste dia',
                            background: palette.warning.withValues(alpha: 0.16),
                            foreground: Color.lerp(
                              palette.warning,
                              palette.textPrimary,
                              0.4,
                            )!,
                          ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: palette.textSecondary),
          ],
        ),
      ),
    );
  }
}

class InvoiceSheet extends StatelessWidget {
  const InvoiceSheet({
    required this.invoice,
    required this.day,
    required this.onOpenPurchase,
    required this.onPay,
    required this.onUndo,
    super.key,
  });

  final DayInvoice invoice;
  final Date day;
  final ValueChanged<Expense> onOpenPurchase;
  final VoidCallback onPay;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    final month = ReferenceMonth.parse(invoice.summary.month);
    final count = invoice.purchases.length;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            SpendlySpacing.lg,
            0,
            SpendlySpacing.lg,
            SpendlySpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Fatura ${invoice.card.name}', style: textTheme.titleLarge),
              Text(
                '${month.label} · vence ${_shortDate(invoice.summary.dueDate)}'
                ' · ${count == 1 ? '1 compra' : '$count compras'}',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: SpendlySpacing.md),
              Row(
                children: [
                  Text(
                    invoice.paid ? 'Total pago' : 'Total em aberto',
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatBrl(invoice.summary.amountCents),
                    style: textTheme.headlineSmall,
                  ),
                ],
              ),
              const Divider(),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final item in invoice.purchases)
                      _PurchaseRow(
                        item: item,
                        onTap: () => onOpenPurchase(item.expense),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: SpendlySpacing.md),
              if (invoice.paid)
                SpendlyButton.secondary(
                  label: 'Desfazer pagamento',
                  onPressed: onUndo,
                )
              else
                SpendlyButton(label: 'Pagar fatura', onPressed: onPay),
            ],
          ),
        ),
      ),
    );
  }
}

class _PurchaseRow extends StatelessWidget {
  const _PurchaseRow({required this.item, required this.onTap});

  final MonthlyExpense item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final expense = item.expense;
    final installments = expense.installmentCount > 1;
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: SpendlySpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium,
                      ),
                      Text(
                        installments
                            ? 'Parcela ${item.installment.number}/'
                                  '${expense.installmentCount} · '
                                  'compra ${_shortDate(expense.date)}'
                            : 'Compra ${_shortDate(expense.date)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: context.palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: SpendlySpacing.sm),
                Text(
                  formatBrl(item.installment.amountCents),
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    required this.item,
    required this.day,
    required this.onTap,
    this.isToday = true,
    super.key,
  });

  final MonthlyExpense item;
  final Date day;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final expense = item.expense;
    final installment = item.installment;
    final secondary = textTheme.bodySmall?.copyWith(
      color: context.palette.textSecondary,
    );
    final installments = expense.installmentCount > 1;
    final subtitle = [
      expense.category.name,
      paymentMethodLabels[expense.paymentMethod.name] ??
          expense.paymentMethod.name,
      if (expense.date != day) 'compra ${_shortDate(expense.date)}',
    ].join(' · ');
    return MergeSemantics(
      child: SpendlyCard(
        onTap: onTap,
        padding: const EdgeInsets.all(SpendlySpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CategoryAvatar(category: expense.category, size: 40),
            const SizedBox(width: SpendlySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          expense.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: SpendlySpacing.sm),
                      Text(
                        formatBrl(installment.amountCents),
                        style: textTheme.titleMedium,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: secondary,
                        ),
                      ),
                      if (installments) ...[
                        const SizedBox(width: SpendlySpacing.sm),
                        Text(
                          'de ${formatBrl(expense.amountCents)}',
                          style: secondary,
                        ),
                      ],
                    ],
                  ),
                  _Badges(
                    installmentLabel: installments
                        ? 'Parcela ${installment.number}/'
                              '${expense.installmentCount}'
                        : null,
                    dueDate: installment.dueDate,
                    day: day,
                    boughtToday: expense.date == day,
                    isToday: isToday,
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

class _Badges extends StatelessWidget {
  const _Badges({
    required this.installmentLabel,
    required this.dueDate,
    required this.day,
    required this.boughtToday,
    required this.isToday,
  });

  final String? installmentLabel;
  final Date dueDate;
  final Date day;
  final bool boughtToday;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dueToday = dueDate == day;
    final dayLabel = isToday ? 'hoje' : 'neste dia';
    final situation = switch ((dueToday, boughtToday)) {
      (true, true) => null,
      (true, false) => _Badge(
        label: 'Vence $dayLabel',
        background: palette.warning.withValues(alpha: 0.16),
        foreground: Color.lerp(palette.warning, palette.textPrimary, 0.4)!,
      ),
      (false, _) => _Badge(
        label:
            'Comprada $dayLabel · vence '
            '${_shortDate(dueDate, relativeTo: day)}',
        background: palette.accentSurface,
        foreground: palette.onAccentSurface,
      ),
    };
    final installment = installmentLabel;
    if (situation == null && installment == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: SpendlySpacing.sm),
      child: Wrap(
        spacing: SpendlySpacing.xs + 2,
        runSpacing: SpendlySpacing.xs,
        children: [
          if (installment != null)
            _Badge(
              label: installment,
              foreground: palette.textSecondary,
              border: palette.border,
            ),
          ?situation,
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.foreground,
    this.background,
    this.border,
  });

  final String label;
  final Color foreground;
  final Color? background;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(SpendlySpacing.radiusPill),
        border: border == null ? null : Border.all(color: border!),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

String _shortDate(Date date, {Date? relativeTo}) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  final short = '${twoDigits(date.day)}/${twoDigits(date.month)}';
  if (relativeTo == null) return short;
  final reference = DateTime(relativeTo.year, relativeTo.month, relativeTo.day);
  final target = DateTime(date.year, date.month, date.day);
  final withinNextYear =
      !target.isBefore(reference) &&
      target.isBefore(
        DateTime(reference.year + 1, reference.month, reference.day),
      );
  return withinNextYear ? short : '$short/${date.year}';
}
