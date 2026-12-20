import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/shared_account/shared_account_repository.dart';
import '../auth/safe_emit.dart';

final class SharedAccountState extends Equatable {
  const SharedAccountState({
    this.account,
    this.pending = const [],
    this.loaded = false,
    this.busy = false,
    this.message,
  });

  final SharedAccount? account;
  final List<SharedAccountInvitation> pending;
  final bool loaded;
  final bool busy;
  final String? message;

  @override
  List<Object?> get props => [account, pending, loaded, busy, message];
}

class SharedAccountCubit extends Cubit<SharedAccountState>
    with SafeEmit<SharedAccountState> {
  SharedAccountCubit(this._repository) : super(const SharedAccountState());

  final SharedAccountRepository _repository;

  Future<void> load() async {
    try {
      final account = await _repository.account();
      final invitations = account == null
          ? <SharedAccountInvitation>[]
          : await _repository.invitations();
      safeEmit(
        SharedAccountState(
          account: account,
          pending: [
            for (final invitation in invitations)
              if (invitation.status ==
                  SharedAccountInvitationStatusEnum.PENDING)
                invitation,
          ],
          loaded: true,
        ),
      );
    } on ApiFailure catch (failure) {
      safeEmit(
        SharedAccountState(
          account: state.account,
          pending: state.pending,
          loaded: true,
          message: failure.message,
        ),
      );
    }
  }

  Future<void> resend(SharedAccountInvitation invitation) =>
      _run(() => _repository.invite(invitation.email), reload: true);

  Future<void> cancel(SharedAccountInvitation invitation) =>
      _run(() => _repository.cancelInvitation(invitation.id), reload: true);

  /// Devolve `true` quando saiu da conta.
  Future<bool> leave() async {
    return _run(_repository.leave, reload: false);
  }

  Future<bool> _run(
    Future<void> Function() action, {
    required bool reload,
  }) async {
    if (state.busy) {
      return false;
    }
    safeEmit(
      SharedAccountState(
        account: state.account,
        pending: state.pending,
        loaded: true,
        busy: true,
      ),
    );
    try {
      await action();
      if (reload) {
        await load();
      } else {
        safeEmit(const SharedAccountState(loaded: true));
      }
      return true;
    } on ApiFailure catch (failure) {
      safeEmit(
        SharedAccountState(
          account: state.account,
          pending: state.pending,
          loaded: true,
          message: failure.message,
        ),
      );
      return false;
    }
  }
}
