import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_lock/app_lock_settings.dart';
import '../../core/app_lock/app_lock_store.dart';
import '../../core/app_lock/device_authenticator.dart';
import '../../core/app_lock/screen_protection.dart';

class AppLockState extends Equatable {
  const AppLockState({
    this.settings = const AppLockSettings(),
    this.locked = false,
    this.busy = false,
    this.message,
  });

  final AppLockSettings settings;
  final bool locked;
  final bool busy;
  final String? message;

  AppLockState copyWith({
    AppLockSettings? settings,
    bool? locked,
    bool? busy,
    String? Function()? message,
  }) => AppLockState(
    settings: settings ?? this.settings,
    locked: locked ?? this.locked,
    busy: busy ?? this.busy,
    message: message == null ? this.message : message(),
  );

  @override
  List<Object?> get props => [settings, locked, busy, message];
}

class AppLockCubit extends Cubit<AppLockState> {
  AppLockCubit({
    required this._store,
    required this._authenticator,
    required this._screenProtection,
    AppLockSettings initial = const AppLockSettings(),
    this._clock = DateTime.now,
  }) : super(AppLockState(settings: initial, locked: initial.enabled)) {
    if (initial.enabled) _screenProtection.setSecure(secure: true);
  }

  final AppLockStore _store;
  final DeviceAuthenticator _authenticator;
  final ScreenProtection _screenProtection;
  final DateTime Function() _clock;
  DateTime? _leftAt;

  static const _unlockReason = 'Confirme que é você para abrir o Spendly';
  static const _enableReason = 'Confirme que é você para ligar a trava';
  static const _disableReason = 'Confirme que é você para desligar a trava';

  Future<void> unlock() async {
    if (!state.locked || state.busy) return;
    emit(state.copyWith(busy: true, message: () => null));
    final ok = await _authenticator.authenticate(_unlockReason);
    emit(
      state.copyWith(
        busy: false,
        locked: !ok,
        message: () => ok ? null : 'Não foi possível confirmar. Tente de novo.',
      ),
    );
  }

  Future<void> enable() async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, message: () => null));
    if (!await _authenticator.isSupported()) {
      emit(
        state.copyWith(
          busy: false,
          message: () =>
              'Ative um bloqueio de tela (PIN, padrão, digital ou rosto) '
              'nas configurações do celular para usar a trava.',
        ),
      );
      return;
    }
    if (!await _authenticator.authenticate(_enableReason)) {
      emit(
        state.copyWith(
          busy: false,
          message: () => 'A trava não foi ligada: a confirmação falhou.',
        ),
      );
      return;
    }
    await _save(const AppLockSettings(enabled: true), busy: false);
    await _screenProtection.setSecure(secure: true);
  }

  Future<void> disable() async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, message: () => null));
    if (!await _authenticator.authenticate(_disableReason)) {
      emit(
        state.copyWith(
          busy: false,
          message: () => 'A trava continua ligada: a confirmação falhou.',
        ),
      );
      return;
    }
    await _save(const AppLockSettings(), busy: false);
    await _screenProtection.setSecure(secure: false);
  }

  /// Convite único, depois do login, para quem ainda não ligou a trava e tem
  /// bloqueio de tela. Marca como mostrado antes de devolver, então não repete.
  Future<bool> shouldInvite() async {
    if (state.settings.enabled) return false;
    try {
      if (await _store.invitationShown()) return false;
      if (!await _authenticator.isSupported()) return false;
      await _store.markInvitationShown();
      return true;
    } on Exception {
      return false;
    }
  }

  void sessionEnded() {
    if (state.locked) emit(state.copyWith(locked: false));
  }

  void appLeft() {
    _leftAt = _clock();
  }

  void appReturned() {
    final leftAt = _leftAt;
    _leftAt = null;
    if (leftAt == null || !state.settings.enabled || state.busy) return;
    final away = _clock().difference(leftAt);
    if (away >= AppLockSettings.lockTimeout) {
      emit(state.copyWith(locked: true));
    }
  }

  Future<void> _save(AppLockSettings settings, {bool? busy}) async {
    emit(state.copyWith(settings: settings, busy: busy));
    try {
      await _store.write(settings);
    } on Exception {
      return;
    }
  }
}
