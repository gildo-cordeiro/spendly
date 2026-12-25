import type { MonthlyExpense } from '@spendly/api-client'
import { buildCsv, type CsvCell, rawCell } from '../../lib/csv'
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

const money = (cents: number) => rawCell(formatCents(cents))

function row({ expense, installment }: MonthlyExpense): CsvCell[] {
  return [
    formatDate(expense.date),
    expense.description,
    expense.category.name,
    budgetGroupLabels[expense.category.budgetGroup],
    paymentMethodLabels[expense.paymentMethod],
    expense.card ? cardLabel(expense.card) : undefined,
    expense.installmentCount === 1 ? 'À vista' : `${installment.number} de ${expense.installmentCount}`,
    money(expense.amountCents),
    money(installment.amountCents),
    formatDate(installment.dueDate),
    installment.paid ? 'Paga' : 'Pendente',
    expense.registeredBy.name,
    expense.paidBy.name,
    expense.note,
  ]
}

export function expensesToCsv(rows: MonthlyExpense[]): string {
  const sorted = [...rows].sort((a, b) => a.expense.date.getTime() - b.expense.date.getTime() || a.expense.description.localeCompare(b.expense.description, 'pt-BR') || a.installment.number - b.installment.number)
  return buildCsv(expensesCsvColumns, sorted.map(row))
}

export function expensesCsvFileName(month: string, profile: 'PERSONAL' | 'COUPLE'): string {
  return `spendly-${month}-${profile === 'COUPLE' ? 'casal' : 'pessoal'}.csv`
}
