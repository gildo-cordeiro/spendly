import type { Card } from '@spendly/api-client'

export const cardBrandLabels: Record<Card['brand'], string> = {
  VISA: 'Visa',
  MASTERCARD: 'Mastercard',
  ELO: 'Elo',
  AMEX: 'American Express',
  HIPERCARD: 'Hipercard',
  OTHER: 'Outra',
}

export const cardBrandOptions = Object.entries(cardBrandLabels).map(([value, label]) => ({ value, label }))

export function isCardBrand(value: string): value is Card['brand'] {
  return value in cardBrandLabels
}

export function cardLabel(card: Card) {
  return card.lastDigits ? `${card.name} •••• ${card.lastDigits}` : card.name
}
