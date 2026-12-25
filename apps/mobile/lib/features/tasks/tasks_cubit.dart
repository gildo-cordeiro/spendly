import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

enum TasksStatus { loading, loaded, failed }

final class TasksState extends Equatable {
  const TasksState({
    required this.day,
    Date? today,
    this.status = TasksStatus.loading,
    this.expenses = const [],
    this.message,
    // ignore: prefer_initializing_formals, o campo é privado para o getter.
  }) : _today = today;

  final Date day;
  final Date? _today;
  final TasksStatus status;
  final List<MonthlyExpense> expenses;
  final String? message;

  Date get today => _today ?? day;

  bool get isToday => day == today;

  @override
  List<Object?> get props => [day, today, status, expenses, message];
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

  Date _shifted(Date day, int days) =>
      DateTime(day.year, day.month, day.day + days).toDate();

  Future<void> _load(Date day, Date today) async {
    final kept = day == state.day ? state.expenses : <MonthlyExpense>[];
    safeEmit(TasksState(day: day, today: today, expenses: kept));
    try {
      final expenses = await _repository.listDay(day);
      if (state.day == day) {
        safeEmit(
          TasksState(
            day: day,
            today: today,
            status: TasksStatus.loaded,
            expenses: expenses,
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
            message: failure.message,
          ),
        );
      }
    }
  }
}
