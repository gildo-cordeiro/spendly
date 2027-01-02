import type { Card, CategoryComparison, InstallmentSchedule, MonthDistribution, MonthPoint, Category, Expense, Income, MonthlyExpense, MonthlyPlan, MonthlySummary } from '@spendly/api-client'
import { vi } from 'vitest'
import type { ExpensesGateway } from '../pages/expenses/expensesGateway'

export const food: Category = {
  id: 'c-food',
  kind: 'EXPENSE',
  name: 'Alimentação',
  icon: 'restaurant',
  color: 'blue',
  budgetGroup: 'NEEDS',
  archived: false,
}

export const nubank: Card = {
  id: 'card-nubank',
  name: 'Nubank',
  brand: 'MASTERCARD',
  lastDigits: '1234',
  color: '#5275D8',
  closingDay: 25,
  dueDay: 5,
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
    firstInstallmentNumber: 1,
    recurring: false,
    installments: [{ number: 1, amountCents: 23450, dueDate: new Date(2026, 11, 5), paid: false }],
    registeredBy: { id: 'u-1', name: 'Gildo' },
    paidBy: { id: 'u-1', name: 'Gildo' },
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
  recurring: false,
  installments: [
    { number: 1, amountCents: 100000, dueDate: new Date(2026, 9, 20), paid: true },
    { number: 2, amountCents: 100000, dueDate: new Date(2026, 10, 20), paid: true },
    { number: 3, amountCents: 100000, dueDate: new Date(2026, 11, 20), paid: false },
  ],
  registeredBy: { id: 'u-2', name: 'Ana' },
})

const noShares = { spentBasisPoints: 0, upcomingInstallmentsBasisPoints: 0, upcomingFixedBasisPoints: 0, transfersBasisPoints: 0, balanceBasisPoints: 0 }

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
    byRegistrant: [],
    nextMonthInstallments: { totalCents: 0, purchases: [] },
    nextMonthRecurring: { totalCents: 0, items: [] },
    committedCents: 0,
    transfersCents: 0,
    spendableSetupPending: false,
    forecast: { incomeCents: 0, transfersCents: 0, spentCents: 0, upcomingInstallmentsCents: 0, upcomingFixedCents: 0, balanceCents: 0, upcomingTotalCents: 0, dailyTotals: [], shares: noShares, periods: [], overdueCents: 0, upcoming: [] },
    ...overrides,
  }
}


export const salary: Income = {
  id: 'i-1',
  recurring: false,
  description: 'Salário',
  amountCents: 500000,
  date: new Date(2026, 11, 5),
  referenceMonth: '2026-12',
  createdAt: new Date(2026, 11, 5),
}

export function monthPoint(overrides: Partial<MonthPoint> = {}): MonthPoint {
  return { month: '2026-12', expensesCents: 123456, paidCents: 23456, incomeCents: 500000, goalTransfersCents: 0, balanceCents: 376544, ...overrides }
}

export function emptyComparison(month: string): CategoryComparison {
  const [year, value] = month.split('-').map(Number)
  const previous = new Date(Date.UTC(year, value - 2, 1))
  return {
    month,
    previousMonth: `${previous.getUTCFullYear()}-${String(previous.getUTCMonth() + 1).padStart(2, '0')}`,
    totalCents: 0,
    previousTotalCents: 0,
    differenceCents: 0,
    items: [],
  }
}

