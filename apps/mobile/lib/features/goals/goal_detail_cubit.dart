import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

final class GoalDetailState extends Equatable {
  const GoalDetailState({
    this.detail,
    this.loading = true,
    this.busy = false,
    this.message,
    this.notice,
  });

  final GoalDetail? detail;
  final bool loading;
  final bool busy;
  final String? message;
  final String? notice;

  @override
  List<Object?> get props => [detail, loading, busy, message, notice];
}

class GoalDetailCubit extends Cubit<GoalDetailState>
    with SafeEmit<GoalDetailState> {
  GoalDetailCubit(this._repository, this.goalId)
    : super(const GoalDetailState());

  final ExpenseRepository _repository;
  final String goalId;
  var _request = 0;

  Future<void> load() async {
    final request = ++_request;
    final kept = state.detail;
    safeEmit(GoalDetailState(detail: kept));
    try {
      final detail = await _repository.getGoal(goalId);
      if (request == _request) {
        safeEmit(GoalDetailState(detail: detail, loading: false));
      }
    } on ApiFailure catch (failure) {
      if (request == _request) {
        safeEmit(
          GoalDetailState(
            detail: kept,
            loading: false,
            message: failure.message,
          ),
        );
      }
    }
  }

  Future<bool> contribute(int amountCents, Date date) => _run(
    () => _repository.contributeToGoal(
      goalId,
      ContributionRequest(
        (b) => b
          ..amountCents = amountCents
          ..date = date,
      ),
    ),
    'Valor guardado. O saldo do mês foi reduzido.',
  );

  Future<bool> withdraw(int amountCents, Date date, String? note) => _run(
    () => _repository.withdrawFromGoal(
      goalId,
      WithdrawalRequest(
        (b) => b
          ..amountCents = amountCents
          ..date = date
          ..note = note,
      ),
    ),
    'Valor retirado. O saldo do mês aumentou.',
  );

  Future<bool> adjustYield(int balanceCents, Date date) => _run(
    () => _repository.adjustGoalYield(
      goalId,
      YieldAdjustmentRequest(
        (b) => b
          ..balanceCents = balanceCents
          ..date = date,
      ),
    ),
    'Reserva ajustada ao saldo do banco.',
  );

  Future<bool> setCdiPercent(Goal goal, int percent) => _run(
    () => _repository.updateGoal(
      goalId,
      GoalRequest(
        (b) => b
          ..name = goal.name
          ..targetCents = goal.targetCents
          ..deadline = goal.deadline
          ..reserveTargetMonths = goal.reserveTargetMonths
          ..cdiPercent = percent,
      ),
    ),
    'Percentual do CDI salvo.',
  );

  Future<bool> markAsYield(String contributionId) => _run(
    () => _repository.setGoalContributionKind(
      goalId,
      contributionId,
      ContributionKindRequest(
        (b) => b..kind = ContributionKindRequestKindEnum.YIELD,
      ),
    ),
    'Movimentação marcada como rendimento.',
  );

  Future<bool> removeContribution(String contributionId) => _run(
    () => _repository.removeGoalContribution(goalId, contributionId),
    'Movimentação removida.',
  );

  Future<bool> setArchived({required bool archived}) => _run(
    () => _repository.setGoalArchived(goalId, archived: archived),
    archived ? 'Meta arquivada.' : 'Meta reativada.',
  );

  Future<bool> _run(Future<GoalDetail> Function() action, String notice) async {
    if (state.busy) return false;
    final kept = state.detail;
    _request++;
    safeEmit(GoalDetailState(detail: kept, loading: false, busy: true));
    try {
      final detail = await action();
      safeEmit(GoalDetailState(detail: detail, loading: false, notice: notice));
      return true;
    } on ApiFailure catch (failure) {
      safeEmit(
        GoalDetailState(detail: kept, loading: false, message: failure.message),
      );
      return false;
    }
  }
}
