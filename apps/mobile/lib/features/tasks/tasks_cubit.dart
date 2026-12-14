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
    required this.month,
    this.status = TasksStatus.loading,
    this.expenses = const [],
    this.message,
  });

  final ReferenceMonth month;
  final TasksStatus status;
  final List<MonthlyExpense> expenses;
  final String? message;

  @override
  List<Object?> get props => [month, status, expenses, message];
}

class TasksCubit extends Cubit<TasksState> with SafeEmit<TasksState> {
  TasksCubit(this._repository, ReferenceMonth month)
    : super(TasksState(month: month)) {
    _changes = _repository.changes.listen((_) => load());
  }

  final ExpenseRepository _repository;
  late final StreamSubscription<void> _changes;

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }

  Future<void> load([ReferenceMonth? month]) async {
    final target = month ?? state.month;
    final kept = target == state.month ? state.expenses : <MonthlyExpense>[];
    safeEmit(TasksState(month: target, expenses: kept));
    try {
      final expenses = await _repository.listMonth(target);
      if (state.month == target) {
        safeEmit(
          TasksState(
            month: target,
            status: TasksStatus.loaded,
            expenses: expenses,
          ),
        );
      }
    } on ApiFailure catch (failure) {
      if (state.month == target) {
        safeEmit(
          TasksState(
            month: target,
            status: TasksStatus.failed,
            expenses: kept,
            message: failure.message,
          ),
        );
      }
    }
  }
}
