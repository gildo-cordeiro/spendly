//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_import

import 'package:one_of_serializer/any_of_serializer.dart';
import 'package:one_of_serializer/one_of_serializer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:built_value/iso_8601_date_time_serializer.dart';
import 'package:spendly_api/src/date_serializer.dart';
import 'package:spendly_api/src/model/date.dart';

import 'package:spendly_api/src/model/account_balance.dart';
import 'package:spendly_api/src/model/api_problem.dart';
import 'package:spendly_api/src/model/auth_tokens.dart';
import 'package:spendly_api/src/model/budget_group_share.dart';
import 'package:spendly_api/src/model/budget_status.dart';
import 'package:spendly_api/src/model/card.dart';
import 'package:spendly_api/src/model/card_invoice.dart';
import 'package:spendly_api/src/model/card_invoice_detail.dart';
import 'package:spendly_api/src/model/card_invoice_purchase.dart';
import 'package:spendly_api/src/model/card_invoice_summary.dart';
import 'package:spendly_api/src/model/card_request.dart';
import 'package:spendly_api/src/model/category.dart';
import 'package:spendly_api/src/model/category_change.dart';
import 'package:spendly_api/src/model/category_comparison.dart';
import 'package:spendly_api/src/model/category_limit.dart';
import 'package:spendly_api/src/model/category_request.dart';
import 'package:spendly_api/src/model/category_share.dart';
import 'package:spendly_api/src/model/category_spending.dart';
import 'package:spendly_api/src/model/change_password_request.dart';
import 'package:spendly_api/src/model/confirm_email_request.dart';
import 'package:spendly_api/src/model/confirm_password_reset_request.dart';
import 'package:spendly_api/src/model/connector_authorization_decision.dart';
import 'package:spendly_api/src/model/connector_authorization_preview.dart';
import 'package:spendly_api/src/model/connector_authorization_request.dart';
import 'package:spendly_api/src/model/connector_authorization_result.dart';
import 'package:spendly_api/src/model/contribution_kind_request.dart';
import 'package:spendly_api/src/model/contribution_request.dart';
import 'package:spendly_api/src/model/couple_alerts.dart';
import 'package:spendly_api/src/model/couple_alerts_request.dart';
import 'package:spendly_api/src/model/device_token_request.dart';
import 'package:spendly_api/src/model/error_code.dart';
import 'package:spendly_api/src/model/expense.dart';
import 'package:spendly_api/src/model/expense_author.dart';
import 'package:spendly_api/src/model/expense_request.dart';
import 'package:spendly_api/src/model/field_violation.dart';
import 'package:spendly_api/src/model/forecast_day_total.dart';
import 'package:spendly_api/src/model/forecast_item.dart';
import 'package:spendly_api/src/model/forecast_period.dart';
import 'package:spendly_api/src/model/forecast_shares.dart';
import 'package:spendly_api/src/model/goal.dart';
import 'package:spendly_api/src/model/goal_contribution.dart';
import 'package:spendly_api/src/model/goal_detail.dart';
import 'package:spendly_api/src/model/goal_request.dart';
import 'package:spendly_api/src/model/group_indicator.dart';
import 'package:spendly_api/src/model/income.dart';
import 'package:spendly_api/src/model/income_request.dart';
import 'package:spendly_api/src/model/installment.dart';
import 'package:spendly_api/src/model/installment_purchase.dart';
import 'package:spendly_api/src/model/installment_schedule.dart';
import 'package:spendly_api/src/model/invitation_preview.dart';
import 'package:spendly_api/src/model/invitation_request.dart';
import 'package:spendly_api/src/model/invitation_token_request.dart';
import 'package:spendly_api/src/model/login_request.dart';
import 'package:spendly_api/src/model/mascot_preference.dart';
import 'package:spendly_api/src/model/mascot_preference_request.dart';
import 'package:spendly_api/src/model/month_distribution.dart';
import 'package:spendly_api/src/model/month_end_forecast.dart';
import 'package:spendly_api/src/model/month_point.dart';
import 'package:spendly_api/src/model/monthly_expense.dart';
import 'package:spendly_api/src/model/monthly_plan.dart';
import 'package:spendly_api/src/model/monthly_summary.dart';
import 'package:spendly_api/src/model/mood.dart';
import 'package:spendly_api/src/model/mood_criteria.dart';
import 'package:spendly_api/src/model/mood_reason.dart';
import 'package:spendly_api/src/model/move_expense_request.dart';
import 'package:spendly_api/src/model/next_month_installments.dart';
import 'package:spendly_api/src/model/next_month_recurring.dart';
import 'package:spendly_api/src/model/password_reset_request.dart';
import 'package:spendly_api/src/model/payable.dart';
import 'package:spendly_api/src/model/payment_method_share.dart';
import 'package:spendly_api/src/model/pending_income.dart';
import 'package:spendly_api/src/model/plan_request.dart';
import 'package:spendly_api/src/model/preferences.dart';
import 'package:spendly_api/src/model/preferences_request.dart';
import 'package:spendly_api/src/model/recurring_commitment.dart';
import 'package:spendly_api/src/model/refresh_token_request.dart';
import 'package:spendly_api/src/model/register_request.dart';
import 'package:spendly_api/src/model/registrant_share.dart';
import 'package:spendly_api/src/model/resend_verification_request.dart';
import 'package:spendly_api/src/model/salary_days.dart';
import 'package:spendly_api/src/model/salary_suggestion.dart';
import 'package:spendly_api/src/model/schedule_card_total.dart';
import 'package:spendly_api/src/model/schedule_item.dart';
import 'package:spendly_api/src/model/schedule_month.dart';
import 'package:spendly_api/src/model/schedule_purchase.dart';
import 'package:spendly_api/src/model/session.dart';
import 'package:spendly_api/src/model/set_salary_days_request.dart';
import 'package:spendly_api/src/model/settlement.dart';
import 'package:spendly_api/src/model/settlement_expense.dart';
import 'package:spendly_api/src/model/settlement_member.dart';
import 'package:spendly_api/src/model/settlement_payment.dart';
import 'package:spendly_api/src/model/settlement_payment_request.dart';
import 'package:spendly_api/src/model/settlement_person.dart';
import 'package:spendly_api/src/model/settlement_rule.dart';
import 'package:spendly_api/src/model/settlement_settings_request.dart';
import 'package:spendly_api/src/model/settlement_split_request.dart';
import 'package:spendly_api/src/model/shared_account.dart';
import 'package:spendly_api/src/model/shared_account_invitation.dart';
import 'package:spendly_api/src/model/shared_account_member.dart';
import 'package:spendly_api/src/model/shared_account_request.dart';
import 'package:spendly_api/src/model/spendable.dart';
import 'package:spendly_api/src/model/start_account_balance_request.dart';
import 'package:spendly_api/src/model/upcoming_installment.dart';
import 'package:spendly_api/src/model/update_account_request.dart';
import 'package:spendly_api/src/model/user.dart';
import 'package:spendly_api/src/model/web_auth_tokens.dart';
import 'package:spendly_api/src/model/withdrawal_request.dart';
import 'package:spendly_api/src/model/yield_adjustment_request.dart';
import 'package:spendly_api/src/model/yield_estimate.dart';

