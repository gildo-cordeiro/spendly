import {
  type AccountBalance,
  AccountBalanceApi,
  type Card,
  type CardInvoice,
  type CardInvoiceDetail,
  type CardInvoiceSummary,
  type CardRequest,
  CardsApi,
  type Category,
  type CategoryRequest,
  type CategoryComparison,
  type CategorySpending,
  CategoriesApi,
  Configuration,
  type Expense,
  type ExpensePaymentMethodEnum,
  type ExpenseRequest,
  ExpensesApi,
  HistoryApi,
  type Income,
  type InstallmentSchedule,
  InstallmentsApi,
  type IncomeRequest,
  IncomesApi,
  type MonthDistribution,
  type MonthPoint,
  type MonthlyExpense,
  type MonthlyPlan,
  type MonthlySummary,
  type PlanRequest,
  type StartAccountBalanceRequest,
  PlansApi,
  type SalaryDays,
  SalaryDaysApi,
  SummariesApi,
} from '@spendly/api-client'
import { createContext, use, useMemo } from 'react'
import { apiBasePath } from '../../api/apiClient'
import { useAuthSession } from '../../auth/authContext'
import type { AuthSession } from '../../auth/authSession'
import { type Profile, useActiveProfile } from '../../profile/profileContext'

export type PaymentMethod = ExpensePaymentMethodEnum
export type CategoryKind = 'EXPENSE' | 'INCOME'

export type ExpenseFilters = {
  categoryId?: string
  paymentMethod?: PaymentMethod
  cardId?: string
  withoutCard?: boolean
}

export type ExpensesGateway = {
  listExpenses(month: string, filters: ExpenseFilters): Promise<MonthlyExpense[]>
  monthlySummary(month: string): Promise<MonthlySummary>
  accountBalance(): Promise<AccountBalance>
  startAccountBalance(request: StartAccountBalanceRequest): Promise<AccountBalance>
  markIncomeReceived(id: string): Promise<Income>
  salaryDays(): Promise<SalaryDays>
  setSalaryDays(days: number[]): Promise<SalaryDays>
  listCategories(includeArchived?: boolean, kind?: CategoryKind): Promise<Category[]>
  listCards(includeArchived?: boolean): Promise<Card[]>
  createCard(request: CardRequest): Promise<Card>
  updateCard(id: string, request: CardRequest): Promise<Card>
  archiveCard(id: string): Promise<Card>
  unarchiveCard(id: string): Promise<Card>
  listCardInvoices(): Promise<CardInvoiceSummary[]>
  getCardInvoice(id: string, month: string): Promise<CardInvoiceDetail>
  payCardInvoice(id: string, month: string): Promise<CardInvoice>
  unpayCardInvoice(id: string, month: string): Promise<CardInvoice>
  categorySpending(month: string): Promise<CategorySpending[]>
  categoryComparison(month: string): Promise<CategoryComparison>
  installmentSchedule(months?: number): Promise<InstallmentSchedule>
  createCategory(request: CategoryRequest): Promise<Category>
  updateCategory(id: string, request: CategoryRequest): Promise<Category>
  archiveCategory(id: string): Promise<Category>
  unarchiveCategory(id: string): Promise<Category>
  deleteCategory(id: string, moveExpensesTo?: string): Promise<void>
  createExpense(request: ExpenseRequest): Promise<Expense>
  updateExpense(id: string, request: ExpenseRequest): Promise<Expense>
  moveExpense(id: string, targetProfile: Profile): Promise<Expense>
  deleteExpense(id: string): Promise<void>
  payInstallment(id: string, number: number): Promise<Expense>
  unpayInstallment(id: string, number: number): Promise<Expense>
  monthlyHistory(from: string, to: string): Promise<MonthPoint[]>
  monthDistribution(month: string): Promise<MonthDistribution>
  monthlyPlan(month: string): Promise<MonthlyPlan>
  setMonthlyPlan(month: string, request: PlanRequest): Promise<MonthlyPlan>
  repeatPreviousPlan(month: string): Promise<MonthlyPlan>
  deleteMonthlyPlan(month: string): Promise<void>
  listIncomes(month: string): Promise<Income[]>
  createIncome(request: IncomeRequest): Promise<Income>
  updateIncome(id: string, request: IncomeRequest): Promise<Income>
  deleteIncome(id: string): Promise<void>
}

export function configuration(accessToken: string, profile: Profile = 'PERSONAL') {
  return new Configuration({
    basePath: apiBasePath,
    accessToken,
    middleware:
      profile === 'PERSONAL'
        ? []
        : [
            {
              pre: async ({ url, init }) => {
                const target = new URL(url, window.location.origin)
                target.searchParams.set('profile', profile)
                return { url: url.startsWith('http') ? target.toString() : `${target.pathname}${target.search}`, init }
              },
            },
          ],
  })
}

