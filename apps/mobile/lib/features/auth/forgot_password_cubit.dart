import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_failure.dart';
import '../../core/auth/auth_repository.dart';
import 'safe_emit.dart';
import 'submission_state.dart';

class ForgotPasswordCubit extends Cubit<SubmissionState>
    with SafeEmit<SubmissionState> {
  ForgotPasswordCubit(this._repository) : super(const SubmissionState());

  static const requestedNotice =
      'Se houver uma conta com esse e-mail, enviamos um link para criar uma nova senha.';

  final AuthRepository _repository;

  Future<void> submit(String email) async {
    if (state.submitting) {
      return;
    }
    safeEmit(const SubmissionState.submitting());
    try {
      await _repository.requestPasswordReset(email);
      safeEmit(const SubmissionState.succeeded(requestedNotice));
    } on ApiFailure catch (failure) {
      safeEmit(SubmissionState.failedWith(failure, fields: const {'email'}));
    }
  }
}
