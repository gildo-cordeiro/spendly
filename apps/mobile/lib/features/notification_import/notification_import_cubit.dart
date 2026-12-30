import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/notification_import/bank.dart';
import '../../core/notification_import/notification_import_service.dart';
import '../../core/notification_import/purchase_draft.dart';
import '../../core/notification_import/repeated_fixed_expense.dart';

class NotificationImportState extends Equatable {
  const NotificationImportState({
    this.loaded = false,
    this.permitted = false,
    this.banks = const {},
    this.pending = const [],
    this.failed = false,
    this.repeated = const {},
  });

  final bool loaded;
  final bool permitted;
  final Set<Bank> banks;
  final List<PurchaseDraft> pending;
  final bool failed;
  final Map<String, RepeatedFixedExpense> repeated;

  @override
  List<Object?> get props => [
    loaded,
    permitted,
    banks,
    pending,
    failed,
    repeated,
  ];
}

class NotificationImportCubit extends Cubit<NotificationImportState> {
  NotificationImportCubit(this._service, this._expenses)
    : super(const NotificationImportState());

  final NotificationImportService _service;
  final ExpenseRepository _expenses;
  StreamSubscription<void>? _updates;

  Future<void> load() async {
    _updates ??= _service.updates.listen((_) => unawaited(_refresh()));
    await _refresh();
  }

  Future<void> _refresh() async {
    try {
      final permitted = await _service.hasPermission();
      final banks = await _service.banks();
      final pending = await _service.pending();
      final repeated = await _findRepeated(pending);
      if (!isClosed) {
        emit(
          NotificationImportState(
            loaded: true,
            permitted: permitted,
            banks: banks,
            pending: pending,
            repeated: repeated,
          ),
        );
      }
    } on Exception {
      if (!isClosed) {
        emit(const NotificationImportState(loaded: true, failed: true));
      }
    }
  }

  Future<Map<String, RepeatedFixedExpense>> _findRepeated(
    List<PurchaseDraft> drafts,
  ) async {
    final purchases = drafts.where((draft) => !draft.isIncome).toList();
    if (purchases.isEmpty) {
      return const {};
    }
    final months = <ReferenceMonth>{
      for (final draft in purchases) ...[
        ReferenceMonth.fromDate(draft.date.subtract(const Duration(days: 5))),
        ReferenceMonth.fromDate(draft.date.add(const Duration(days: 5))),
      ],
    };
    try {
      final candidates = [
        for (final month in months) ...await _expenses.listMonth(month),
      ];
      return {
        for (final draft in purchases)
          draft.id: ?findRepeatedFixedExpense(draft, candidates),
      };
    } on Exception {
      return const {};
    }
  }

  Future<void> requestPermission() async {
    await _service.requestPermission();
    await _service.start();
    await _refresh();
  }

  Future<void> toggleBank(Bank bank, {required bool enabled}) async {
    final banks = {...state.banks};
    if (enabled) {
      banks.add(bank);
    } else {
      banks.remove(bank);
    }
    await _service.setBanks(banks);
    await _refresh();
  }

  Future<void> dismiss(String id) => _service.dismiss(id);

  @override
  Future<void> close() async {
    await _updates?.cancel();
    return super.close();
  }
}
