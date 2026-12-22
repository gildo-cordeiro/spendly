import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';
import '../auth/submission_state.dart';

final class ExpenseFormState extends Equatable {
  const ExpenseFormState({
    this.categories,
    this.cards = const [],
    this.categoriesError,
    this.submission = const SubmissionState(),
  });

  final List<Category>? categories;
  final List<Card> cards;
  final String? categoriesError;
  final SubmissionState submission;

  ExpenseFormState copyWith({
    List<Category>? categories,
    List<Card>? cards,
    String? categoriesError,
    SubmissionState? submission,
  }) => ExpenseFormState(
    categories: categories ?? this.categories,
    cards: cards ?? this.cards,
    categoriesError: categoriesError ?? this.categoriesError,
    submission: submission ?? this.submission,
  );

  @override
  List<Object?> get props => [categories, cards, categoriesError, submission];
}

class ExpenseFormCubit extends Cubit<ExpenseFormState>
    with SafeEmit<ExpenseFormState> {
  ExpenseFormCubit(this._repository, {this.expenseId})
    : super(const ExpenseFormState());

  static const fields = {
    'description',
    'amountCents',
    'categoryId',
    'paymentMethod',
    'date',
    'installmentCount',
    'cardId',
  };

  final ExpenseRepository _repository;
  final String? expenseId;

  Future<void> loadCategories() async {
    safeEmit(ExpenseFormState(submission: state.submission));
    try {
      final categories = await _repository.listCategories();
      safeEmit(state.copyWith(categories: categories));
      safeEmit(state.copyWith(cards: await _loadCards()));
    } on ApiFailure catch (failure) {
      safeEmit(state.copyWith(categoriesError: failure.message));
    }
  }

  Future<void> reloadCards() async {
    safeEmit(state.copyWith(cards: await _loadCards()));
  }

  Future<List<Card>> _loadCards() async {
    try {
      return await _repository.listCards();
    } on ApiFailure {
      return const [];
    }
  }

  Future<void> submit(ExpenseRequest request) async {
    if (state.submission.submitting) {
      return;
    }
    safeEmit(state.copyWith(submission: const SubmissionState.submitting()));
    try {
      final id = expenseId;
      if (id == null) {
        await _repository.create(request);
      } else {
        await _repository.update(id, request);
      }
      safeEmit(
        state.copyWith(
          submission: const SubmissionState.succeeded('Despesa salva.'),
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
