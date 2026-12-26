import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

enum TasksStatus { loading, loaded, failed }

final class TasksState extends Equatable {
  const TasksState({
    required this.day,
    Date? today,
    this.status = TasksStatus.loading,
    this.expenses = const [],
    this.incomes = const [],
    this.invoices = const [],
    this.message,
    // ignore: prefer_initializing_formals, o campo é privado para o getter.
  }) : _today = today;

  final Date day;
  final Date? _today;
  final TasksStatus status;
  final List<MonthlyExpense> expenses;
  final List<Income> incomes;
  final List<CardInvoiceSummary> invoices;
  final String? message;

  Date get today => _today ?? day;

  bool get isToday => day == today;

  /// Faturas que vencem no dia e têm compras nele, uma linha por cartão.
  List<DayInvoice> get dayInvoices => [
    for (final invoice in invoices)
      if (_purchasesOf(invoice) case final purchases when purchases.isNotEmpty)
        DayInvoice(
          summary: invoice,
          card: purchases.first.expense.card!,
          purchases: purchases,
        ),
  ];

  /// Despesas que não entram em nenhuma fatura do dia.
  List<MonthlyExpense> get looseExpenses {
    final grouped = {for (final invoice in dayInvoices) ...invoice.purchases};
    return [
      for (final item in expenses)
        if (!grouped.contains(item)) item,
    ];
  }

  int get entryCount =>
      incomes.length + dayInvoices.length + looseExpenses.length;

  List<MonthlyExpense> _purchasesOf(CardInvoiceSummary invoice) => [
    for (final item in expenses)
      if (item.expense.card?.id == invoice.cardId &&
          item.installment.dueDate == day)
        item,
  ];

  @override
  List<Object?> get props => [
    day,
    today,
    status,
    expenses,
    incomes,
    invoices,
    message,
  ];
}

final class DayInvoice extends Equatable {
  const DayInvoice({
    required this.summary,
    required this.card,
    required this.purchases,
  });

  final CardInvoiceSummary summary;
  final Card card;
  final List<MonthlyExpense> purchases;

  bool get paid => summary.paid;

  @override
  List<Object?> get props => [summary, card, purchases];
}

/// Tarefas de um dia, aberto sempre em hoje: a API devolve as parcelas que
/// vencem no dia e as despesas compradas nele, mesmo que o cadastro tenha sido
/// em outro dia.
class TasksCubit extends Cubit<TasksState> with SafeEmit<TasksState> {
  TasksCubit(this._repository, this._now)
    : super(TasksState(day: _now().toDate())) {
    _changes = _repository.changes.listen((_) => load());
  }

  final ExpenseRepository _repository;
  final DateTime Function() _now;
  late final StreamSubscription<void> _changes;

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }

  Future<void> previousDay() => _show(_shifted(state.day, -1));

  Future<void> nextDay() => _show(_shifted(state.day, 1));

  Future<void> goToToday() => _show(_now().toDate());

  Future<void> refreshIfDayChanged() async {
    final today = _now().toDate();
    if (today == state.today) return;
    final followedToday = state.isToday;
    await _load(followedToday ? today : state.day, today);
  }

  Future<void> load() => _load(state.day, _now().toDate());

  Future<void> _show(Date day) => _load(day, _now().toDate());

  /// A receita pertence a um mês de referência que pode diferir do mês da data,
  /// então olha o mês do dia e os vizinhos e filtra pela data.
  Future<List<Income>> _incomesOf(Date day) async {
    final month = ReferenceMonth.fromDate(day.toDateTime());
    try {
      final lists = await Future.wait([
        _repository.listIncomes(month.previous),
        _repository.listIncomes(month),
        _repository.listIncomes(month.next),
      ]);
      final byId = {
        for (final income in lists.expand((list) => list))
          if (income.date == day) income.id: income,
      };
      return byId.values.toList();
    } on ApiFailure {
      return const [];
    }
  }

  Future<List<CardInvoiceSummary>> _invoicesOf(Date day) async {
    try {
      final invoices = await _repository.listCardInvoices();
      return [
        for (final invoice in invoices)
          if (invoice.dueDate == day) invoice,
      ];
    } on ApiFailure {
      return const [];
    }
  }

  Future<String> setInvoicePaid(
    DayInvoice invoice, {
    required bool paid,
  }) async {
    final month = ReferenceMonth.parse(invoice.summary.month);
    try {
      await _repository.setCardInvoicePaid(invoice.card.id, month, paid: paid);
      final label = '${month.label} do cartão ${invoice.card.name}';
      return paid
          ? 'Fatura de $label marcada como paga.'
          : 'Pagamento da fatura de $label desfeito.';
    } on ApiFailure catch (failure) {
      return failure.message;
    }
  }

  Date _shifted(Date day, int days) =>
      DateTime(day.year, day.month, day.day + days).toDate();

  Future<void> _load(Date day, Date today) async {
    final kept = day == state.day ? state.expenses : <MonthlyExpense>[];
    final keptIncomes = day == state.day ? state.incomes : <Income>[];
    final keptInvoices = day == state.day
        ? state.invoices
        : <CardInvoiceSummary>[];
    safeEmit(
      TasksState(
        day: day,
        today: today,
        expenses: kept,
        incomes: keptIncomes,
        invoices: keptInvoices,
      ),
    );
    try {
      final expenses = await _repository.listDay(day);
      final incomes = await _incomesOf(day);
      final invoices = await _invoicesOf(day);
      if (state.day == day) {
        safeEmit(
          TasksState(
            day: day,
            today: today,
            status: TasksStatus.loaded,
            expenses: expenses,
            incomes: incomes,
            invoices: invoices,
          ),
        );
      }
    } on ApiFailure catch (failure) {
      if (state.day == day) {
        safeEmit(
          TasksState(
            day: day,
            today: today,
            status: TasksStatus.failed,
            expenses: kept,
            incomes: keptIncomes,
            invoices: keptInvoices,
            message: failure.message,
          ),
        );
      }
    }
  }
}
