import type { MonthlyExpense } from '@spendly/api-client'
import { buildCsv, type CsvCell } from '../../lib/csv'
import { formatDate } from '../../lib/dates'
import { formatCents } from '../../lib/money'
import { budgetGroupLabels } from '../categories/categoryAppearance'
import { cardLabel } from '../cards/cardLabels'
import { paymentMethodLabels } from './expenseLabels'

export const expensesCsvColumns = [
  'Data',
  'Descrição',
  'Categoria',
  'Grupo 50/30/20',
  'Forma de pagamento',
  'Cartão',
  'Parcela',
  'Valor total',
  'Valor do mês',
  'Vencimento',
  'Status',
  'Registrado por',
  'Pago por',
  'Observação',
]

function row({ expense, installment }: MonthlyExpense): CsvCell[] {
  return [
    formatDate(expense.date),
    expense.description,
    expense.category.name,
    budgetGroupLabels[expense.category.budgetGroup],
    paymentMethodLabels[expense.paymentMethod],
    expense.card ? cardLabel(expense.card) : undefined,
    `${installment.number}/${expense.installmentCount}`,
    formatCents(expense.amountCents),
    formatCents(installment.amountCents),
    formatDate(installment.dueDate),
    installment.paid ? 'Paga' : 'Pendente',
    expense.registeredBy.name,
    expense.paidBy.name,
    expense.note,
  ]
}

export function expensesToCsv(rows: MonthlyExpense[]): string {
  const sorted = [...rows].sort((a, b) => a.expense.date.getTime() - b.expense.date.getTime())
  return buildCsv(expensesCsvColumns, sorted.map(row))
}

export function expensesCsvFileName(month: string, profile: 'PERSONAL' | 'COUPLE'): string {
  return `spendly-${month}-${profile === 'COUPLE' ? 'casal' : 'pessoal'}.csv`
}
