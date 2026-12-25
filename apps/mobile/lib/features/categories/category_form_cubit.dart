import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';
import '../auth/submission_state.dart';

final class CategoryFormState extends Equatable {
  const CategoryFormState({
    this.submission = const SubmissionState(),
    this.inUse = false,
  });

  final SubmissionState submission;

  /// A exclusão foi recusada porque a categoria tem despesas: é preciso arquivar ou mover.
  final bool inUse;

  @override
  List<Object?> get props => [submission, inUse];
}

class CategoryFormCubit extends Cubit<CategoryFormState>
    with SafeEmit<CategoryFormState> {
  CategoryFormCubit(this._repository, {this.categoryId})
    : super(const CategoryFormState());

  static const fields = {
    'name',
    'color',
    'icon',
    'budgetGroup',
    'monthlyLimitCents',
  };

  final ExpenseRepository _repository;
  final String? categoryId;

  Future<void> save(CategoryRequest request) {
    final id = categoryId;
    return _run(
      () => id == null
          ? _repository.createCategory(request)
          : _repository.updateCategory(id, request),
      'Categoria salva.',
    );
  }

  Future<void> setArchived({required bool archived}) => _run(
    () => _repository.setCategoryArchived(categoryId!, archived: archived),
    archived ? 'Categoria arquivada.' : 'Categoria reativada.',
  );

  Future<void> delete({String? moveExpensesTo}) => _run(
    () =>
        _repository.deleteCategory(categoryId!, moveExpensesTo: moveExpensesTo),
    moveExpensesTo == null
        ? 'Categoria excluída.'
        : 'Despesas movidas e categoria excluída.',
  );

  void dismissInUse() => safeEmit(const CategoryFormState());

  Future<void> _run(Future<Object?> Function() request, String done) async {
    if (state.submission.submitting) {
      return;
    }
    safeEmit(const CategoryFormState(submission: SubmissionState.submitting()));
    try {
      await request();
      safeEmit(CategoryFormState(submission: SubmissionState.succeeded(done)));
    } on ApiFailure catch (failure) {
      safeEmit(switch (failure) {
        RequestFailure(code: ErrorCode.CATEGORY_IN_USE) =>
          const CategoryFormState(inUse: true),
        RequestFailure(code: ErrorCode.CATEGORY_NAME_TAKEN, :final message) =>
          CategoryFormState(
            submission: SubmissionState(
              status: SubmissionStatus.failed,
              fieldErrors: {'name': message},
            ),
          ),
        _ => CategoryFormState(
          submission: SubmissionState.failedWith(failure, fields: fields),
        ),
      });
    }
  }
}
