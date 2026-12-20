import 'dart:async';

import 'package:spendly_api/spendly_api.dart';

import '../auth/auth_repository.dart';
import '../date/reference_month.dart';

class ExpenseRepository {
  ExpenseRepository(this._auth);

  final AuthRepository _auth;
  final _changes = StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  Future<List<MonthlyExpense>> listDay(Date date) async {
    final expenses = await _auth.authorized(
      (api, headers) =>
          api.getExpensesApi().listDailyExpenses(date: date, headers: headers),
    );
    return expenses.toList();
  }

  Future<List<MonthlyExpense>> listMonth(
    ReferenceMonth month, {
    String? categoryId,
    String? paymentMethod,
    String? scope,
  }) async {
    final expenses = await _auth.authorized(
      (api, headers) => api.getExpensesApi().listExpenses(
        month: month.toApi(),
        categoryId: categoryId,
        paymentMethod: paymentMethod,
        scope: scope,
        headers: headers,
      ),
    );
    return expenses.toList();
  }

  Future<MonthlySummary> monthlySummary(ReferenceMonth month, {String? scope}) {
    return _auth.authorized(
      (api, headers) => api.getSummariesApi().getMonthlySummary(
        month: month.toApi(),
        scope: scope,
        headers: headers,
      ),
    );
  }

  Future<List<Category>> listCategories({bool includeArchived = false}) async {
    final categories = await _auth.authorized(
      (api, headers) => api.getCategoriesApi().listCategories(
        includeArchived: includeArchived,
        headers: headers,
      ),
    );
    return categories.toList();
  }

  Future<List<CategorySpending>> categorySpending(ReferenceMonth month) async {
    final spending = await _auth.authorized(
      (api, headers) => api.getCategoriesApi().listCategorySpending(
        month: month.toApi(),
        headers: headers,
      ),
    );
    return spending.toList();
  }

  Future<Category> createCategory(CategoryRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getCategoriesApi().createCategory(
        categoryRequest: request,
        headers: headers,
      ),
    ),
  );

  Future<Category> updateCategory(String id, CategoryRequest request) =>
      _changing(
        _auth.authorized(
          (api, headers) => api.getCategoriesApi().updateCategory(
            id: id,
            categoryRequest: request,
            headers: headers,
          ),
        ),
      );

  Future<Category> setCategoryArchived(String id, {required bool archived}) =>
      _changing(
        _auth.authorized(
          (api, headers) => archived
              ? api.getCategoriesApi().archiveCategory(id: id, headers: headers)
              : api.getCategoriesApi().unarchiveCategory(
                  id: id,
                  headers: headers,
                ),
        ),
      );

  Future<void> deleteCategory(String id, {String? moveExpensesTo}) => _changing(
    _auth.authorized(
      (api, headers) => api.getCategoriesApi().deleteCategory(
        id: id,
        moveExpensesTo: moveExpensesTo,
        headers: headers,
      ),
    ),
  );

  Future<Expense> create(ExpenseRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getExpensesApi().createExpense(
        expenseRequest: request,
        headers: headers,
      ),
    ),
  );

  Future<Expense> update(String id, ExpenseRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getExpensesApi().updateExpense(
        id: id,
        expenseRequest: request,
        headers: headers,
      ),
    ),
  );

  Future<void> delete(String id) => _changing(
    _auth.authorized(
      (api, headers) =>
          api.getExpensesApi().deleteExpense(id: id, headers: headers),
    ),
  );

  Future<Expense> setInstallmentPaid(
    String id,
    int number, {
    required bool paid,
  }) => _changing(
    _auth.authorized(
      (api, headers) => paid
          ? api.getExpensesApi().payInstallment(
              id: id,
              number: number,
              headers: headers,
            )
          : api.getExpensesApi().unpayInstallment(
              id: id,
              number: number,
              headers: headers,
            ),
    ),
  );

  Future<void> dispose() => _changes.close();

  Future<T> _changing<T>(Future<T> request) async {
    final result = await request;
    if (!_changes.isClosed) {
      _changes.add(null);
    }
    return result;
  }
}
