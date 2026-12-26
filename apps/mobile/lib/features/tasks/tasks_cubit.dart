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
    this.message,
    // ignore: prefer_initializing_formals, o campo é privado para o getter.
  }) : _today = today;

  final Date day;
  final Date? _today;
  final TasksStatus status;
  final List<MonthlyExpense> expenses;
  final List<Income> incomes;
  final String? message;

  Date get today => _today ?? day;

  bool get isToday => day == today;

  @override
  List<Object?> get props => [day, today, status, expenses, incomes, message];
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

  Date _shifted(Date day, int days) =>
      DateTime(day.year, day.month, day.day + days).toDate();

  Future<void> _load(Date day, Date today) async {
    final kept = day == state.day ? state.expenses : <MonthlyExpense>[];
    final keptIncomes = day == state.day ? state.incomes : <Income>[];
    safeEmit(
      TasksState(day: day, today: today, expenses: kept, incomes: keptIncomes),
    );
    try {
      final expenses = await _repository.listDay(day);
      final incomes = await _incomesOf(day);
      if (state.day == day) {
        safeEmit(
          TasksState(
            day: day,
            today: today,
            status: TasksStatus.loaded,
            expenses: expenses,
            incomes: incomes,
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
            message: failure.message,
          ),
        );
      }
    }
  }
}
