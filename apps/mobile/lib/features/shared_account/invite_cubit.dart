import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_failure.dart';
import '../../core/shared_account/shared_account_repository.dart';
import '../auth/safe_emit.dart';
import '../auth/submission_state.dart';

class InviteCubit extends Cubit<SubmissionState>
    with SafeEmit<SubmissionState> {
  InviteCubit(this._repository) : super(const SubmissionState());

  final SharedAccountRepository _repository;

  Future<void> submit(String email) async {
    if (state.submitting) {
      return;
    }
    safeEmit(const SubmissionState.submitting());
    try {
      await _repository.invite(email);
      safeEmit(const SubmissionState.succeeded());
    } on ApiFailure catch (failure) {
      safeEmit(SubmissionState.failedWith(failure, fields: const {'email'}));
    }
  }
}
