import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

enum CardInvoiceStatus { loading, loaded, failed }

enum PurchaseSort {
  registered('Data de lançamento', 'Mais recentes primeiro', 'Lançamento'),
  purchase('Data da compra', 'Mais recentes primeiro', 'Compra'),
  highest('Maior valor', null, 'Maior valor'),
  lowest('Menor valor', null, 'Menor valor'),
  name('Nome (A a Z)', null, 'Nome');

  const PurchaseSort(this.title, this.subtitle, this.shortLabel);

  final String title;
  final String? subtitle;
  final String shortLabel;
}

/// Ordena só a exibição; a ordem que a API devolve desempata os critérios.
List<CardInvoicePurchase> sortPurchases(
  Iterable<CardInvoicePurchase> purchases,
  PurchaseSort sort,
) {
  final indexed = purchases.toList().asMap().entries.toList();
  int byApiOrder(
    MapEntry<int, CardInvoicePurchase> a,
    MapEntry<int, CardInvoicePurchase> b,
  ) => a.key.compareTo(b.key);
  int compare(
    MapEntry<int, CardInvoicePurchase> a,
    MapEntry<int, CardInvoicePurchase> b,
  ) {
    final left = a.value;
    final right = b.value;
    final result = switch (sort) {
      PurchaseSort.registered => right.registeredAt.compareTo(
        left.registeredAt,
      ),
      PurchaseSort.purchase => right.date.compareTo(left.date),
      PurchaseSort.highest => right.amountCents.compareTo(left.amountCents),
      PurchaseSort.lowest => left.amountCents.compareTo(right.amountCents),
      PurchaseSort.name => left.description.toLowerCase().compareTo(
        right.description.toLowerCase(),
      ),
    };
    return result != 0 ? result : byApiOrder(a, b);
  }

  indexed.sort(compare);
  return [for (final entry in indexed) entry.value];
}

final class CardInvoiceState extends Equatable {
  const CardInvoiceState({
    this.status = CardInvoiceStatus.loading,
    this.cards = const [],
    this.cardId,
    this.month,
    this.invoice,
    this.sort = PurchaseSort.registered,
    this.message,
  });

  final CardInvoiceStatus status;
  final List<Card> cards;
  final String? cardId;
  final ReferenceMonth? month;
  final CardInvoiceDetail? invoice;
  final PurchaseSort sort;
  final String? message;

  List<Card> get active => [
    for (final card in cards)
      if (!card.archived) card,
  ];

  Card? get card {
    for (final card in cards) {
      if (card.id == cardId) {
        return card;
      }
    }
    return null;
  }

  CardInvoiceState copyWith({
    CardInvoiceStatus? status,
    List<Card>? cards,
    String? cardId,
    ReferenceMonth? month,
    CardInvoiceDetail? invoice,
    bool clearInvoice = false,
    PurchaseSort? sort,
    String? message,
  }) => CardInvoiceState(
    status: status ?? this.status,
    cards: cards ?? this.cards,
    cardId: cardId ?? this.cardId,
    month: month ?? this.month,
    invoice: clearInvoice ? null : invoice ?? this.invoice,
    sort: sort ?? this.sort,
    message: message,
  );

  @override
  List<Object?> get props => [
    status,
    cards,
    cardId,
    month,
    invoice,
    sort,
    message,
  ];
}

class CardInvoiceCubit extends Cubit<CardInvoiceState>
    with SafeEmit<CardInvoiceState> {
  CardInvoiceCubit(
    this._repository, {
    required String cardId,
    ReferenceMonth? month,
  }) : _initialMonth = month,
       super(CardInvoiceState(cardId: cardId, month: month)) {
    _changes = _repository.changes.listen((_) => _reload());
  }

  final ExpenseRepository _repository;
  final ReferenceMonth? _initialMonth;
  late final StreamSubscription<void> _changes;
  var _request = 0;

  Future<void> load() async {
    final request = ++_request;
    try {
      final cards = await _repository.listCards(includeArchived: true);
      final month = state.month ?? await _defaultMonth(state.cardId!);
      final invoice = await _repository.getCardInvoice(state.cardId!, month);
      if (request == _request) {
        safeEmit(
          state.copyWith(
            status: CardInvoiceStatus.loaded,
            cards: cards,
            month: month,
            invoice: invoice,
          ),
        );
      }
    } on ApiFailure catch (failure) {
      if (request == _request) {
        safeEmit(
          state.copyWith(
            status: CardInvoiceStatus.failed,
            message: failure.message,
          ),
        );
      }
    }
  }

  Future<ReferenceMonth> _defaultMonth(String cardId) async {
    if (_initialMonth != null) {
      return _initialMonth;
    }
    try {
      final invoices = await _repository.listCardInvoices();
      for (final invoice in invoices) {
        if (invoice.cardId == cardId && !invoice.paid) {
          return ReferenceMonth.parse(invoice.month);
        }
      }
    } on ApiFailure {
      // sem a lista de faturas, abre no mês corrente
    }
    return ReferenceMonth.fromDate(DateTime.now());
  }

  Future<void> _reload() async {
    if (state.status == CardInvoiceStatus.loaded) {
      await load();
    }
  }

  void _open({String? cardId, ReferenceMonth? month}) {
    safeEmit(
      state.copyWith(
        status: CardInvoiceStatus.loading,
        cardId: cardId,
        month: month,
        clearInvoice: true,
      ),
    );
    unawaited(load());
  }

  void setSort(PurchaseSort sort) => safeEmit(state.copyWith(sort: sort));

  void previousMonth() => _open(month: state.month?.previous);

  void nextMonth() => _open(month: state.month?.next);

  void selectCard(Card card) {
    if (card.id != state.cardId) {
      _open(cardId: card.id);
    }
  }

  Future<String> setPaid({required bool paid}) async {
    final card = state.card;
    final month = state.month;
    if (card == null || month == null) {
      return 'Fatura indisponível.';
    }
    try {
      await _repository.setCardInvoicePaid(card.id, month, paid: paid);
      return paid
          ? 'Fatura de ${month.label} do cartão ${card.name} marcada como paga.'
          : 'Pagamento da fatura de ${month.label} do cartão ${card.name} '
                'desfeito.';
    } on ApiFailure catch (failure) {
      return failure.message;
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

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
