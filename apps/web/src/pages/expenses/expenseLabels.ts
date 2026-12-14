import type { ExpenseScope, PaymentMethod } from './expensesGateway'

export const paymentMethodLabels: Record<PaymentMethod, string> = {
  CREDIT: 'Crédito',
  DEBIT: 'Débito',
  PIX: 'Pix',
  CASH: 'Dinheiro',
  OTHER: 'Outros',
}

export const scopeLabels: Record<ExpenseScope, string> = {
  PERSONAL: 'Pessoal',
  SHARED: 'Compartilhada',
}

export const paymentMethodOptions = Object.entries(paymentMethodLabels).map(([value, label]) => ({ value, label }))
export const scopeOptions = Object.entries(scopeLabels).map(([value, label]) => ({ value, label }))

export function isPaymentMethod(value: string): value is PaymentMethod {
  return value in paymentMethodLabels
}

export function isScope(value: string): value is ExpenseScope {
  return value in scopeLabels
}
