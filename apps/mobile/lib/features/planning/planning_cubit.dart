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
    this.incomes = const [],
    this.forecast,
    this.busy = false,
    this.message,
    this.error = false,
  });

  final ReferenceMonth month;
  final PlanningStatus status;

  /// Muda a cada carga concluída, para os formulários recomeçarem com os valores novos.
  final int revision;
  final MonthlyPlan? plan;
  final List<Income> incomes;

  /// Previsão de fechamento do mês; nula se o resumo não pôde ser carregado.
  final MonthEndForecast? forecast;
  final bool busy;
  final String? message;
  final bool error;

  PlanningState copyWith({
    PlanningStatus? status,
    int? revision,
    MonthlyPlan? plan,
    List<Income>? incomes,
    MonthEndForecast? forecast,
    bool? busy,
    String? message,
    bool error = false,
    bool clearPlan = false,
    bool clearMessage = false,
  }) {
    return PlanningState(
      month: month,
      status: status ?? this.status,
      revision: revision ?? this.revision,
      plan: clearPlan ? null : plan ?? this.plan,
      incomes: incomes ?? this.incomes,
      forecast: forecast ?? this.forecast,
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
    incomes,
    forecast,
    busy,
    message,
    error,
  ];
}

class PlanningCubit extends Cubit<PlanningState> with SafeEmit<PlanningState> {
  PlanningCubit(
    this._repository,
    ReferenceMonth month, {
    bool watchChanges = false,
  }) : super(PlanningState(month: month)) {
    if (watchChanges) {
      _changes = _repository.changes.listen((_) {
        if (!state.busy) {
          load();
        }
      });
    }
  }

  final ExpenseRepository _repository;
  StreamSubscription<void>? _changes;

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }

  Future<void> load() async {
    safeEmit(
      state.copyWith(status: PlanningStatus.loading, clearMessage: true),
    );
    try {
      final month = state.month;
      final forecastRequest = _loadForecast(month);
      final plan = await _repository.monthlyPlan(month);
      final incomes = await _repository.listIncomes(month);
      final forecast = await forecastRequest;
      safeEmit(
        PlanningState(
          month: month,
          status: PlanningStatus.loaded,
          revision: state.revision + 1,
          plan: plan,
          incomes: incomes,
          forecast: forecast,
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

  Future<MonthEndForecast?> _loadForecast(ReferenceMonth month) async {
    try {
      return (await _repository.monthlySummary(month)).forecast;
    } on ApiFailure {
      return null;
    }
  }

  Future<void> savePlan(PlanRequest request) => _act(
    () => _repository.setMonthlyPlan(state.month, request),
    'Planejamento salvo.',
  );

  Future<void> repeatPlan() => _act(
    () => _repository.repeatPreviousPlan(state.month),
    'Planejamento repetido do mês anterior.',
  );

  Future<void> restoreDefaultPlan() => _act(
    () => _repository.setMonthlyPlan(state.month, PlanRequest()),
    'Percentuais voltaram para 50/30/20.',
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
