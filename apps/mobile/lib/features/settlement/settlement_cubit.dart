import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/shared_account/shared_account_repository.dart';
import '../auth/safe_emit.dart';

enum SettlementStatus { loading, loaded, failed }

final class SettlementState extends Equatable {
  const SettlementState({
    required this.month,
    this.status = SettlementStatus.loading,
    this.settlement,
    this.busy = false,
    this.message,
    this.notice,
  });

  final ReferenceMonth month;
  final SettlementStatus status;
  final Settlement? settlement;
  final bool busy;
  final String? message;
  final String? notice;

  @override
  List<Object?> get props => [month, status, settlement, busy, message, notice];
}

class SettlementCubit extends Cubit<SettlementState>
    with SafeEmit<SettlementState> {
  SettlementCubit(this._repository, ReferenceMonth month)
    : super(SettlementState(month: month));

  final SharedAccountRepository _repository;
  var _request = 0;

  Future<void> load({ReferenceMonth? month}) async {
    final request = ++_request;
    final target = month ?? state.month;
    final kept = month == null ? state.settlement : null;
    safeEmit(SettlementState(month: target, settlement: kept));
    try {
      final settlement = await _repository.settlement(target);
      if (request == _request) {
        safeEmit(
          SettlementState(
            month: target,
            status: SettlementStatus.loaded,
            settlement: settlement,
          ),
        );
      }
    } on ApiFailure catch (failure) {
      if (request == _request) {
        safeEmit(
          SettlementState(
            month: target,
            status: SettlementStatus.failed,
            settlement: kept,
            message: failure.message,
          ),
        );
      }
    }
  }

  Future<bool> addPayment(SettlementPaymentRequest request) => _change(
    () => _repository.addSettlementPayment(request),
    'Acerto registrado.',
  );

  Future<bool> removePayment(String id) => _change(
    () => _repository.removeSettlementPayment(id),
    'Acerto removido.',
  );

  Future<bool> updateSettings(SettlementSettingsRequest request) => _change(
    () => _repository.updateSettlementSettings(request),
    'Configuração salva.',
  );

  Future<bool> _change(Future<void> Function() action, String notice) async {
    safeEmit(_copy(busy: true));
    try {
      await action();
    } on ApiFailure catch (failure) {
      safeEmit(_copy(message: failure.message));
      return false;
    }
    await load();
    if (state.status == SettlementStatus.loaded) {
      safeEmit(_copy(notice: notice));
    }
    return true;
  }

  SettlementState _copy({bool busy = false, String? message, String? notice}) =>
      SettlementState(
        month: state.month,
        status: state.status,
        settlement: state.settlement,
        busy: busy,
        message: message ?? (busy ? null : state.message),
        notice: notice,
      );
}
