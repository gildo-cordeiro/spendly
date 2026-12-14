import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/auth/auth_repository.dart';
import 'safe_emit.dart';

sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

final class SessionRestoring extends SessionState {
  const SessionRestoring();
}

/// A sessão guardada não pôde ser conferida (sem rede ou API fora do ar).
final class SessionUnavailable extends SessionState {
  const SessionUnavailable(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class SignedOut extends SessionState {
  const SignedOut();
}

final class SignedIn extends SessionState {
  const SignedIn(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

class SessionCubit extends Cubit<SessionState> with SafeEmit<SessionState> {
  SessionCubit(this._repository) : super(const SessionRestoring()) {
    _subscription = _repository.userChanges.listen(
      (user) => safeEmit(user == null ? const SignedOut() : SignedIn(user)),
    );
  }

  final AuthRepository _repository;
  late final StreamSubscription<User?> _subscription;

  Future<void> restore() async {
    safeEmit(const SessionRestoring());
    try {
      await _repository.restore();
    } on ApiFailure catch (failure) {
      safeEmit(SessionUnavailable(failure.message));
    }
  }

  Future<void> signOut() => _repository.signOut();

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
