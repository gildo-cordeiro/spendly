import type { MonthlyExpense } from '@spendly/api-client'
import { paymentMethodLabels, scopeLabels } from './expenseLabels'

export type SortKey =
  | 'date'
  | 'description'
  | 'category'
  | 'paymentMethod'
  | 'amount'
  | 'installment'
  | 'monthlyAmount'
  | 'status'
  | 'registeredBy'
  | 'scope'

export type SortDirection = 'ascending' | 'descending'
export type Sort = { key: SortKey; direction: SortDirection }
export type StatusFilter = '' | 'paid' | 'pending'

const collator = new Intl.Collator('pt-BR', { sensitivity: 'base', numeric: true })

function compareBy(key: SortKey, a: MonthlyExpense, b: MonthlyExpense): number {
  switch (key) {
    case 'date':
      return a.expense.date.getTime() - b.expense.date.getTime()
    case 'description':
      return collator.compare(a.expense.description, b.expense.description)
    case 'category':
      return collator.compare(a.expense.category.name, b.expense.category.name)
    case 'paymentMethod':
      return collator.compare(paymentMethodLabels[a.expense.paymentMethod], paymentMethodLabels[b.expense.paymentMethod])
    case 'amount':
      return a.expense.amountCents - b.expense.amountCents
    case 'installment':
      return a.installment.number - b.installment.number || a.expense.installmentCount - b.expense.installmentCount
    case 'monthlyAmount':
      return a.installment.amountCents - b.installment.amountCents
    case 'status':
      return Number(a.installment.paid) - Number(b.installment.paid)
    case 'registeredBy':
      return collator.compare(a.expense.registeredBy.name, b.expense.registeredBy.name)
    case 'scope':
      return collator.compare(scopeLabels[a.expense.scope], scopeLabels[b.expense.scope])
  }
}

export function sortExpenses(rows: MonthlyExpense[], sort: Sort): MonthlyExpense[] {
  const sign = sort.direction === 'ascending' ? 1 : -1
  return rows.toSorted(
    (a, b) =>
      sign * compareBy(sort.key, a, b) ||
      compareBy('date', a, b) ||
      compareBy('description', a, b) ||
      collator.compare(a.expense.id, b.expense.id),
  )
}

function normalize(text: string): string {
  return text.normalize('NFD').replace(/\p{Diacritic}/gu, '').toLocaleLowerCase('pt-BR')
}

export function filterExpenses(rows: MonthlyExpense[], search: string, status: StatusFilter): MonthlyExpense[] {
  const query = normalize(search.trim())
  return rows.filter((row) => {
    if (status === 'paid' && !row.installment.paid) return false
    if (status === 'pending' && row.installment.paid) return false
    if (query === '') return true
    return [row.expense.description, row.expense.category.name, row.expense.registeredBy.name].some((text) =>
      normalize(text).includes(query),
    )
  })
}
