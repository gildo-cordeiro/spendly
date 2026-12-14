import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_failure.dart';
import '../../core/auth/auth_repository.dart';
import 'safe_emit.dart';
import 'submission_state.dart';

class LoginCubit extends Cubit<SubmissionState> with SafeEmit<SubmissionState> {
  LoginCubit(this._repository) : super(const SubmissionState());

  final AuthRepository _repository;

  Future<void> submit({required String email, required String password}) async {
    if (state.submitting) {
      return;
    }
    safeEmit(const SubmissionState.submitting());
    try {
      await _repository.signIn(email: email, password: password);
      safeEmit(const SubmissionState.succeeded());
    } on ApiFailure catch (failure) {
      safeEmit(
        SubmissionState.failedWith(
          failure,
          fields: const {'email', 'password'},
        ),
      );
    }
  }
}
