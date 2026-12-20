import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

enum RecurringStatus { loading, loaded, failed }

final class RecurringState extends Equatable {
  const RecurringState({
    this.status = RecurringStatus.loading,
    this.items,
    this.message,
  });

  final RecurringStatus status;
  final List<RecurringExpense>? items;
  final String? message;

  @override
  List<Object?> get props => [status, items, message];
}

class RecurringCubit extends Cubit<RecurringState>
    with SafeEmit<RecurringState> {
  RecurringCubit(this._repository) : super(const RecurringState()) {
    _changes = _repository.changes.listen((_) => load());
  }

  final ExpenseRepository _repository;
  late final StreamSubscription<void> _changes;
  var _request = 0;

  Future<void> load() async {
    final request = ++_request;
    final kept = state.items;
    safeEmit(RecurringState(items: kept));
    try {
      final items = await _repository.listRecurringExpenses(
        includeInactive: true,
      );
      if (request == _request) {
        safeEmit(RecurringState(status: RecurringStatus.loaded, items: items));
      }
    } on ApiFailure catch (failure) {
      if (request == _request) {
        safeEmit(
          RecurringState(
            status: RecurringStatus.failed,
            items: kept,
            message: failure.message,
          ),
        );
      }
    }
  }

  Future<String?> setActive(
    RecurringExpense item, {
    required bool active,
  }) async {
    try {
      await _repository.setRecurringExpenseActive(item.id, active: active);
      return null;
    } on ApiFailure catch (failure) {
      return failure.message;
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
