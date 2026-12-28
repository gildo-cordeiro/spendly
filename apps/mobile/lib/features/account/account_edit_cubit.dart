import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_failure.dart';
import '../../core/auth/auth_repository.dart';
import '../auth/safe_emit.dart';
import '../auth/submission_state.dart';

class AccountEditCubit extends Cubit<SubmissionState>
    with SafeEmit<SubmissionState> {
  AccountEditCubit(this._repository) : super(const SubmissionState());

  static const nameSaved = 'Nome salvo.';
  static const passwordChanged = 'Senha trocada.';

  final AuthRepository _repository;

  Future<void> rename(String name) => _submit(
    () => _repository.updateName(name.trim()),
    nameSaved,
    const {'name'},
  );

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _submit(
    () => _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    ),
    passwordChanged,
    const {'currentPassword', 'newPassword'},
  );

  Future<void> _submit(
    Future<void> Function() action,
    String successMessage,
    Set<String> fields,
  ) async {
    if (state.submitting) {
      return;
    }
    safeEmit(const SubmissionState.submitting());
    try {
      await action();
      safeEmit(SubmissionState.succeeded(successMessage));
    } on ApiFailure catch (failure) {
      safeEmit(SubmissionState.failedWith(failure, fields: fields));
    }
  }
}
