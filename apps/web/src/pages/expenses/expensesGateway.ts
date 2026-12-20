import {
  type Category,
  type CategoryRequest,
  type CategorySpending,
  CategoriesApi,
  Configuration,
  type Expense,
  type ExpensePaymentMethodEnum,
  type ExpenseRequest,
  type ExpenseScopeEnum,
  ExpensesApi,
  type MonthlyExpense,
  type MonthlySummary,
  SummariesApi,
} from '@spendly/api-client'
import { createContext, use, useMemo } from 'react'
import { apiBasePath } from '../../api/apiClient'
import { useAuthSession } from '../../auth/authContext'
import type { AuthSession } from '../../auth/authSession'

export type PaymentMethod = ExpensePaymentMethodEnum
export type ExpenseScope = ExpenseScopeEnum

export type ExpenseFilters = {
  categoryId?: string
  paymentMethod?: PaymentMethod
  scope?: ExpenseScope
}

export type ExpensesGateway = {
  listExpenses(month: string, filters: ExpenseFilters): Promise<MonthlyExpense[]>
  monthlySummary(month: string, scope: ExpenseScope | undefined): Promise<MonthlySummary>
  listCategories(includeArchived?: boolean): Promise<Category[]>
  categorySpending(month: string): Promise<CategorySpending[]>
  createCategory(request: CategoryRequest): Promise<Category>
  updateCategory(id: string, request: CategoryRequest): Promise<Category>
  archiveCategory(id: string): Promise<Category>
  unarchiveCategory(id: string): Promise<Category>
  deleteCategory(id: string, moveExpensesTo?: string): Promise<void>
  createExpense(request: ExpenseRequest): Promise<Expense>
  updateExpense(id: string, request: ExpenseRequest): Promise<Expense>
  deleteExpense(id: string): Promise<void>
  payInstallment(id: string, number: number): Promise<Expense>
  unpayInstallment(id: string, number: number): Promise<Expense>
}

function configuration(accessToken: string) {
  return new Configuration({ basePath: apiBasePath, accessToken })
}

export function apiExpensesGateway(session: AuthSession): ExpensesGateway {
  const expenses = <T>(call: (api: ExpensesApi) => Promise<T>) =>
    session.authorized((token) => call(new ExpensesApi(configuration(token))))
  const categories = <T>(call: (api: CategoriesApi) => Promise<T>) =>
    session.authorized((token) => call(new CategoriesApi(configuration(token))))
  return {
    listExpenses: (month, filters) => expenses((api) => api.listExpenses({ month, ...filters })),
    monthlySummary: (month, scope) =>
      session.authorized((token) => new SummariesApi(configuration(token)).getMonthlySummary({ month, scope })),
    listCategories: (includeArchived) => categories((api) => api.listCategories({ includeArchived })),
    categorySpending: (month) => categories((api) => api.listCategorySpending({ month })),
    createCategory: (request) => categories((api) => api.createCategory({ categoryRequest: request })),
    updateCategory: (id, request) => categories((api) => api.updateCategory({ id, categoryRequest: request })),
    archiveCategory: (id) => categories((api) => api.archiveCategory({ id })),
    unarchiveCategory: (id) => categories((api) => api.unarchiveCategory({ id })),
    deleteCategory: (id, moveExpensesTo) => categories((api) => api.deleteCategory({ id, moveExpensesTo })),
    createExpense: (request) => expenses((api) => api.createExpense({ expenseRequest: request })),
    updateExpense: (id, request) => expenses((api) => api.updateExpense({ id, expenseRequest: request })),
    deleteExpense: (id) => expenses((api) => api.deleteExpense({ id })),
    payInstallment: (id, number) => expenses((api) => api.payInstallment({ id, number })),
    unpayInstallment: (id, number) => expenses((api) => api.unpayInstallment({ id, number })),
  }
}

export const ExpensesGatewayContext = createContext<ExpensesGateway | null>(null)

export function useExpensesGateway(): ExpensesGateway {
  const provided = use(ExpensesGatewayContext)
  const session = useAuthSession()
  return useMemo(() => provided ?? apiExpensesGateway(session), [provided, session])
}
