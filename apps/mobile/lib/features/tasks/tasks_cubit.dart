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
    this.status = TasksStatus.loading,
    this.expenses = const [],
    this.message,
  });

  final Date day;
  final TasksStatus status;
  final List<MonthlyExpense> expenses;
  final String? message;

  @override
  List<Object?> get props => [day, status, expenses, message];
}

/// Tarefas do dia: a API devolve as parcelas que vencem hoje e as despesas
/// compradas hoje, mesmo que o cadastro tenha sido em outro dia.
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

  Future<void> refreshIfDayChanged() async {
    if (_now().toDate() != state.day) await load();
  }

  Future<void> load() async {
    final day = _now().toDate();
    final kept = day == state.day ? state.expenses : <MonthlyExpense>[];
    safeEmit(TasksState(day: day, expenses: kept));
    try {
      final expenses = await _repository.listDay(day);
      if (state.day == day) {
        safeEmit(
          TasksState(day: day, status: TasksStatus.loaded, expenses: expenses),
        );
      }
    } on ApiFailure catch (failure) {
      if (state.day == day) {
        safeEmit(
          TasksState(
            day: day,
            status: TasksStatus.failed,
            expenses: kept,
            message: failure.message,
          ),
        );
      }
    }
  }
}
