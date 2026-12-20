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

/// Tarefas do dia: as parcelas que vencem hoje e as despesas registradas hoje
/// (pelo fuso do aparelho). A API só lista por mês, então uma despesa registrada
/// hoje com data antiga só aparece se tiver parcela neste mês.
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
      final month = await _repository.listMonth(
        ReferenceMonth(day.year, day.month),
      );
      if (state.day == day) {
        safeEmit(
          TasksState(
            day: day,
            status: TasksStatus.loaded,
            expenses: [
              for (final item in month)
                if (item.installment.dueDate == day ||
                    item.expense.createdAt.toLocal().toDate() == day)
                  item,
            ],
          ),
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
