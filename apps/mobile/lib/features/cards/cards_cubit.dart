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
    this.invoices = const [],
    this.message,
  });

  final CardsStatus status;
  final List<Card>? cards;
  final List<CardInvoiceSummary> invoices;
  final String? message;

  List<Card> get active => [
    for (final card in cards ?? const <Card>[])
      if (!card.archived) card,
  ];

  List<Card> get archived => [
    for (final card in cards ?? const <Card>[])
      if (card.archived) card,
  ];

  List<CardInvoiceSummary> invoicesOf(Card card, DateTime now) {
    final current = ReferenceMonth.fromDate(now);
    return [
      for (final invoice in invoices)
        if (invoice.cardId == card.id &&
            _isShown(ReferenceMonth.parse(invoice.month), invoice, current))
          invoice,
    ];
  }

  bool _isShown(
    ReferenceMonth month,
    CardInvoiceSummary invoice,
    ReferenceMonth current,
  ) {
    final comparison = month.compareTo(current);
    return comparison == 0 || (comparison < 0 && !invoice.paid);
  }

  @override
  List<Object?> get props => [status, cards, invoices, message];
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
    final keptInvoices = state.invoices;
    safeEmit(CardsState(cards: kept, invoices: keptInvoices));
    try {
      final cards = await _repository.listCards(includeArchived: true);
      final invoices = await _loadInvoices(keptInvoices);
      if (request == _request) {
        safeEmit(
          CardsState(
            status: CardsStatus.loaded,
            cards: cards,
            invoices: invoices,
          ),
        );
      }
    } on ApiFailure catch (failure) {
      if (request == _request) {
        safeEmit(
          CardsState(
            status: CardsStatus.failed,
            cards: kept,
            invoices: keptInvoices,
            message: failure.message,
          ),
        );
      }
    }
  }

  Future<List<CardInvoiceSummary>> _loadInvoices(
    List<CardInvoiceSummary> fallback,
  ) async {
    try {
      return await _repository.listCardInvoices();
    } on ApiFailure {
      return fallback;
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
    CardInvoiceSummary invoice, {
    required bool paid,
  }) async {
    try {
      await _repository.setCardInvoicePaid(
        card.id,
        ReferenceMonth.parse(invoice.month),
        paid: paid,
      );
      final label =
          '${ReferenceMonth.parse(invoice.month).label} do cartão ${card.name}';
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
