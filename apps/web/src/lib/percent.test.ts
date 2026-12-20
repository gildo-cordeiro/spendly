import { describe, expect, it } from 'vitest'
import { parsePercentBasisPoints, percentFieldText } from './percent'

describe('parsePercentBasisPoints', () => {
  it('converte percentuais digitados em pontos-base', () => {
    expect(parsePercentBasisPoints('50')).toBe(5000)
    expect(parsePercentBasisPoints('12,5')).toBe(1250)
    expect(parsePercentBasisPoints('12.55')).toBe(1255)
    expect(parsePercentBasisPoints(' 100 ')).toBe(10000)
    expect(parsePercentBasisPoints('0')).toBe(0)
  })

  it('rejeita texto que não é percentual', () => {
    for (const text of ['', 'abc', '1,234', '1000', '-5']) expect(parsePercentBasisPoints(text)).toBeNull()
  })
})

describe('percentFieldText', () => {
  it('mostra pontos-base como percentual de campo', () => {
    expect(percentFieldText(5000)).toBe('50')
    expect(percentFieldText(1250)).toBe('12,5')
    expect(percentFieldText(1255)).toBe('12,55')
    expect(percentFieldText(0)).toBe('0')
  })
})
