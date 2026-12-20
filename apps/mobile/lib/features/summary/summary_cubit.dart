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
    this.status = SummaryStatus.loading,
    this.summary,
    this.plan,
    this.message,
  });

  final ReferenceMonth month;
  final SummaryStatus status;
  final MonthlySummary? summary;

  /// Planejamento 50/30/20 do mês; nulo se não foi definido ou não pôde ser carregado.
  final MonthlyPlan? plan;
  final String? message;

  @override
  List<Object?> get props => [month, status, summary, plan, message];
}

class SummaryCubit extends Cubit<SummaryState> with SafeEmit<SummaryState> {
  SummaryCubit(this._repository, ReferenceMonth month)
    : super(SummaryState(month: month)) {
    _changes = _repository.changes.listen((_) => load());
  }

  final ExpenseRepository _repository;
  late final StreamSubscription<void> _changes;
  var _request = 0;

  Future<void> load([ReferenceMonth? month]) => _reload(month ?? state.month);

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }

  Future<void> _reload(ReferenceMonth month) async {
    final request = ++_request;
    final sameView = month == state.month;
    final kept = sameView ? state.summary : null;
    final keptPlan = sameView ? state.plan : null;
    safeEmit(SummaryState(month: month, summary: kept, plan: keptPlan));
    try {
      final summary = await _repository.monthlySummary(month);
      final plan = await _planOrNull(month);
      if (request == _request) {
        safeEmit(
          SummaryState(
            month: month,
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
