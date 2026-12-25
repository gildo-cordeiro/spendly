import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

enum InstallmentScheduleStatus { loading, loaded, failed }

enum ScheduleRange {
  sixMonths('6 meses', 6),
  twelveMonths('12 meses', 12),
  all('Tudo', null);

  const ScheduleRange(this.label, this.months);

  final String label;
  final int? months;
}

final class InstallmentScheduleState extends Equatable {
  const InstallmentScheduleState({
    this.status = InstallmentScheduleStatus.loading,
    this.range = ScheduleRange.twelveMonths,
    this.schedule,
    this.selectedMonth,
    this.message,
  });

  final InstallmentScheduleStatus status;
  final ScheduleRange range;
  final InstallmentSchedule? schedule;
  final String? selectedMonth;
  final String? message;

  ScheduleMonth? get selected {
    final months = schedule?.months;
    if (months == null || months.isEmpty) {
      return null;
    }
    return months.firstWhere(
      (month) => month.month == selectedMonth,
      orElse: () => months.first,
    );
  }

  @override
  List<Object?> get props => [status, range, schedule, selectedMonth, message];
}

class InstallmentScheduleCubit extends Cubit<InstallmentScheduleState>
    with SafeEmit<InstallmentScheduleState> {
  InstallmentScheduleCubit(this._repository)
    : super(const InstallmentScheduleState());

  final ExpenseRepository _repository;
  var _request = 0;

  Future<void> load({ScheduleRange? range}) async {
    final request = ++_request;
    final target = range ?? state.range;
    safeEmit(
      InstallmentScheduleState(
        range: target,
        schedule: state.schedule,
        selectedMonth: state.selectedMonth,
      ),
    );
    try {
      final schedule = await _repository.installmentSchedule(
        months: target.months,
      );
      if (request == _request) {
        safeEmit(
          InstallmentScheduleState(
            status: InstallmentScheduleStatus.loaded,
            range: target,
            schedule: schedule,
            selectedMonth: _firstEndingMonth(schedule),
          ),
        );
      }
    } on ApiFailure catch (failure) {
      if (request == _request) {
        safeEmit(
          InstallmentScheduleState(
            status: InstallmentScheduleStatus.failed,
            range: target,
            schedule: state.schedule,
            selectedMonth: state.selectedMonth,
            message: failure.message,
          ),
        );
      }
    }
  }

  void select(String month) => safeEmit(
    InstallmentScheduleState(
      status: state.status,
      range: state.range,
      schedule: state.schedule,
      selectedMonth: month,
    ),
  );

  String? _firstEndingMonth(InstallmentSchedule schedule) {
    for (final month in schedule.months) {
      if (month.endingCents > 0) {
        return month.month;
      }
    }
    return schedule.months.firstOrNull?.month;
  }
}
