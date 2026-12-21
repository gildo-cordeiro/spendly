import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';
import '../auth/submission_state.dart';

class CardFormCubit extends Cubit<SubmissionState>
    with SafeEmit<SubmissionState> {
  CardFormCubit(this._repository, {this.cardId})
    : super(const SubmissionState());

  static const fields = {
    'name',
    'brand',
    'lastDigits',
    'color',
    'closingDay',
    'dueDay',
  };

  final ExpenseRepository _repository;
  final String? cardId;

  Future<void> save(CardRequest request) async {
    if (state.submitting) {
      return;
    }
    safeEmit(const SubmissionState.submitting());
    try {
      final id = cardId;
      if (id == null) {
        await _repository.createCard(request);
      } else {
        await _repository.updateCard(id, request);
      }
      safeEmit(const SubmissionState.succeeded('Cartão salvo.'));
    } on ApiFailure catch (failure) {
      safeEmit(switch (failure) {
        RequestFailure(code: ErrorCode.CARD_NAME_TAKEN, :final message) =>
          SubmissionState(
            status: SubmissionStatus.failed,
            fieldErrors: {'name': message},
          ),
        _ => SubmissionState.failedWith(failure, fields: fields),
      });
    }
  }
}
