import { describe, expect, it } from 'vitest'
import { addMonths, currentReferenceMonth, formatReferenceMonth, isReferenceMonth } from './referenceMonth'

describe('referenceMonth', () => {
  it('vira o ano nas duas direções', () => {
    expect(addMonths('2026-12', 1)).toBe('2027-01')
    expect(addMonths('2027-01', -1)).toBe('2026-12')
    expect(addMonths('2026-03', -15)).toBe('2024-12')
  })

  it('valida o formato da API', () => {
    expect(isReferenceMonth('2026-03')).toBe(true)
    expect(isReferenceMonth('2026-13')).toBe(false)
    expect(isReferenceMonth('2026-3')).toBe(false)
  })

  it('tem rótulo em pt-BR', () => {
    expect(formatReferenceMonth('2026-03')).toBe('Março de 2026')
  })
})

describe('currentReferenceMonth', () => {
  it('usa o fuso de Fortaleza na virada do mês', () => {
    expect(currentReferenceMonth(new Date('2027-01-01T02:59:00Z'))).toBe('2026-12')
    expect(currentReferenceMonth(new Date('2027-01-01T03:00:00Z'))).toBe('2027-01')
  })
})
