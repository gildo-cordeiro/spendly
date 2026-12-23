import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

enum PaymentStatusFilter { paid, pending }

final class SheetFilters extends Equatable {
  const SheetFilters({
    this.categoryId,
    this.paymentMethod,
    this.cardId,
    this.withoutCard = false,
    this.paymentStatus,
  });

  final String? categoryId;
  final String? paymentMethod;
  final String? cardId;
  final bool withoutCard;
  final PaymentStatusFilter? paymentStatus;

  bool get any =>
      categoryId != null ||
      paymentMethod != null ||
      cardId != null ||
      withoutCard ||
      paymentStatus != null;

  bool get narrowsSummary => any;

  bool get usesCardFilter => cardId != null || withoutCard;

  SheetFilters withCategory(String? value) => SheetFilters(
    categoryId: value,
    paymentMethod: paymentMethod,
    cardId: cardId,
    withoutCard: withoutCard,
    paymentStatus: paymentStatus,
  );

  SheetFilters withPaymentMethod(String? value) {
    final keepsCard = value == null || value == 'CREDIT';
    return SheetFilters(
      categoryId: categoryId,
      paymentMethod: value,
      cardId: keepsCard ? cardId : null,
      withoutCard: keepsCard && withoutCard,
      paymentStatus: paymentStatus,
    );
  }

  SheetFilters withCard({String? cardId, bool withoutCard = false}) =>
      SheetFilters(
        categoryId: categoryId,
        paymentMethod: paymentMethod,
        cardId: cardId,
        withoutCard: withoutCard,
        paymentStatus: paymentStatus,
      );

  SheetFilters withPaymentStatus(PaymentStatusFilter? value) => SheetFilters(
    categoryId: categoryId,
    paymentMethod: paymentMethod,
    cardId: cardId,
    withoutCard: withoutCard,
    paymentStatus: value,
  );

  @override
  List<Object?> get props => [
    categoryId,
    paymentMethod,
    cardId,
    withoutCard,
    paymentStatus,
  ];
}

enum SheetStatus { loading, loaded, failed }

final class MonthlySheetState extends Equatable {
  const MonthlySheetState({
    required this.month,
    this.filters = const SheetFilters(),
    this.status = SheetStatus.loading,
    this.expenses = const [],
    this.message,
    this.summary,
    this.summaryError,
    this.categories = const [],
    this.cards = const [],
    this.updating = const {},
  });

  final ReferenceMonth month;
  final SheetFilters filters;
  final SheetStatus status;
  final List<MonthlyExpense> expenses;
  final String? message;
  final MonthlySummary? summary;
  final String? summaryError;
  final List<Category> categories;
  final List<Card> cards;
  final Set<String> updating;

  List<MonthlyExpense> get visibleExpenses => switch (filters.paymentStatus) {
    null => expenses,
    PaymentStatusFilter.paid => [
      for (final item in expenses)
        if (item.installment.paid) item,
    ],
    PaymentStatusFilter.pending => [
      for (final item in expenses)
        if (!item.installment.paid) item,
    ],
  };

  MonthlySheetState copyWith({Set<String>? updating}) => MonthlySheetState(
    month: month,
    filters: filters,
    status: status,
    expenses: expenses,
    message: message,
    summary: summary,
    summaryError: summaryError,
    categories: categories,
    cards: cards,
    updating: updating ?? this.updating,
  );

  @override
  List<Object?> get props => [
    month,
    filters,
    status,
    expenses,
    message,
    summary,
    summaryError,
    categories,
    cards,
    updating,
  ];
}

String installmentKey(MonthlyExpense item) =>
    '${item.expense.id}#${item.installment.number}';

class MonthlySheetCubit extends Cubit<MonthlySheetState>
    with SafeEmit<MonthlySheetState> {
  MonthlySheetCubit(this._repository, ReferenceMonth month)
    : super(MonthlySheetState(month: month)) {
    _changes = _repository.changes.listen((_) => load());
  }

  final ExpenseRepository _repository;
  late final StreamSubscription<void> _changes;
  var _request = 0;

  Future<void> load([ReferenceMonth? month]) =>
      _reload(month: month ?? state.month, filters: state.filters);

  Future<void> applyFilters(SheetFilters filters) {
    if (filters.categoryId == state.filters.categoryId &&
        filters.paymentMethod == state.filters.paymentMethod &&
        filters.cardId == state.filters.cardId &&
        filters.withoutCard == state.filters.withoutCard) {
      safeEmit(
        MonthlySheetState(
          month: state.month,
          filters: filters,
          status: state.status,
          expenses: state.expenses,
          message: state.message,
          summary: state.summary,
          summaryError: state.summaryError,
          categories: state.categories,
          cards: state.cards,
          updating: state.updating,
        ),
      );
      return Future.value();
    }
    return _reload(month: state.month, filters: filters);
  }

  Future<ApiFailure?> togglePaid(MonthlyExpense item) async {
    final key = installmentKey(item);
    if (state.updating.contains(key)) {
      return null;
    }
    safeEmit(state.copyWith(updating: {...state.updating, key}));
    try {
      await _repository.setInstallmentPaid(
        item.expense.id,
        item.installment.number,
        paid: !item.installment.paid,
      );
      return null;
    } on ApiFailure catch (failure) {
      return failure;
    } finally {
      safeEmit(state.copyWith(updating: {...state.updating}..remove(key)));
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }

  Future<void> _reload({
    required ReferenceMonth month,
    required SheetFilters filters,
  }) async {
    final request = ++_request;
    final sameMonth = month == state.month;
    safeEmit(
      MonthlySheetState(
        month: month,
        filters: filters,
        expenses: sameMonth ? state.expenses : const [],
        summary: sameMonth ? state.summary : null,
        categories: state.categories,
        cards: state.cards,
        updating: state.updating,
      ),
    );
    final (expenses, summary, categories, cards) = await (
      _attempt(
        () => _repository.listMonth(
          month,
          categoryId: filters.categoryId,
          paymentMethod: filters.paymentMethod,
          cardId: filters.cardId,
          withoutCard: filters.withoutCard,
        ),
      ),
      _attempt(() => _repository.monthlySummary(month)),
      state.categories.isEmpty
          ? _attempt(_repository.listCategories)
          : Future.value((state.categories, null)),
      state.cards.isEmpty
          ? _attempt(_repository.listCards)
          : Future.value((state.cards, null)),
    ).wait;
    if (request != _request) {
      return;
    }
    safeEmit(
      MonthlySheetState(
        month: month,
        filters: filters.withPaymentStatus(state.filters.paymentStatus),
        status: expenses.$2 == null ? SheetStatus.loaded : SheetStatus.failed,
        expenses: expenses.$1 ?? state.expenses,
        message: expenses.$2?.message,
        summary: summary.$1 ?? state.summary,
        summaryError: summary.$2?.message,
        categories: categories.$1 ?? state.categories,
        cards: cards.$1 ?? state.cards,
        updating: state.updating,
      ),
    );
  }

  Future<(T?, ApiFailure?)> _attempt<T>(Future<T> Function() request) async {
    try {
      return (await request(), null);
    } on ApiFailure catch (failure) {
      return (null, failure);
    }
  }
}
