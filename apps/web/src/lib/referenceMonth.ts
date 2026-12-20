import { productTimeZone } from './dates'

/** Mês de referência no formato `YYYY-MM` do contrato da API. */
export type ReferenceMonth = string

const pattern = /^(\d{4})-(0[1-9]|1[0-2])$/
const monthName = new Intl.DateTimeFormat('pt-BR', { month: 'long', timeZone: 'UTC' })

export function isReferenceMonth(value: string): boolean {
  return pattern.test(value)
}

export function referenceMonthParts(month: ReferenceMonth): [year: number, month: number] {
  const match = pattern.exec(month)
  if (!match) {
    throw new RangeError(`Mês de referência inválido: ${month}`)
  }
  return [Number(match[1]), Number(match[2])]
}

/** Ano e mês (1 a 12) como `YYYY-MM`. */
export function referenceMonthOf(year: number, month: number): ReferenceMonth {
  return `${year}-${String(month).padStart(2, '0')}`
}

export function addMonths(month: ReferenceMonth, amount: number): ReferenceMonth {
  const [year, value] = referenceMonthParts(month)
  const index = year * 12 + (value - 1) + amount
  return referenceMonthOf(Math.floor(index / 12), (index % 12) + 1)
}

/** "2026-12" vira "Dezembro de 2026". */
export function formatReferenceMonth(month: ReferenceMonth): string {
  const [year, value] = referenceMonthParts(month)
  const name = monthName.format(new Date(Date.UTC(year, value - 1, 1)))
  return `${name.charAt(0).toUpperCase()}${name.slice(1)} de ${year}`
}

const yearMonthInZone = new Intl.DateTimeFormat('en-CA', {
  timeZone: productTimeZone,
  year: 'numeric',
  month: '2-digit',
})

/**
 * Mês corrente no fuso padrão do produto, só para a seleção inicial da interface;
 * totais e resumos usam o mês que a API devolve.
 */
export function currentReferenceMonth(now: Date = new Date()): ReferenceMonth {
  return yearMonthInZone.format(now).slice(0, 7)
}
