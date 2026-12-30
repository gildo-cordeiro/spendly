import 'dart:async';

import 'package:spendly_api/spendly_api.dart';

import '../auth/auth_repository.dart';
import '../date/reference_month.dart';

enum CategoryKind { expense, income }

class ExpenseRepository {
  ExpenseRepository(this._auth);

  final AuthRepository _auth;
  final _changes = StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  var _profile = 'PERSONAL';

  var coupleAvailable = false;

  /// Os dois integrantes da conta compartilhada, para escolher quem pagou.
  List<({String id, String name})> coupleMembers = const [];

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
    String? cardId,
    bool withoutCard = false,
  }) async {
    final expenses = await _auth.authorized(
      (api, headers) => api.getExpensesApi().listExpenses(
        month: month.toApi(),
        categoryId: categoryId,
        paymentMethod: paymentMethod,
        cardId: cardId,
        withoutCard: withoutCard ? true : null,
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

  Future<List<Category>> listCategories({
    bool includeArchived = false,
    CategoryKind kind = CategoryKind.expense,
  }) async {
    final categories = await _auth.authorized(
      (api, headers) => api.getCategoriesApi().listCategories(
        includeArchived: includeArchived,
        kind: kind.name.toUpperCase(),
        profile: _profile,
        headers: headers,
      ),
    );
    return categories.toList();
  }

  Future<List<Card>> listCards({bool includeArchived = false}) async {
    final cards = await _auth.authorized(
      (api, headers) => api.getCardsApi().listCards(
        includeArchived: includeArchived,
        profile: _profile,
        headers: headers,
      ),
    );
    return cards.toList();
  }

  Future<Card> createCard(CardRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getCardsApi().createCard(
        cardRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<Card> updateCard(String id, CardRequest request) => _changing(
    _auth.authorized(
      (api, headers) => api.getCardsApi().updateCard(
        id: id,
        cardRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<Card> setCardArchived(String id, {required bool archived}) =>
      _changing(
        _auth.authorized(
          (api, headers) => archived
              ? api.getCardsApi().archiveCard(
                  id: id,
                  profile: _profile,
                  headers: headers,
                )
              : api.getCardsApi().unarchiveCard(
                  id: id,
                  profile: _profile,
                  headers: headers,
                ),
        ),
      );

  Future<List<CardInvoiceSummary>> listCardInvoices() async {
    final invoices = await _auth.authorized(
      (api, headers) => api.getCardsApi().listCardInvoices(
        profile: _profile,
        headers: headers,
      ),
    );
    return invoices.toList();
  }

  Future<CardInvoiceDetail> getCardInvoice(String id, ReferenceMonth month) =>
      _auth.authorized(
        (api, headers) => api.getCardsApi().getCardInvoice(
          id: id,
          month: month.toApi(),
          profile: _profile,
          headers: headers,
        ),
      );

  Future<CardInvoice> setCardInvoicePaid(
    String id,
    ReferenceMonth month, {
    required bool paid,
  }) => _changing(
    _auth.authorized(
      (api, headers) => paid
          ? api.getCardsApi().payCardInvoice(
              id: id,
              month: month.toApi(),
              profile: _profile,
              headers: headers,
            )
          : api.getCardsApi().unpayCardInvoice(
              id: id,
              month: month.toApi(),
              profile: _profile,
              headers: headers,
            ),
    ),
  );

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

  Future<CategoryComparison> categoryComparison(ReferenceMonth month) =>
      _auth.authorized(
        (api, headers) => api.getCategoriesApi().getCategoryComparison(
          month: month.toApi(),
          profile: _profile,
          headers: headers,
        ),
      );

  Future<InstallmentSchedule> installmentSchedule({int? months}) =>
      _auth.authorized(
        (api, headers) => api.getInstallmentsApi().getInstallmentSchedule(
          months: months,
          profile: _profile,
          headers: headers,
        ),
      );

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

  Future<Expense> move(String id, {required String targetProfile}) => _changing(
    _auth.authorized(
      (api, headers) => api.getExpensesApi().moveExpense(
        id: id,
        moveExpenseRequest: MoveExpenseRequest(
          (b) => b
            ..targetProfile = MoveExpenseRequestTargetProfileEnum.valueOf(
              targetProfile,
            ),
        ),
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

  Future<MonthlyPlan> monthlyPlan(ReferenceMonth month) => _auth.authorized(
    (api, headers) => api.getPlansApi().getMonthlyPlan(
      month: month.toApi(),
      profile: _profile,
      headers: headers,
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

  Future<AccountBalance> accountBalance() {
    return _auth.authorized(
      (api, headers) => api.getAccountBalanceApi().getAccountBalance(
        profile: _profile,
        headers: headers,
      ),
    );
  }

  Future<AccountBalance> startAccountBalance(
    StartAccountBalanceRequest request,
  ) => _changing(
    _auth.authorized(
      (api, headers) => api.getAccountBalanceApi().startAccountBalance(
        startAccountBalanceRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<SalaryDays> salaryDays() {
    return _auth.authorized(
      (api, headers) => api.getSalaryDaysApi().getSalaryDays(
        profile: _profile,
        headers: headers,
      ),
    );
  }

  Future<SalaryDays> setSalaryDays(List<int> days) => _changing(
    _auth.authorized(
      (api, headers) => api.getSalaryDaysApi().setSalaryDays(
        setSalaryDaysRequest: SetSalaryDaysRequest(
          (builder) => builder.days.replace(days),
        ),
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<Income> markIncomeReceived(String id) => _changing(
    _auth.authorized(
      (api, headers) => api.getIncomesApi().markIncomeReceived(
        id: id,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<void> dispose() => _changes.close();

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

  Future<GoalDetail> withdrawFromGoal(String id, WithdrawalRequest request) =>
      _changing(
        _auth.authorized(
          (api, headers) => api.getGoalsApi().createGoalWithdrawal(
            id: id,
            withdrawalRequest: request,
            profile: _profile,
            headers: headers,
          ),
        ),
      );

  Future<GoalDetail> adjustGoalYield(
    String id,
    YieldAdjustmentRequest request,
  ) => _changing(
    _auth.authorized(
      (api, headers) => api.getGoalsApi().createGoalYieldAdjustment(
        id: id,
        yieldAdjustmentRequest: request,
        profile: _profile,
        headers: headers,
      ),
    ),
  );

  Future<GoalDetail> setGoalContributionKind(
    String id,
    String contributionId,
    ContributionKindRequest request,
  ) => _changing(
    _auth.authorized(
      (api, headers) => api.getGoalsApi().updateGoalContributionKind(
        id: id,
        contributionId: contributionId,
        contributionKindRequest: request,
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

  Future<T> _changing<T>(Future<T> request) async {
    final result = await request;
    if (!_changes.isClosed) {
      _changes.add(null);
    }
    return result;
  }
}
