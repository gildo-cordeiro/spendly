import {
  type Category,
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
  listCategories(): Promise<Category[]>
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
  return {
    listExpenses: (month, filters) => expenses((api) => api.listExpenses({ month, ...filters })),
    monthlySummary: (month, scope) =>
      session.authorized((token) => new SummariesApi(configuration(token)).getMonthlySummary({ month, scope })),
    listCategories: () => session.authorized((token) => new CategoriesApi(configuration(token)).listCategories()),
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
