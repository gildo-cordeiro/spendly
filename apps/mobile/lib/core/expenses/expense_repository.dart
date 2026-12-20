import 'dart:async';

import 'package:spendly_api/spendly_api.dart';

import '../api/api_failure.dart';
import '../auth/auth_repository.dart';
import '../date/reference_month.dart';

class ExpenseRepository {
  ExpenseRepository(this._auth);

  final AuthRepository _auth;
  final _changes = StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  var _profile = 'PERSONAL';

  String get profile => _profile;

  void useProfile(String profile) {
    if (profile == _profile) return;
    _profile = profile;
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  Future<List<MonthlyExpense>> listDay(Date date) async {
    final expenses = await _auth.authorized(
      (api, headers) => api.getExpensesApi().listDailyExpenses(
        date: date,
        profile: _profile,
        headers: headers,
      ),
    );
    return expenses.toList();
  }

  Future<List<MonthlyExpense>> listMonth(
    ReferenceMonth month, {
    String? categoryId,
    String? paymentMethod,
  }) async {
    final expenses = await _auth.authorized(
      (api, headers) => api.getExpensesApi().listExpenses(
        month: month.toApi(),
        categoryId: categoryId,
        paymentMethod: paymentMethod,
        profile: _profile,
        headers: headers,
      ),
    );
    return expenses.toList();
  }

  Future<MonthlySummary> monthlySummary(ReferenceMonth month) {
    return _auth.authorized(
      (api, headers) => api.getSummariesApi().getMonthlySummary(
        month: month.toApi(),
        profile: _profile,
        headers: headers,
      ),
    );
  }

  Future<List<Category>> listCategories({bool includeArchived = false}) async {
    final categories = await _auth.authorized(
      (api, headers) => api.getCategoriesApi().listCategories(
        includeArchived: includeArchived,
        profile: _profile,
        headers: headers,
      ),
    );
    return categories.toList();
  }

  Future<List<CategorySpending>> categorySpending(ReferenceMonth month) async {
    final spending = await _auth.authorized(
      (api, headers) => api.getCategoriesApi().listCategorySpending(
        month: month.toApi(),
        profile: _profile,
        headers: headers,
      ),
    );
    return spending.toList();
  }

  Future<Category> createCategory(CategoryRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getCategoriesApi().createCategory(
        categoryRequest: request,
        profile: _profile,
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
            profile: _profile,
            headers: headers,
          ),
        ),
      );

  Future<Category> setCategoryArchived(String id, {required bool archived}) =>
      _changing(
        _auth.authorized(
          (api, headers) => archived
              ? api.getCategoriesApi().archiveCategory(
                  id: id,
                  profile: _profile,
                  headers: headers,
                )
              : api.getCategoriesApi().unarchiveCategory(
                  id: id,
                  profile: _profile,
                  headers: headers,
                ),
        ),
      );

