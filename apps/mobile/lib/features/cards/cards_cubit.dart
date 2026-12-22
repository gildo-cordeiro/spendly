import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

enum CardsStatus { loading, loaded, failed }

final class CardsState extends Equatable {
  const CardsState({
    this.status = CardsStatus.loading,
    this.cards,
    this.message,
  });

  final CardsStatus status;
  final List<Card>? cards;
  final String? message;

  List<Card> get active => [
    for (final card in cards ?? const <Card>[])
      if (!card.archived) card,
  ];

  List<Card> get archived => [
    for (final card in cards ?? const <Card>[])
      if (card.archived) card,
  ];

  @override
  List<Object?> get props => [status, cards, message];
}

class CardsCubit extends Cubit<CardsState> with SafeEmit<CardsState> {
  CardsCubit(this._repository) : super(const CardsState()) {
    _changes = _repository.changes.listen((_) => load());
  }

  final ExpenseRepository _repository;
  late final StreamSubscription<void> _changes;
  var _request = 0;

  Future<void> load() async {
    final request = ++_request;
    final kept = state.cards;
    safeEmit(CardsState(cards: kept));
    try {
      final cards = await _repository.listCards(includeArchived: true);
      if (request == _request) {
        safeEmit(CardsState(status: CardsStatus.loaded, cards: cards));
      }
    } on ApiFailure catch (failure) {
      if (request == _request) {
        safeEmit(
          CardsState(
            status: CardsStatus.failed,
            cards: kept,
            message: failure.message,
          ),
        );
      }
    }
  }

  Future<String?> setArchived(Card card, {required bool archived}) async {
    try {
      await _repository.setCardArchived(card.id, archived: archived);
      return archived
          ? 'Cartão arquivado. As compras dele continuam no histórico.'
          : 'Cartão reativado.';
    } on ApiFailure catch (failure) {
      return failure.message;
    }
  }

  Future<String> setInvoicePaid(
    Card card,
    ReferenceMonth month, {
    required bool paid,
  }) async {
    try {
      final invoice = await _repository.setCardInvoicePaid(
        card.id,
        month,
        paid: paid,
      );
      final label = '${month.label} do cartão ${card.name}';
      if (invoice.installmentCount == 0) {
        return paid
            ? 'Nada a marcar na fatura de $label: sem compras ou já paga.'
            : 'Nada a desfazer na fatura de $label.';
      }
      return paid
          ? 'Fatura de $label marcada como paga.'
          : 'Pagamento da fatura de $label desfeito.';
    } on ApiFailure catch (failure) {
      return failure.message;
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