export function installmentSchedule(overrides: Partial<InstallmentSchedule> = {}): InstallmentSchedule {
  const item = (expenseId: string, description: string, cardId: string | undefined, number: number, amountCents: number, month: number, last: boolean) => ({
    expenseId,
    description,
    category: food,
    cardId,
    number,
    installmentCount: 2,
    amountCents,
    dueDate: new Date(2027, month, 10),
    paid: false,
    last,
  })
  return {
    from: '2027-01',
    cards: [nubank],
    months: [
      {
        month: '2027-01',
        totalCents: 35000,
        pendingCents: 35000,
        endingCents: 0,
        endingCount: 0,
        byCard: [
          { cardId: nubank.id, totalCents: 30000, pendingCents: 30000, endingCents: 0, endingCount: 0 },
          { cardId: undefined, totalCents: 5000, pendingCents: 5000, endingCents: 0, endingCount: 0 },
        ],
        items: [item('e1', 'Celular', nubank.id, 1, 30000, 0, false), item('e2', 'Cadeira', undefined, 1, 5000, 0, false)],
      },
      {
        month: '2027-02',
        totalCents: 25000,
        pendingCents: 25000,
        endingCents: 25000,
        endingCount: 2,
        byCard: [
          { cardId: nubank.id, totalCents: 20000, pendingCents: 20000, endingCents: 20000, endingCount: 1 },
          { cardId: undefined, totalCents: 5000, pendingCents: 5000, endingCents: 5000, endingCount: 1 },
        ],
        items: [item('e1', 'Celular', nubank.id, 2, 20000, 1, true), item('e2', 'Cadeira', undefined, 2, 5000, 1, true)],
      },
      {
        month: '2027-03',
        totalCents: 0,
        pendingCents: 0,
        endingCents: 0,
        endingCount: 0,
        byCard: [],
        items: [],
      },
    ],
    purchases: [
      {
        expenseId: 'e1',
        description: 'Celular',
        category: food,
        cardId: nubank.id,
        installmentCount: 2,
        paidCount: 0,
        nextNumber: 1,
        installmentCents: 30000,
        nextDueDate: new Date(2027, 0, 10),
        remainingCents: 50000,
        lastDueDate: new Date(2027, 1, 10),
      },
      {
        expenseId: 'e2',
        description: 'Cadeira',
        category: food,
        cardId: undefined,
        installmentCount: 2,
        paidCount: 0,
        nextNumber: 1,
        installmentCents: 5000,
        nextDueDate: new Date(2027, 0, 10),
        remainingCents: 10000,
        lastDueDate: new Date(2027, 1, 10),
      },
    ],
    ...overrides,
  }
}

export function distribution(overrides: Partial<MonthDistribution> = {}): MonthDistribution {
  return {
    month: '2026-12',
    totalCents: 123456,
    byCategory: [],
    byPaymentMethod: [
      { paymentMethod: 'CREDIT', totalCents: 90000, shareBasisPoints: 7290 },
      { paymentMethod: 'PIX', totalCents: 33456, shareBasisPoints: 2710 },
    ],
    ...overrides,
  }
}

export function plan(overrides: Partial<MonthlyPlan> = {}): MonthlyPlan {
  return {
    month: '2026-12',
    incomeCents: 500000,
    spendingCeilingCents: 400000,
    unclassifiedCents: 0,
    groups: [
      { budgetGroup: 'NEEDS', basisPoints: 5000, plannedCents: 250000, usedCents: 100000, remainingCents: 150000, usedBasisPoints: 4000, status: 'ON_TRACK' },
      { budgetGroup: 'WANTS', basisPoints: 3000, plannedCents: 150000, usedCents: 165000, remainingCents: -15000, usedBasisPoints: 11000, status: 'EXCEEDED' },
      { budgetGroup: 'SAVINGS', basisPoints: 2000, plannedCents: 100000, usedCents: 0, remainingCents: 100000, usedBasisPoints: 0, status: 'ON_TRACK' },
    ],
    ...overrides,
  }
}

export const planWithoutIncome: MonthlyPlan = plan({
  incomeCents: 0,
  spendingCeilingCents: 0,
  groups: [
    { budgetGroup: 'NEEDS', basisPoints: 5000, plannedCents: 0, usedCents: 0, remainingCents: 0, usedBasisPoints: 0, status: 'ON_TRACK' },
    { budgetGroup: 'WANTS', basisPoints: 3000, plannedCents: 0, usedCents: 0, remainingCents: 0, usedBasisPoints: 0, status: 'ON_TRACK' },
    { budgetGroup: 'SAVINGS', basisPoints: 2000, plannedCents: 0, usedCents: 0, remainingCents: 0, usedBasisPoints: 0, status: 'ON_TRACK' },
  ],
})

