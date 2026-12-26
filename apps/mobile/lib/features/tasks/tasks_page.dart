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

  Future<void> _openIncome(Income income) async {
    final saved = await IncomeFormPage.open(
      context,
      initialDate: income.date,
      income: income,
    );
    if (saved == true && mounted) {
      showMessage('Receita salva.');
    }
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
                expenses.length == 1
                    ? '1 despesa'
                    : '${expenses.length} despesas',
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
        for (final item in expenses)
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
