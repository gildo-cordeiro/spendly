import type { PaymentMethod } from './expensesGateway'

export const paymentMethodLabels: Record<PaymentMethod, string> = {
  CREDIT: 'Crédito',
  DEBIT: 'Débito',
  PIX: 'Pix',
  CASH: 'Dinheiro',
  OTHER: 'Outros',
}

export const paymentMethodOptions = Object.entries(paymentMethodLabels).map(([value, label]) => ({ value, label }))

export function isPaymentMethod(value: string): value is PaymentMethod {
  return value in paymentMethodLabels
}
