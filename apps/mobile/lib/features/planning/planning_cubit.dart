import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

enum PlanningStatus { loading, loaded, failed }

final class PlanningState extends Equatable {
  const PlanningState({
    required this.month,
    this.status = PlanningStatus.loading,
    this.revision = 0,
    this.plan,
    this.budget,
    this.incomeTracking = false,
    this.incomes = const [],
    this.busy = false,
    this.message,
    this.error = false,
  });

  final ReferenceMonth month;
  final PlanningStatus status;

  /// Muda a cada carga concluída, para os formulários recomeçarem com os valores novos.
  final int revision;
  final MonthlyPlan? plan;
  final Budget? budget;
  final bool incomeTracking;
  final List<Income> incomes;
  final bool busy;
  final String? message;
  final bool error;

  PlanningState copyWith({
    PlanningStatus? status,
    int? revision,
    MonthlyPlan? plan,
    Budget? budget,
    bool? incomeTracking,
    List<Income>? incomes,
    bool? busy,
    String? message,
    bool error = false,
    bool clearPlan = false,
    bool clearBudget = false,
    bool clearMessage = false,
  }) {
    return PlanningState(
      month: month,
      status: status ?? this.status,
      revision: revision ?? this.revision,
      plan: clearPlan ? null : plan ?? this.plan,
      budget: clearBudget ? null : budget ?? this.budget,
      incomeTracking: incomeTracking ?? this.incomeTracking,
      incomes: incomes ?? this.incomes,
      busy: busy ?? this.busy,
      message: clearMessage ? null : message ?? this.message,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    month,
    status,
    revision,
    plan,
    budget,
    incomeTracking,
    incomes,
    busy,
    message,
    error,
  ];
}

class PlanningCubit extends Cubit<PlanningState> with SafeEmit<PlanningState> {
  PlanningCubit(this._repository, ReferenceMonth month)
    : super(PlanningState(month: month));

  final ExpenseRepository _repository;

  Future<void> load() async {
    safeEmit(
      state.copyWith(status: PlanningStatus.loading, clearMessage: true),
    );
    try {
      final month = state.month;
      final tracking = await _repository.incomeTrackingEnabled();
      final plan = await _repository.monthlyPlan(month);
      final budget = await _repository.budget(month);
      final incomes = tracking
          ? await _repository.listIncomes(month)
          : const <Income>[];
      safeEmit(
        PlanningState(
          month: month,
          status: PlanningStatus.loaded,
          revision: state.revision + 1,
          plan: plan,
          budget: budget,
          incomeTracking: tracking,
          incomes: incomes,
        ),
      );
    } on ApiFailure catch (failure) {
      safeEmit(
        state.copyWith(
          status: PlanningStatus.failed,
          message: failure.message,
          error: true,
        ),
      );
    }
  }

  Future<void> saveBudget(int amountCents) => _act(
    () => _repository.setBudget(state.month, amountCents),
    'Orçamento salvo.',
  );

  Future<void> repeatBudget() => _act(
    () => _repository.repeatPreviousBudget(state.month),
    'Orçamento repetido do mês anterior.',
  );

  Future<void> removeBudget() =>
      _act(() => _repository.deleteBudget(state.month), 'Orçamento removido.');

  Future<void> savePlan(PlanRequest request) => _act(
    () => _repository.setMonthlyPlan(state.month, request),
    'Planejamento salvo.',
  );

  Future<void> repeatPlan() => _act(
    () => _repository.repeatPreviousPlan(state.month),
    'Planejamento repetido do mês anterior.',
  );

  Future<void> removePlan() => _act(
    () => _repository.deleteMonthlyPlan(state.month),
    'Planejamento removido.',
  );

  Future<void> setIncomeTracking({required bool enabled}) => _act(
    () => _repository.setIncomeTracking(enabled: enabled),
    enabled
        ? 'Controle de receitas ligado.'
        : 'Controle de receitas desligado.',
  );

  Future<void> saveIncome(IncomeRequest request, {String? id}) => _act(
    () => id == null
        ? _repository.createIncome(request)
        : _repository.updateIncome(id, request),
    'Receita salva.',
  );

  Future<void> removeIncome(String id) =>
      _act(() => _repository.deleteIncome(id), 'Receita removida.');

  Future<void> _act(Future<Object?> Function() request, String done) async {
    if (state.busy) {
      return;
    }
    safeEmit(state.copyWith(busy: true, clearMessage: true));
    try {
      await request();
    } on ApiFailure catch (failure) {
      safeEmit(
        state.copyWith(busy: false, message: failure.message, error: true),
      );
      return;
    }
    await load();
    if (state.status == PlanningStatus.loaded) {
      safeEmit(state.copyWith(busy: false, message: done));
    } else {
      safeEmit(state.copyWith(busy: false, error: true));
    }
  }
}
