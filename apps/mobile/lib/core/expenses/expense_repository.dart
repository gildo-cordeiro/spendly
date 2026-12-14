import 'dart:async';

import 'package:spendly_api/spendly_api.dart';

import '../auth/auth_repository.dart';
import '../date/reference_month.dart';

class ExpenseRepository {
  ExpenseRepository(this._auth);

  final AuthRepository _auth;
  final _changes = StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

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

  Future<List<Category>> listCategories() async {
    final categories = await _auth.authorized(
      (api, headers) => api.getCategoriesApi().listCategories(headers: headers),
    );
    return categories.toList();
  }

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
