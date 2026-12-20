import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/shared_account/shared_account_repository.dart';
import '../auth/reset_token.dart';
import '../auth/safe_emit.dart';

enum AcceptStep { enterToken, review, accepted, declined }

final class AcceptInvitationState extends Equatable {
  const AcceptInvitationState({
    this.step = AcceptStep.enterToken,
    this.token,
    this.preview,
    this.busy = false,
    this.message,
  });

  final AcceptStep step;
  final String? token;
  final InvitationPreview? preview;
  final bool busy;
  final String? message;

  @override
  List<Object?> get props => [step, token, preview, busy, message];
}

class AcceptInvitationCubit extends Cubit<AcceptInvitationState>
    with SafeEmit<AcceptInvitationState> {
  AcceptInvitationCubit(this._repository)
    : super(const AcceptInvitationState());

  final SharedAccountRepository _repository;

  Future<void> inspect(String input) async {
    if (state.busy) {
      return;
    }
    final token = extractResetToken(input);
    safeEmit(const AcceptInvitationState(busy: true));
    try {
      final preview = await _repository.inspectInvitation(token);
      safeEmit(
        AcceptInvitationState(
          step: AcceptStep.review,
          token: token,
          preview: preview,
        ),
      );
    } on ApiFailure catch (failure) {
      safeEmit(AcceptInvitationState(message: failure.message));
    }
  }

  Future<void> accept() =>
      _finish(_repository.acceptInvitation, AcceptStep.accepted);

  Future<void> decline() =>
      _finish(_repository.declineInvitation, AcceptStep.declined);

  Future<void> _finish(
    Future<Object?> Function(String token) action,
    AcceptStep result,
  ) async {
    final token = state.token;
    if (state.busy || token == null) {
      return;
    }
    safeEmit(
      AcceptInvitationState(
        step: AcceptStep.review,
        token: token,
        preview: state.preview,
        busy: true,
      ),
    );
    try {
      await action(token);
      safeEmit(AcceptInvitationState(step: result));
    } on ApiFailure catch (failure) {
      safeEmit(
        AcceptInvitationState(
          step: AcceptStep.review,
          token: token,
          preview: state.preview,
          message: failure.message,
        ),
      );
    }
  }
}
