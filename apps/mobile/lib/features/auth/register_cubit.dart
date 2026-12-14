import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/auth/auth_repository.dart';
import 'safe_emit.dart';
import 'submission_state.dart';

class RegisterCubit extends Cubit<SubmissionState>
    with SafeEmit<SubmissionState> {
  RegisterCubit(this._repository) : super(const SubmissionState());

  static const accountCreatedNotice =
      'Conta criada. Entre com seu e-mail e senha.';

  final AuthRepository _repository;

  /// Cria a conta e já entra; se o login falhar, a conta existe e o aviso pede para entrar.
  Future<void> submit({
    required String name,
    required String email,
    required String password,
  }) async {
    if (state.submitting) {
      return;
    }
    safeEmit(const SubmissionState.submitting());
    try {
      await _repository.register(name: name, email: email, password: password);
    } on ApiFailure catch (failure) {
      safeEmit(switch (failure) {
        RequestFailure(code: ErrorCode.EMAIL_ALREADY_REGISTERED) =>
          SubmissionState(
            status: SubmissionStatus.failed,
            fieldErrors: {'email': failure.message},
          ),
        _ => SubmissionState.failedWith(
          failure,
          fields: const {'name', 'email', 'password'},
        ),
      });
      return;
    }
    try {
      await _repository.signIn(email: email, password: password);
      safeEmit(const SubmissionState.succeeded());
    } on ApiFailure {
      safeEmit(const SubmissionState.succeeded(accountCreatedNotice));
    }
  }
}
