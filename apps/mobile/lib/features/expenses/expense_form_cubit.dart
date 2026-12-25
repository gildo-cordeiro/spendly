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
    this.cards,
    this.cardsFailed = false,
    this.categoriesError,
    this.submission = const SubmissionState(),
  });

  final List<Category>? categories;
  final List<Card>? cards;
  final bool cardsFailed;
  final String? categoriesError;
  final SubmissionState submission;

  ExpenseFormState copyWith({
    List<Category>? categories,
    List<Card>? cards,
    bool? cardsFailed,
    bool clearCards = false,
    String? categoriesError,
    SubmissionState? submission,
  }) => ExpenseFormState(
    categories: categories ?? this.categories,
    cards: clearCards ? null : (cards ?? this.cards),
    cardsFailed: cardsFailed ?? this.cardsFailed,
    categoriesError: categoriesError ?? this.categoriesError,
    submission: submission ?? this.submission,
  );

  @override
  List<Object?> get props => [
    categories,
    cards,
    cardsFailed,
    categoriesError,
    submission,
  ];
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
    'firstInstallmentNumber',
    'cardId',
    'note',
  };

  final ExpenseRepository _repository;
  final String? expenseId;

  Future<void> loadCategories() async {
    safeEmit(ExpenseFormState(submission: state.submission));
    try {
      final categories = await _repository.listCategories();
      safeEmit(state.copyWith(categories: categories));
      final cards = await _loadCards();
      safeEmit(state.copyWith(cards: cards, cardsFailed: cards == null));
    } on ApiFailure catch (failure) {
      safeEmit(state.copyWith(categoriesError: failure.message));
    }
  }

  Future<void> loadCards() async {
    safeEmit(state.copyWith(cardsFailed: false, clearCards: true));
    final cards = await _loadCards();
    safeEmit(state.copyWith(cards: cards, cardsFailed: cards == null));
  }

  Future<List<Card>?> _loadCards() async {
    try {
      return await _repository.listCards();
    } on ApiFailure {
      return null;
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