export function apiExpensesGateway(session: AuthSession, profile: Profile = 'PERSONAL'): ExpensesGateway {
  const expenses = <T>(call: (api: ExpensesApi) => Promise<T>) =>
    session.authorized((token) => call(new ExpensesApi(configuration(token, profile))))
  const categories = <T>(call: (api: CategoriesApi) => Promise<T>) =>
    session.authorized((token) => call(new CategoriesApi(configuration(token, profile))))
  const cards = <T>(call: (api: CardsApi) => Promise<T>) =>
    session.authorized((token) => call(new CardsApi(configuration(token, profile))))
  const plans = <T>(call: (api: PlansApi) => Promise<T>) =>
    session.authorized((token) => call(new PlansApi(configuration(token, profile))))
  const incomes = <T>(call: (api: IncomesApi) => Promise<T>) =>
    session.authorized((token) => call(new IncomesApi(configuration(token, profile))))
  return {
    listExpenses: (month, filters) => expenses((api) => api.listExpenses({ month, ...filters })),
    monthlySummary: (month) =>
      session.authorized((token) => new SummariesApi(configuration(token, profile)).getMonthlySummary({ month })),
    accountBalance: () =>
      session.authorized((token) => new AccountBalanceApi(configuration(token, profile)).getAccountBalance()),
    startAccountBalance: (request) =>
      session.authorized((token) =>
        new AccountBalanceApi(configuration(token, profile)).startAccountBalance({ startAccountBalanceRequest: request }),
      ),
    markIncomeReceived: (id) => incomes((api) => api.markIncomeReceived({ id })),
    salaryDays: () => session.authorized((token) => new SalaryDaysApi(configuration(token, profile)).getSalaryDays()),
    setSalaryDays: (days) =>
      session.authorized((token) =>
        new SalaryDaysApi(configuration(token, profile)).setSalaryDays({ setSalaryDaysRequest: { days } }),
      ),
    listCategories: (includeArchived, kind = 'EXPENSE') => categories((api) => api.listCategories({ includeArchived, kind })),
    listCards: (includeArchived) => cards((api) => api.listCards({ includeArchived })),
    createCard: (request) => cards((api) => api.createCard({ cardRequest: request })),
    updateCard: (id, request) => cards((api) => api.updateCard({ id, cardRequest: request })),
    archiveCard: (id) => cards((api) => api.archiveCard({ id })),
    unarchiveCard: (id) => cards((api) => api.unarchiveCard({ id })),
    listCardInvoices: () => cards((api) => api.listCardInvoices()),
    getCardInvoice: (id, month) => cards((api) => api.getCardInvoice({ id, month })),
    payCardInvoice: (id, month) => cards((api) => api.payCardInvoice({ id, month })),
    unpayCardInvoice: (id, month) => cards((api) => api.unpayCardInvoice({ id, month })),
    categorySpending: (month) => categories((api) => api.listCategorySpending({ month })),
    categoryComparison: (month) => categories((api) => api.getCategoryComparison({ month })),
    installmentSchedule: (months) =>
      session.authorized((token) => new InstallmentsApi(configuration(token, profile)).getInstallmentSchedule({ months })),
    createCategory: (request) => categories((api) => api.createCategory({ categoryRequest: request })),
    updateCategory: (id, request) => categories((api) => api.updateCategory({ id, categoryRequest: request })),
    archiveCategory: (id) => categories((api) => api.archiveCategory({ id })),
    unarchiveCategory: (id) => categories((api) => api.unarchiveCategory({ id })),
    deleteCategory: (id, moveExpensesTo) => categories((api) => api.deleteCategory({ id, moveExpensesTo })),
    createExpense: (request) => expenses((api) => api.createExpense({ expenseRequest: request })),
    updateExpense: (id, request) => expenses((api) => api.updateExpense({ id, expenseRequest: request })),
    moveExpense: (id, targetProfile) =>
      expenses((api) => api.moveExpense({ id, moveExpenseRequest: { targetProfile } })),
    deleteExpense: (id) => expenses((api) => api.deleteExpense({ id })),
    payInstallment: (id, number) => expenses((api) => api.payInstallment({ id, number })),
    unpayInstallment: (id, number) => expenses((api) => api.unpayInstallment({ id, number })),
    monthlyHistory: (from, to) =>
      session.authorized((token) => new HistoryApi(configuration(token, profile)).listMonthlyHistory({ from, to })),
    monthDistribution: (month) =>
      session.authorized((token) => new HistoryApi(configuration(token, profile)).getMonthDistribution({ month })),
    monthlyPlan: (month) => plans((api) => api.getMonthlyPlan({ month })),
    setMonthlyPlan: (month, request) => plans((api) => api.setMonthlyPlan({ month, planRequest: request })),
    repeatPreviousPlan: (month) => plans((api) => api.repeatPreviousPlan({ month })),
    deleteMonthlyPlan: (month) => plans((api) => api.deleteMonthlyPlan({ month })),
    listIncomes: (month) => incomes((api) => api.listIncomes({ month })),
    createIncome: (request) => incomes((api) => api.createIncome({ incomeRequest: request })),
    updateIncome: (id, request) => incomes((api) => api.updateIncome({ id, incomeRequest: request })),
    deleteIncome: (id) => incomes((api) => api.deleteIncome({ id })),
  }
}

export const ExpensesGatewayContext = createContext<ExpensesGateway | null>(null)

export function useExpensesGateway(): ExpensesGateway {
  const provided = use(ExpensesGatewayContext)
  const session = useAuthSession()
  const profile = useActiveProfile()
  return useMemo(() => provided ?? apiExpensesGateway(session, profile), [provided, session, profile])
}
