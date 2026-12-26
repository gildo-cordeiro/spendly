import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_failure.dart';
import '../../core/couple_alerts/couple_alert_preferences.dart';
import '../../core/couple_alerts/couple_alerts_repository.dart';
import '../../core/couple_alerts/couple_alerts_service.dart';
import '../../core/shared_account/shared_account_repository.dart';

class CoupleAlertsState extends Equatable {
  const CoupleAlertsState({
    this.preferences = const CoupleAlertPreferences(),
    this.loaded = false,
    this.permitted = false,
    this.hasCouple = true,
    this.message,
  });

  final CoupleAlertPreferences preferences;
  final bool loaded;
  final bool permitted;
  final bool hasCouple;
  final String? message;

  CoupleAlertsState copyWith({
    CoupleAlertPreferences? preferences,
    bool? loaded,
    bool? permitted,
    bool? hasCouple,
    String? message,
  }) {
    return CoupleAlertsState(
      preferences: preferences ?? this.preferences,
      loaded: loaded ?? this.loaded,
      permitted: permitted ?? this.permitted,
      hasCouple: hasCouple ?? this.hasCouple,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
    preferences,
    loaded,
    permitted,
    hasCouple,
    message,
  ];
}

class CoupleAlertsCubit extends Cubit<CoupleAlertsState> {
  CoupleAlertsCubit(this._repository, this._service, this._accounts)
    : super(const CoupleAlertsState());

  final CoupleAlertsRepository _repository;
  final CoupleAlertsService _service;
  final SharedAccountRepository _accounts;

  bool get available => _service.available;

  Future<void> load() async {
    try {
      final preferences = await _repository.load();
      final permitted = await _service.hasPermission();
      final account = await _accounts.account();
      emit(
        CoupleAlertsState(
          preferences: preferences,
          loaded: true,
          permitted: permitted,
          hasCouple: account != null,
        ),
      );
    } on ApiFailure catch (failure) {
      emit(state.copyWith(loaded: true, message: failure.message));
    } on Exception {
      emit(
        state.copyWith(
          loaded: true,
          message: 'Não foi possível carregar os avisos. Tente de novo.',
        ),
      );
    }
  }

  Future<void> allowNotifications() async {
    try {
      final permitted = await _service.enable();
      emit(
        state.copyWith(
          permitted: permitted,
          message: permitted
              ? null
              : 'A permissão de notificações está desligada. '
                    'Ative-a nas configurações do Android.',
        ),
      );
    } on ApiFailure catch (failure) {
      emit(state.copyWith(message: failure.message));
    } on Exception {
      emit(
        state.copyWith(
          permitted: false,
          message: 'Não foi possível ligar as notificações neste aparelho.',
        ),
      );
    }
  }

  Future<void> setEnabled(bool value) => _change(
    state.preferences.copyWith(enabled: value),
    askPermission: value && !state.permitted,
  );

  Future<void> setExpenses(bool value) =>
      _change(state.preferences.copyWith(expenses: value));

  Future<void> setIncomes(bool value) =>
      _change(state.preferences.copyWith(incomes: value));

  Future<void> setInvoices(bool value) =>
      _change(state.preferences.copyWith(invoices: value));

  Future<void> setShowAmount(bool value) =>
      _change(state.preferences.copyWith(showAmount: value));

  Future<void> setCategoryLimits(bool value) => _change(
    state.preferences.copyWith(categoryLimits: value),
    askPermission: value && !state.permitted,
  );

  Future<void> setReserveYield(bool value) => _change(
    state.preferences.copyWith(reserveYield: value),
    askPermission: value && !state.permitted,
  );

  Future<void> _change(
    CoupleAlertPreferences next, {
    bool askPermission = false,
  }) async {
    final previous = state.preferences;
    emit(state.copyWith(preferences: next));
    try {
      emit(state.copyWith(preferences: await _repository.save(next)));
      if (askPermission) await allowNotifications();
    } on ApiFailure catch (failure) {
      emit(state.copyWith(preferences: previous, message: failure.message));
    }
  }
}
