import 'package:spendly_api/spendly_api.dart';

import '../auth/auth_repository.dart';
import '../date/reference_month.dart';

class ExpenseRepository {
  ExpenseRepository(this._auth);

  final AuthRepository _auth;

  Future<List<MonthlyExpense>> listMonth(ReferenceMonth month) async {
    final expenses = await _auth.authorized(
      (api, headers) => api.getExpensesApi().listExpenses(
        month: month.toApi(),
        headers: headers,
      ),
    );
    return expenses.toList();
  }

  Future<List<Category>> listCategories() async {
    final categories = await _auth.authorized(
      (api, headers) => api.getCategoriesApi().listCategories(headers: headers),
    );
    return categories.toList();
  }

  Future<Expense> create(ExpenseRequest request) {
    return _auth.authorized(
      (api, headers) => api.getExpensesApi().createExpense(
        expenseRequest: request,
        headers: headers,
      ),
    );
  }

  Future<Expense> update(String id, ExpenseRequest request) {
    return _auth.authorized(
      (api, headers) => api.getExpensesApi().updateExpense(
        id: id,
        expenseRequest: request,
        headers: headers,
      ),
    );
  }

  Future<void> delete(String id) {
    return _auth.authorized(
      (api, headers) =>
          api.getExpensesApi().deleteExpense(id: id, headers: headers),
    );
  }
}