export function fakeExpensesGateway(overrides: Partial<ExpensesGateway> = {}) {
  return {
    listExpenses: vi.fn<ExpensesGateway['listExpenses']>(async () => [monthly(expense()), monthly(tvInstallments, 3)]),
    monthlySummary: vi.fn<ExpensesGateway['monthlySummary']>(async () => summary()),
    listCategories: vi.fn<ExpensesGateway['listCategories']>(async () => [food, transport]),
    listCards: vi.fn<ExpensesGateway['listCards']>(async () => [nubank]),
    createCard: vi.fn<ExpensesGateway['createCard']>(async () => nubank),
    updateCard: vi.fn<ExpensesGateway['updateCard']>(async () => nubank),
    archiveCard: vi.fn<ExpensesGateway['archiveCard']>(async () => ({ ...nubank, archived: true })),
    unarchiveCard: vi.fn<ExpensesGateway['unarchiveCard']>(async () => nubank),
    listCardInvoices: vi.fn<ExpensesGateway['listCardInvoices']>(async () => [
      { cardId: nubank.id, month: '2027-01', dueDate: new Date(2027, 0, 5), amountCents: 184230, paid: false },
    ]),
    getCardInvoice: vi.fn<ExpensesGateway['getCardInvoice']>(async (cardId, month) => ({
      cardId,
      month,
      closingDate: new Date(2026, 11, 25),
      dueDate: new Date(2027, 0, 5),
      amountCents: 184230,
      status: 'CLOSED',
      purchases: [
        { expenseId: 'e1', description: 'Celular', date: new Date(2026, 11, 12), registeredAt: new Date(2026, 11, 20, 12), installmentNumber: 2, installmentCount: 10, amountCents: 134230, paid: false },
        { expenseId: 'e2', description: 'Mercado', date: new Date(2026, 11, 10), registeredAt: new Date(2026, 11, 28, 12), installmentNumber: 1, installmentCount: 1, amountCents: 50000, paid: false },
      ],
    })),
    payCardInvoice: vi.fn<ExpensesGateway['payCardInvoice']>(async (cardId, month) => ({ cardId, month, installmentCount: 2 })),
    unpayCardInvoice: vi.fn<ExpensesGateway['unpayCardInvoice']>(async (cardId, month) => ({ cardId, month, installmentCount: 2 })),
    categorySpending: vi.fn<ExpensesGateway['categorySpending']>(async () => []),
    categoryComparison: vi.fn<ExpensesGateway['categoryComparison']>(async (month) => emptyComparison(month)),
    installmentSchedule: vi.fn<ExpensesGateway['installmentSchedule']>(async () => installmentSchedule()),
    createCategory: vi.fn<ExpensesGateway['createCategory']>(async () => food),
    updateCategory: vi.fn<ExpensesGateway['updateCategory']>(async () => food),
    archiveCategory: vi.fn<ExpensesGateway['archiveCategory']>(async () => ({ ...food, archived: true })),
    unarchiveCategory: vi.fn<ExpensesGateway['unarchiveCategory']>(async () => food),
    deleteCategory: vi.fn<ExpensesGateway['deleteCategory']>(async () => undefined),
    createExpense: vi.fn<ExpensesGateway['createExpense']>(async () => expense()),
    updateExpense: vi.fn<ExpensesGateway['updateExpense']>(async () => expense()),
    moveExpense: vi.fn<ExpensesGateway['moveExpense']>(async () => expense()),
    deleteExpense: vi.fn<ExpensesGateway['deleteExpense']>(async () => undefined),
    payInstallment: vi.fn<ExpensesGateway['payInstallment']>(async () => expense()),
    unpayInstallment: vi.fn<ExpensesGateway['unpayInstallment']>(async () => expense()),
    monthlyHistory: vi.fn<ExpensesGateway['monthlyHistory']>(async (_from, to) => [monthPoint({ month: to })]),
    monthDistribution: vi.fn<ExpensesGateway['monthDistribution']>(async () => distribution()),
    monthlyPlan: vi.fn<ExpensesGateway['monthlyPlan']>(async () => planWithoutIncome),
    setMonthlyPlan: vi.fn<ExpensesGateway['setMonthlyPlan']>(async () => plan()),
    repeatPreviousPlan: vi.fn<ExpensesGateway['repeatPreviousPlan']>(async () => plan()),
    deleteMonthlyPlan: vi.fn<ExpensesGateway['deleteMonthlyPlan']>(async () => undefined),
    listIncomes: vi.fn<ExpensesGateway['listIncomes']>(async () => []),
    accountBalance: vi.fn<ExpensesGateway['accountBalance']>(async () => ({ configured: false, futureIncomes: [] })),
    startAccountBalance: vi.fn<ExpensesGateway['startAccountBalance']>(async () => ({ configured: true, futureIncomes: [] })),
    salaryDays: vi.fn<ExpensesGateway['salaryDays']>(async () => ({ days: [15, 30], suggestions: [] })),
    setSalaryDays: vi.fn<ExpensesGateway['setSalaryDays']>(async (days) => ({ days, suggestions: [] })),
    markIncomeReceived: vi.fn<ExpensesGateway['markIncomeReceived']>(async () => salary),
    createIncome: vi.fn<ExpensesGateway['createIncome']>(async () => salary),
    updateIncome: vi.fn<ExpensesGateway['updateIncome']>(async () => salary),
    deleteIncome: vi.fn<ExpensesGateway['deleteIncome']>(async () => undefined),
    ...overrides,
  }
}
