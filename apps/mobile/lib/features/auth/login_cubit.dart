import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_failure.dart';
import '../../core/auth/auth_repository.dart';
import 'submission_state.dart';

class LoginCubit extends Cubit<SubmissionState> {
  LoginCubit(this._repository) : super(const SubmissionState());

  final AuthRepository _repository;

  Future<void> submit({required String email, required String password}) async {
    if (state.submitting) {
      return;
    }
    emit(const SubmissionState.submitting());
    try {
      await _repository.signIn(email: email, password: password);
      emit(const SubmissionState.succeeded());
    } on ApiFailure catch (failure) {
      emit(
        SubmissionState.failedWith(
          failure,
          fields: const {'email', 'password'},
        ),
      );
    }
  }
}
