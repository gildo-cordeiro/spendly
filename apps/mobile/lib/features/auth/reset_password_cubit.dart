import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_failure.dart';
import '../../core/auth/auth_repository.dart';
import 'reset_token.dart';
import 'safe_emit.dart';
import 'submission_state.dart';

class ResetPasswordCubit extends Cubit<SubmissionState>
    with SafeEmit<SubmissionState> {
  ResetPasswordCubit(this._repository) : super(const SubmissionState());

  static const resetNotice = 'Senha redefinida. Entre com a nova senha.';

  final AuthRepository _repository;

  Future<void> submit({
    required String linkOrCode,
    required String newPassword,
  }) async {
    if (state.submitting) {
      return;
    }
    safeEmit(const SubmissionState.submitting());
    try {
      await _repository.confirmPasswordReset(
        token: extractResetToken(linkOrCode),
        newPassword: newPassword,
      );
      safeEmit(const SubmissionState.succeeded(resetNotice));
    } on ApiFailure catch (failure) {
      safeEmit(
        SubmissionState.failedWith(
          failure,
          fields: const {'token', 'newPassword'},
        ),
      );
    }
  }
}
