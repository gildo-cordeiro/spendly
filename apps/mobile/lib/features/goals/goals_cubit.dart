import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

enum GoalsStatus { loading, loaded, failed }

final class GoalsState extends Equatable {
  const GoalsState({
    this.status = GoalsStatus.loading,
    this.goals,
    this.message,
  });

  final GoalsStatus status;
  final List<Goal>? goals;
  final String? message;

  List<Goal> get active => [
    for (final goal in goals ?? const <Goal>[])
      if (!goal.archived) goal,
  ];

  List<Goal> get archived => [
    for (final goal in goals ?? const <Goal>[])
      if (goal.archived) goal,
  ];

  @override
  List<Object?> get props => [status, goals, message];
}

class GoalsCubit extends Cubit<GoalsState> with SafeEmit<GoalsState> {
  GoalsCubit(this._repository) : super(const GoalsState()) {
    _changes = _repository.changes.listen((_) => load());
  }

  final ExpenseRepository _repository;
  late final StreamSubscription<void> _changes;
  var _request = 0;

  Future<void> load() async {
    final request = ++_request;
    final kept = state.goals;
    safeEmit(GoalsState(goals: kept));
    try {
      final goals = await _repository.listGoals(includeArchived: true);
      if (request == _request) {
        safeEmit(GoalsState(status: GoalsStatus.loaded, goals: goals));
      }
    } on ApiFailure catch (failure) {
      if (request == _request) {
        safeEmit(
          GoalsState(
            status: GoalsStatus.failed,
            goals: kept,
            message: failure.message,
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
