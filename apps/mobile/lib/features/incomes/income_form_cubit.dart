import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';
import '../auth/submission_state.dart';

final class IncomeFormState extends Equatable {
  const IncomeFormState({
    this.categories,
    this.categoriesError,
    this.submission = const SubmissionState(),
  });

  final List<Category>? categories;
  final String? categoriesError;
  final SubmissionState submission;

  IncomeFormState copyWith({
    List<Category>? categories,
    String? categoriesError,
    SubmissionState? submission,
  }) => IncomeFormState(
    categories: categories ?? this.categories,
    categoriesError: categoriesError ?? this.categoriesError,
    submission: submission ?? this.submission,
  );

  @override
  List<Object?> get props => [categories, categoriesError, submission];
}

class IncomeFormCubit extends Cubit<IncomeFormState>
    with SafeEmit<IncomeFormState> {
  IncomeFormCubit(this._repository, {this.incomeId})
    : super(const IncomeFormState());

  static const fields = {'description', 'amountCents', 'date', 'categoryId'};

  final ExpenseRepository _repository;
  final String? incomeId;

  Future<void> loadCategories() async {
    safeEmit(IncomeFormState(submission: state.submission));
    try {
      final categories = await _repository.listCategories(
        kind: CategoryKind.income,
      );
      safeEmit(state.copyWith(categories: categories));
    } on ApiFailure catch (failure) {
      safeEmit(state.copyWith(categoriesError: failure.message));
    }
  }

  Future<void> submit(IncomeRequest request) async {
    if (state.submission.submitting) {
      return;
    }
    safeEmit(state.copyWith(submission: const SubmissionState.submitting()));
    try {
      final id = incomeId;
      if (id == null) {
        await _repository.createIncome(request);
      } else {
        await _repository.updateIncome(id, request);
      }
      safeEmit(
        state.copyWith(
          submission: const SubmissionState.succeeded('Receita salva.'),
        ),
      );
    } on ApiFailure catch (failure) {
      safeEmit(
        state.copyWith(
          submission: SubmissionState.failedWith(failure, fields: fields),
        ),
      );
    }
  }
}