  Future<void> deleteCategory(String id, {String? moveExpensesTo}) => _changing(
    _auth.authorized(
      (api, headers) => api.getCategoriesApi().deleteCategory(
        id: id,
        moveExpensesTo: moveExpensesTo,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<Expense> create(ExpenseRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getExpensesApi().createExpense(
        expenseRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<Expense> update(String id, ExpenseRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getExpensesApi().updateExpense(
        id: id,
        expenseRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<void> delete(String id) => _changing(
    _auth.authorized(
      (api, headers) => api.getExpensesApi().deleteExpense(
        id: id,
        profile: _profile,
        headers: headers,
      ),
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
              profile: _profile,
              headers: headers,
            )
          : api.getExpensesApi().unpayInstallment(
              id: id,
              number: number,
              profile: _profile,
              headers: headers,
            ),
    ),
  );

  Future<MonthlyPlan?> monthlyPlan(ReferenceMonth month) => _orNotFound(
    _auth.authorized(
      (api, headers) => api.getPlansApi().getMonthlyPlan(
        month: month.toApi(),
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<MonthlyPlan> setMonthlyPlan(
    ReferenceMonth month,
    PlanRequest request,
  ) => _changing(
    _auth.authorized(
      (api, headers) => api.getPlansApi().setMonthlyPlan(
        month: month.toApi(),
        planRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<MonthlyPlan> repeatPreviousPlan(ReferenceMonth month) => _changing(
    _auth.authorized(
      (api, headers) => api.getPlansApi().repeatPreviousPlan(
        month: month.toApi(),
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<void> deleteMonthlyPlan(ReferenceMonth month) => _changing(
    _auth.authorized(
      (api, headers) => api.getPlansApi().deleteMonthlyPlan(
        month: month.toApi(),
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<Budget?> budget(ReferenceMonth month) => _orNotFound(
    _auth.authorized(
      (api, headers) => api.getBudgetsApi().getBudget(
        month: month.toApi(),
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<Budget> setBudget(ReferenceMonth month, int amountCents) => _changing(
    _auth.authorized(
      (api, headers) => api.getBudgetsApi().setBudget(
        month: month.toApi(),
        budgetRequest: BudgetRequest((b) => b.amountCents = amountCents),
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<Budget> repeatPreviousBudget(ReferenceMonth month) => _changing(
    _auth.authorized(
      (api, headers) => api.getBudgetsApi().repeatPreviousBudget(
        month: month.toApi(),
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<void> deleteBudget(ReferenceMonth month) => _changing(
    _auth.authorized(
      (api, headers) => api.getBudgetsApi().deleteBudget(
        month: month.toApi(),
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<bool> incomeTrackingEnabled() async {
    final preferences = await _auth.authorized(
      (api, headers) => api.getAccountApi().getPreferences(headers: headers),
    );
    return preferences.incomeTrackingEnabled;
  }

  Future<bool> setIncomeTracking({required bool enabled}) async {
    final preferences = await _changing(
      _auth.authorized(
        (api, headers) => api.getAccountApi().updatePreferences(
          preferencesRequest: PreferencesRequest(
            (b) => b.incomeTrackingEnabled = enabled,
          ),
          headers: headers,
        ),
      ),
    );
    return preferences.incomeTrackingEnabled;
  }

  Future<MascotPreference?> mascot() async {
    final preferences = await _auth.authorized(
      (api, headers) => api.getAccountApi().getPreferences(headers: headers),
    );
    return preferences.mascot;
  }

  Future<void> setMascot(MascotPreferenceRequest mascot) => _changing(
    _auth.authorized(
      (api, headers) => api.getAccountApi().updatePreferences(
        preferencesRequest: PreferencesRequest((b) => b.mascot.replace(mascot)),
        headers: headers,
      ),
    ),
  );

  Future<Mood> mood(ReferenceMonth month) => _auth.authorized(
    (api, headers) => api.getMoodApi().getMood(
      month: month.toApi(),
      profile: _profile,
      headers: headers,
    ),
  );

  Future<List<Income>> listIncomes(ReferenceMonth month) async {
    final incomes = await _auth.authorized(
      (api, headers) => api.getIncomesApi().listIncomes(
        month: month.toApi(),
        profile: _profile,
        headers: headers,
      ),
    );
    return incomes.toList();
  }

  Future<Income> createIncome(IncomeRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getIncomesApi().createIncome(
        incomeRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<Income> updateIncome(String id, IncomeRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getIncomesApi().updateIncome(
        id: id,
        incomeRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<void> deleteIncome(String id) => _changing(
    _auth.authorized(
      (api, headers) => api.getIncomesApi().deleteIncome(
        id: id,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<void> dispose() => _changes.close();

  Future<T?> _orNotFound<T>(Future<T> request) async {
    try {
      return await request;
    } on RequestFailure catch (failure) {
      if (failure.code == ErrorCode.NOT_FOUND) {
        return null;
      }
      rethrow;
    }
  }

  Future<List<Goal>> listGoals({bool includeArchived = false}) async {
    final goals = await _auth.authorized(
      (api, headers) => api.getGoalsApi().listGoals(
        includeArchived: includeArchived,
        profile: _profile,
        headers: headers,
      ),
    );
    return goals.toList();
  }

  Future<GoalDetail> getGoal(String id) => _auth.authorized(
    (api, headers) =>
        api.getGoalsApi().getGoal(id: id, profile: _profile, headers: headers),
  );

  Future<GoalDetail> createGoal(GoalRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getGoalsApi().createGoal(
        goalRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<GoalDetail> updateGoal(String id, GoalRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getGoalsApi().updateGoal(
        id: id,
        goalRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<GoalDetail> setGoalArchived(String id, {required bool archived}) =>
      _changing(
        _auth.authorized(
          (api, headers) => archived
              ? api.getGoalsApi().archiveGoal(
                  id: id,
                  profile: _profile,
                  headers: headers,
                )
              : api.getGoalsApi().unarchiveGoal(
                  id: id,
                  profile: _profile,
                  headers: headers,
                ),
        ),
      );

  Future<GoalDetail> contributeToGoal(String id, ContributionRequest request) =>
      _changing(
        _auth.authorized(
          (api, headers) => api.getGoalsApi().createGoalContribution(
            id: id,
            contributionRequest: request,
            profile: _profile,
            headers: headers,
          ),
        ),
      );

  Future<GoalDetail> removeGoalContribution(String id, String contributionId) =>
      _changing(
        _auth.authorized(
          (api, headers) => api.getGoalsApi().deleteGoalContribution(
            id: id,
            contributionId: contributionId,
            profile: _profile,
            headers: headers,
          ),
        ),
      );

  Future<List<RecurringExpense>> listRecurringExpenses({
    bool includeInactive = false,
  }) async {
    final items = await _auth.authorized(
      (api, headers) => api.getRecurringExpensesApi().listRecurringExpenses(
        includeInactive: includeInactive,
        profile: _profile,
        headers: headers,
      ),
    );
    return items.toList();
  }

  Future<RecurringExpense> createRecurringExpense(
    RecurringExpenseRequest request,
  ) => _changing(
    _auth.authorized(
      (api, headers) => api.getRecurringExpensesApi().createRecurringExpense(
        recurringExpenseRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<RecurringExpense> updateRecurringExpense(
    String id,
    RecurringExpenseRequest request,
  ) => _changing(
    _auth.authorized(
      (api, headers) => api.getRecurringExpensesApi().updateRecurringExpense(
        id: id,
        recurringExpenseRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<RecurringExpense> setRecurringExpenseActive(
    String id, {
    required bool active,
  }) => _changing(
    _auth.authorized(
      (api, headers) => active
          ? api.getRecurringExpensesApi().activateRecurringExpense(
              id: id,
              profile: _profile,
              headers: headers,
            )
          : api.getRecurringExpensesApi().deactivateRecurringExpense(
              id: id,
              profile: _profile,
              headers: headers,
            ),
    ),
  );

  Future<T> _changing<T>(Future<T> request) async {
    final result = await request;
    if (!_changes.isClosed) {
      _changes.add(null);
    }
    return result;
  }
}
