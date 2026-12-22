import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/notification_import/bank.dart';
import '../../core/notification_import/notification_import_service.dart';
import '../../core/notification_import/purchase_draft.dart';

class NotificationImportState extends Equatable {
  const NotificationImportState({
    this.loaded = false,
    this.permitted = false,
    this.banks = const {},
    this.pending = const [],
    this.failed = false,
  });

  final bool loaded;
  final bool permitted;
  final Set<Bank> banks;
  final List<PurchaseDraft> pending;
  final bool failed;

  @override
  List<Object?> get props => [loaded, permitted, banks, pending, failed];
}

class NotificationImportCubit extends Cubit<NotificationImportState> {
  NotificationImportCubit(this._service)
    : super(const NotificationImportState());

  final NotificationImportService _service;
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
      if (!isClosed) {
        emit(
          NotificationImportState(
            loaded: true,
            permitted: permitted,
            banks: banks,
            pending: pending,
          ),
        );
      }
    } on Exception {
      if (!isClosed) {
        emit(const NotificationImportState(loaded: true, failed: true));
      }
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
