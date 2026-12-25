import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../../core/shared_account/shared_account_repository.dart';
import '../auth/safe_emit.dart';

final class ProfileState extends Equatable {
  const ProfileState({
    this.account,
    this.coupleSelected = false,
    this.loaded = false,
    this.message,
  });

  final SharedAccount? account;
  final bool coupleSelected;
  final bool loaded;
  final String? message;

  bool get coupleActive => coupleSelected && account != null;

  @override
  List<Object?> get props => [account, coupleSelected, loaded, message];
}

class ProfileCubit extends Cubit<ProfileState> with SafeEmit<ProfileState> {
  ProfileCubit(this._accounts, this._expenses) : super(const ProfileState());

  final SharedAccountRepository _accounts;
  final ExpenseRepository _expenses;

  Future<void> load({bool? selectCouple}) async {
    try {
      final account = await _accounts.account();
      final couple = (selectCouple ?? state.coupleSelected) && account != null;
      _expenses.coupleAvailable = account != null;
      _expenses.coupleMembers = [
        for (final member in account?.members ?? const <SharedAccountMember>[])
          (id: member.userId, name: member.name),
      ];
      _expenses.useProfile(couple ? 'COUPLE' : 'PERSONAL');
      safeEmit(
        ProfileState(
          account: account,
          coupleSelected: selectCouple ?? state.coupleSelected,
          loaded: true,
        ),
      );
    } on ApiFailure catch (failure) {
      safeEmit(
        ProfileState(
          account: state.account,
          coupleSelected: state.coupleSelected,
          loaded: true,
          message: failure.message,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _expenses.useProfile('PERSONAL');
    return super.close();
  }

  void select({required bool couple}) {
    if (couple == state.coupleSelected) {
      return;
    }
    _expenses.useProfile(
      couple && state.account != null ? 'COUPLE' : 'PERSONAL',
    );
    safeEmit(
      ProfileState(
        account: state.account,
        coupleSelected: couple,
        loaded: state.loaded,
      ),
    );
  }
}
