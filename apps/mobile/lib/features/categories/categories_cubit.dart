import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendly_api/spendly_api.dart';

import '../../core/api/api_failure.dart';
import '../../core/date/reference_month.dart';
import '../../core/expenses/expense_repository.dart';
import '../auth/safe_emit.dart';

enum CategoriesStatus { loading, loaded, failed }

final class CategoriesState extends Equatable {
  const CategoriesState({
    required this.month,
    this.status = CategoriesStatus.loading,
    this.categories,
    this.spentCents,
    this.message,
  });

  final ReferenceMonth month;
  final CategoriesStatus status;
  final List<Category>? categories;

  /// Total gasto no mês por id de categoria; categoria sem despesa no mês fica de fora.
  /// Nulo enquanto o mês não carregou, para não confundir "sem dados" com "sem gastos".
  final Map<String, int>? spentCents;
  final String? message;

  List<Category> get active => [
    for (final category in categories ?? const <Category>[])
      if (!category.archived) category,
  ];

  List<Category> get archived => [
    for (final category in categories ?? const <Category>[])
      if (category.archived) category,
  ];

  @override
  List<Object?> get props => [month, status, categories, spentCents, message];
}

class CategoriesCubit extends Cubit<CategoriesState>
    with SafeEmit<CategoriesState> {
  CategoriesCubit(this._repository, ReferenceMonth month)
    : super(CategoriesState(month: month)) {
    _changes = _repository.changes.listen((_) => load());
  }

  final ExpenseRepository _repository;
  late final StreamSubscription<void> _changes;
  var _request = 0;

  Future<void> load([ReferenceMonth? month]) async {
    final request = ++_request;
    final target = month ?? state.month;
    final kept = state.categories;
    final keptSpending = target == state.month ? state.spentCents : null;
    safeEmit(
      CategoriesState(
        month: target,
        categories: kept,
        spentCents: keptSpending,
      ),
    );
    final categoriesRequest = _repository.listCategories(includeArchived: true);
    final spendingRequest = _repository.categorySpending(target);
    try {
      await Future.wait([categoriesRequest, spendingRequest]);
      final categories = await categoriesRequest;
      final spending = await spendingRequest;
      if (request == _request) {
        safeEmit(
          CategoriesState(
            month: target,
            status: CategoriesStatus.loaded,
            categories: categories,
            spentCents: {
              for (final item in spending) item.category.id: item.totalCents,
            },
          ),
        );
      }
    } on ApiFailure catch (failure) {
      if (request == _request) {
        safeEmit(
          CategoriesState(
            month: target,
            status: CategoriesStatus.failed,
            categories: kept,
            spentCents: keptSpending,
            message: failure.message,
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