part 'serializers.g.dart';

@SerializersFor([
  AccountBalance,
  ApiProblem,
  AuthTokens,
  BudgetGroupShare,
  BudgetStatus,
  Card,
  CardInvoice,
  CardInvoiceDetail,
  CardInvoicePurchase,
  CardInvoiceSummary,
  CardRequest,
  Category,
  CategoryChange,
  CategoryComparison,
  CategoryLimit,
  CategoryRequest,
  CategoryShare,
  CategorySpending,
  ChangePasswordRequest,
  ConfirmEmailRequest,
  ConfirmPasswordResetRequest,
  ConnectorAuthorizationDecision,
  ConnectorAuthorizationPreview,
  ConnectorAuthorizationRequest,
  ConnectorAuthorizationResult,
  ContributionKindRequest,
  ContributionRequest,
  CoupleAlerts,
  CoupleAlertsRequest,
  DeviceTokenRequest,
  ErrorCode,
  Expense,
  ExpenseAuthor,
  ExpenseRequest,
  FieldViolation,
  ForecastDayTotal,
  ForecastItem,
  ForecastPeriod,
  ForecastShares,
  Goal,
  GoalContribution,
  GoalDetail,
  GoalRequest,
  GroupIndicator,
  Income,
  IncomeRequest,
  Installment,
  InstallmentPurchase,
  InstallmentSchedule,
  InvitationPreview,
  InvitationRequest,
  InvitationTokenRequest,
  LoginRequest,
  MascotPreference,
  MascotPreferenceRequest,
  MonthDistribution,
  MonthEndForecast,
  MonthPoint,
  MonthlyExpense,
  MonthlyPlan,
  MonthlySummary,
  Mood,
  MoodCriteria,
  MoodReason,
  MoveExpenseRequest,
  NextMonthInstallments,
  NextMonthRecurring,
  PasswordResetRequest,
  Payable,
  PaymentMethodShare,
  PendingIncome,
  PlanRequest,
  Preferences,
  PreferencesRequest,
  RecurringCommitment,
  RefreshTokenRequest,
  RegisterRequest,
  RegistrantShare,
  ResendVerificationRequest,
  SalaryDays,
  SalarySuggestion,
  ScheduleCardTotal,
  ScheduleItem,
  ScheduleMonth,
  SchedulePurchase,
  Session,
  SetSalaryDaysRequest,
  Settlement,
  SettlementExpense,
  SettlementMember,
  SettlementPayment,
  SettlementPaymentRequest,
  SettlementPerson,
  SettlementRule,
  SettlementSettingsRequest,
  SettlementSplitRequest,
  SharedAccount,
  SharedAccountInvitation,
  SharedAccountMember,
  SharedAccountRequest,
  Spendable,
  StartAccountBalanceRequest,
  UpcomingInstallment,
  UpdateAccountRequest,
  User,
  WebAuthTokens,
  WithdrawalRequest,
  YieldAdjustmentRequest,
  YieldEstimate,
])
Serializers serializers = (_$serializers.toBuilder()
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(GroupIndicator)]),
        () => ListBuilder<GroupIndicator>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(UpcomingInstallment)]),
        () => ListBuilder<UpcomingInstallment>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(PaymentMethodShare)]),
        () => ListBuilder<PaymentMethodShare>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(InstallmentPurchase)]),
        () => ListBuilder<InstallmentPurchase>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Installment)]),
        () => ListBuilder<Installment>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Session)]),
        () => ListBuilder<Session>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ForecastPeriod)]),
        () => ListBuilder<ForecastPeriod>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ScheduleItem)]),
        () => ListBuilder<ScheduleItem>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(MonthlyExpense)]),
        () => ListBuilder<MonthlyExpense>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(MonthPoint)]),
        () => ListBuilder<MonthPoint>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(GoalContribution)]),
        () => ListBuilder<GoalContribution>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Goal)]),
        () => ListBuilder<Goal>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(RecurringCommitment)]),
        () => ListBuilder<RecurringCommitment>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(SettlementPerson)]),
        () => ListBuilder<SettlementPerson>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Card)]),
        () => ListBuilder<Card>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(SettlementPayment)]),
        () => ListBuilder<SettlementPayment>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CardInvoiceSummary)]),
        () => ListBuilder<CardInvoiceSummary>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CategoryShare)]),
        () => ListBuilder<CategoryShare>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CategorySpending)]),
        () => ListBuilder<CategorySpending>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ScheduleCardTotal)]),
        () => ListBuilder<ScheduleCardTotal>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(FieldViolation)]),
        () => ListBuilder<FieldViolation>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(SharedAccountInvitation)]),
        () => ListBuilder<SharedAccountInvitation>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(PendingIncome)]),
        () => ListBuilder<PendingIncome>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltSet, [FullType(String)]),
        () => SetBuilder<String>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ForecastItem)]),
        () => ListBuilder<ForecastItem>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(SchedulePurchase)]),
        () => ListBuilder<SchedulePurchase>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(RegistrantShare)]),
        () => ListBuilder<RegistrantShare>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(MoodReason)]),
        () => ListBuilder<MoodReason>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Income)]),
        () => ListBuilder<Income>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CardInvoicePurchase)]),
        () => ListBuilder<CardInvoicePurchase>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(SalarySuggestion)]),
        () => ListBuilder<SalarySuggestion>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Category)]),
        () => ListBuilder<Category>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ForecastDayTotal)]),
        () => ListBuilder<ForecastDayTotal>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(CategoryChange)]),
        () => ListBuilder<CategoryChange>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(SettlementExpense)]),
        () => ListBuilder<SettlementExpense>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(int)]),
        () => ListBuilder<int>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Payable)]),
        () => ListBuilder<Payable>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(BudgetGroupShare)]),
        () => ListBuilder<BudgetGroupShare>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(SharedAccountMember)]),
        () => ListBuilder<SharedAccountMember>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(String)]),
        () => ListBuilder<String>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ScheduleMonth)]),
        () => ListBuilder<ScheduleMonth>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(SettlementMember)]),
        () => ListBuilder<SettlementMember>(),
      )
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer())
    ).build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();
