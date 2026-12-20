import type { Category, Expense, MonthlyExpense, MonthlySummary } from '@spendly/api-client'
import { vi } from 'vitest'
import type { ExpensesGateway } from '../pages/expenses/expensesGateway'

export const food: Category = {
  id: 'c-food',
  name: 'Alimentação',
  icon: 'restaurant',
  color: 'blue',
  budgetGroup: 'NEEDS',
  archived: false,
}

export const transport: Category = { ...food, id: 'c-transport', name: 'Transporte', icon: 'directions_bus' }

export function expense(overrides: Partial<Expense> = {}): Expense {
  return {
    id: 'e-1',
    description: 'Mercado',
    amountCents: 23450,
    category: food,
    paymentMethod: 'PIX',
    date: new Date(2026, 11, 5),
    installmentCount: 1,
    installments: [{ number: 1, amountCents: 23450, dueDate: new Date(2026, 11, 5), paid: false }],
    registeredBy: { id: 'u-1', name: 'Gildo' },
    scope: 'PERSONAL',
    createdAt: new Date(2026, 11, 5),
    ...overrides,
  }
}

export function monthly(item: Expense, number = 1): MonthlyExpense {
  const installment = item.installments.find((candidate) => candidate.number === number)
  if (!installment) throw new Error(`Parcela ${number} inexistente`)
  return { expense: item, installment }
}

export const tvInstallments = expense({
  id: 'e-2',
  description: 'Televisão',
  amountCents: 300000,
  category: transport,
  paymentMethod: 'CREDIT',
  date: new Date(2026, 9, 20),
  installmentCount: 3,
  installments: [
    { number: 1, amountCents: 100000, dueDate: new Date(2026, 9, 20), paid: true },
    { number: 2, amountCents: 100000, dueDate: new Date(2026, 10, 20), paid: true },
    { number: 3, amountCents: 100000, dueDate: new Date(2026, 11, 20), paid: false },
  ],
  registeredBy: { id: 'u-2', name: 'Ana' },
  scope: 'SHARED',
})

export function summary(overrides: Partial<MonthlySummary> = {}): MonthlySummary {
  return {
    month: '2026-12',
    previousMonth: '2026-11',
    nextMonth: '2027-01',
    totalCents: 123456,
    paidCents: 23456,
    pendingCents: 100000,
    byBudgetGroup: [],
    byCategory: [],
    upcomingInstallments: [],
    ...overrides,
  }
}

export function fakeExpensesGateway(overrides: Partial<ExpensesGateway> = {}) {
  return {
    listExpenses: vi.fn<ExpensesGateway['listExpenses']>(async () => [monthly(expense()), monthly(tvInstallments, 3)]),
    monthlySummary: vi.fn<ExpensesGateway['monthlySummary']>(async () => summary()),
    listCategories: vi.fn<ExpensesGateway['listCategories']>(async () => [food, transport]),
    categorySpending: vi.fn<ExpensesGateway['categorySpending']>(async () => []),
    createCategory: vi.fn<ExpensesGateway['createCategory']>(async () => food),
    updateCategory: vi.fn<ExpensesGateway['updateCategory']>(async () => food),
    archiveCategory: vi.fn<ExpensesGateway['archiveCategory']>(async () => ({ ...food, archived: true })),
    unarchiveCategory: vi.fn<ExpensesGateway['unarchiveCategory']>(async () => food),
    deleteCategory: vi.fn<ExpensesGateway['deleteCategory']>(async () => undefined),
    createExpense: vi.fn<ExpensesGateway['createExpense']>(async () => expense()),
    updateExpense: vi.fn<ExpensesGateway['updateExpense']>(async () => expense()),
    deleteExpense: vi.fn<ExpensesGateway['deleteExpense']>(async () => undefined),
    payInstallment: vi.fn<ExpensesGateway['payInstallment']>(async () => expense()),
    unpayInstallment: vi.fn<ExpensesGateway['unpayInstallment']>(async () => expense()),
    ...overrides,
  }
}
