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
    this.incomeCategories,
    this.spentCents,
    this.limits,
    this.comparison,
    this.message,
  });

  final ReferenceMonth month;
  final CategoriesStatus status;
  final List<Category>? categories;
  final List<Category>? incomeCategories;

  /// Total gasto no mês por id de categoria; categoria sem despesa no mês fica de fora.
  /// Nulo enquanto o mês não carregou, para não confundir "sem dados" com "sem gastos".
  final Map<String, int>? spentCents;

  /// Uso do limite mensal por id de categoria; só categorias com limite entram.
  final Map<String, CategoryLimit>? limits;

  /// Comparação com o mês anterior; nula enquanto não carregou ou se a chamada falhou.
  final CategoryComparison? comparison;
  final String? message;

  List<Category> get active => [
    for (final category in categories ?? const <Category>[])
      if (!category.archived) category,
  ];

  List<Category> get activeIncome => [
    for (final category in incomeCategories ?? const <Category>[])
      if (!category.archived) category,
  ];

  List<Category> get archived => [
    for (final category in [...?categories, ...?incomeCategories])
      if (category.archived) category,
  ];

  List<Category> get all => [...?categories, ...?incomeCategories];

  @override
  List<Object?> get props => [
    month,
    status,
    categories,
    incomeCategories,
    spentCents,
    limits,
    comparison,
    message,
  ];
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
    final keptIncome = state.incomeCategories;
    final keptSpending = target == state.month ? state.spentCents : null;
    final keptLimits = target == state.month ? state.limits : null;
    final keptComparison = target == state.month ? state.comparison : null;
    safeEmit(
      CategoriesState(
        month: target,
        categories: kept,
        incomeCategories: keptIncome,
        spentCents: keptSpending,
        limits: keptLimits,
        comparison: keptComparison,
      ),
    );
    final categoriesRequest = _repository.listCategories(includeArchived: true);
    final incomeRequest = _repository.listCategories(
      includeArchived: true,
      kind: CategoryKind.income,
    );
    final spendingRequest = _repository.categorySpending(target);
    final comparisonRequest = _repository
        .categoryComparison(target)
        .then<CategoryComparison?>((comparison) => comparison)
        .catchError(
          (Object _) => keptComparison,
          test: (error) => error is ApiFailure,
        );
    try {
      await Future.wait([
        categoriesRequest,
        incomeRequest,
        spendingRequest,
        comparisonRequest,
      ]);
      final categories = await categoriesRequest;
      final incomeCategories = await incomeRequest;
      final spending = await spendingRequest;
      final comparison = await comparisonRequest;
      if (request == _request) {
        safeEmit(
          CategoriesState(
            month: target,
            status: CategoriesStatus.loaded,
            categories: categories,
            incomeCategories: incomeCategories,
            spentCents: {
              for (final item in spending)
                if (item.totalCents > 0) item.category.id: item.totalCents,
            },
            limits: {
              for (final item in spending)
                if (item.limit != null) item.category.id: item.limit!,
            },
            comparison: comparison,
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
            incomeCategories: keptIncome,
            spentCents: keptSpending,
            limits: keptLimits,
            comparison: keptComparison,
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
