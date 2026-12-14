import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_failure.dart';
import '../../core/auth/auth_repository.dart';
import 'safe_emit.dart';
import 'submission_state.dart';

class EmailVerificationCubit extends Cubit<SubmissionState>
    with SafeEmit<SubmissionState> {
  EmailVerificationCubit(this._repository) : super(const SubmissionState());

  static const stillPendingNotice =
      'Ainda não recebemos a confirmação. Abra o link que enviamos por e-mail.';

  final AuthRepository _repository;

  Future<void> resend(String email) => _run(() async {
    await _repository.resendVerificationEmail(email);
    return 'Enviamos um novo link para $email.';
  });

  /// Confere na API se o e-mail já foi confirmado; se foi, a sessão recebe o usuário novo.
  Future<void> check() => _run(() async {
    final user = await _repository.reloadAccount();
    return user.emailVerified ? null : stillPendingNotice;
  });

  Future<void> _run(Future<String?> Function() action) async {
    if (state.submitting) {
      return;
    }
    safeEmit(const SubmissionState.submitting());
    try {
      safeEmit(SubmissionState.succeeded(await action()));
    } on ApiFailure catch (failure) {
      safeEmit(SubmissionState.failedWith(failure));
    }
  }
}
