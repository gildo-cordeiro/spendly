import { describe, expect, it } from 'vitest'
import { formatBrl, formatCents, parseCents } from './money'

const nbsp = ' '

describe('money', () => {
  it('formata centavos no padrão brasileiro', () => {
    expect(formatCents(0)).toBe('0,00')
    expect(formatCents(5)).toBe('0,05')
    expect(formatCents(123456)).toBe('1.234,56')
    expect(formatCents(-1999)).toBe('-19,99')
  })

  it('recusa valor que não é inteiro', () => {
    expect(() => formatCents(12.5)).toThrow(RangeError)
  })

  it('formata como moeda', () => {
    expect(formatBrl(123456)).toBe(`R$${nbsp}1.234,56`)
  })

  it('lê só os dígitos como centavos', () => {
    expect(parseCents('R$ 12,34')).toBe(1234)
    expect(parseCents('00a1,5')).toBe(15)
    expect(parseCents('')).toBeNull()
    expect(parseCents('9999999999999')).toBe(99999999999)
  })
})
