import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

enum SummaryStatus { loading, loaded, failed }

final class SummaryState extends Equatable {
  const SummaryState({
    required this.month,
    this.scope,
    this.status = SummaryStatus.loading,
    this.summary,
    this.plan,
    this.message,
  });

  final ReferenceMonth month;
  final String? scope;
  final SummaryStatus status;
  final MonthlySummary? summary;

  /// Planejamento 50/30/20 do mês; nulo se não foi definido ou não pôde ser carregado.
  final MonthlyPlan? plan;
  final String? message;

  @override
  List<Object?> get props => [month, scope, status, summary, plan, message];
}

class SummaryCubit extends Cubit<SummaryState> with SafeEmit<SummaryState> {
  SummaryCubit(this._repository, ReferenceMonth month)
    : super(SummaryState(month: month)) {
    _changes = _repository.changes.listen((_) => load());
  }

  final ExpenseRepository _repository;
  late final StreamSubscription<void> _changes;
  var _request = 0;

  Future<void> load([ReferenceMonth? month]) =>
      _reload(month ?? state.month, state.scope);

  Future<void> selectScope(String? scope) =>
      scope == state.scope ? Future.value() : _reload(state.month, scope);

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }

  Future<void> _reload(ReferenceMonth month, String? scope) async {
    final request = ++_request;
    final sameView = month == state.month && scope == state.scope;
    final kept = sameView ? state.summary : null;
    final keptPlan = sameView ? state.plan : null;
    safeEmit(
      SummaryState(month: month, scope: scope, summary: kept, plan: keptPlan),
    );
    try {
      final summary = await _repository.monthlySummary(month, scope: scope);
      final plan = await _planOrNull(month);
      if (request == _request) {
        safeEmit(
          SummaryState(
            month: month,
            scope: scope,
            status: SummaryStatus.loaded,
            summary: summary,
            plan: plan,
          ),
        );
      }
    } on ApiFailure catch (failure) {
      if (request == _request) {
        safeEmit(
          SummaryState(
            month: month,
            scope: scope,
            status: SummaryStatus.failed,
            summary: kept,
            plan: keptPlan,
            message: failure.message,
          ),
        );
      }
    }
  }

  Future<MonthlyPlan?> _planOrNull(ReferenceMonth month) async {
    try {
      return await _repository.monthlyPlan(month);
    } on ApiFailure {
      return null;
    }
  }
}
