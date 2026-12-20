import { describe, expect, it } from 'vitest'
import { formatShare, shareWidth } from './share'

describe('formatShare', () => {
  it('formata pontos-base como percentual sem zeros sobrando', () => {
    expect(formatShare(10000)).toBe('100%')
    expect(formatShare(1250)).toBe('12,5%')
    expect(formatShare(3333)).toBe('33,33%')
    expect(formatShare(7)).toBe('0,07%')
    expect(formatShare(0)).toBe('0%')
  })

  it('mostra um traço para valores fora de 0 a 10000', () => {
    expect(formatShare(-1)).toBe('—')
    expect(formatShare(10001)).toBe('—')
    expect(formatShare(1.5)).toBe('—')
  })
})

describe('shareWidth', () => {
  it('converte pontos-base em largura percentual', () => {
    expect(shareWidth(2500)).toBe('25%')
    expect(shareWidth(1)).toBe('0.01%')
    expect(shareWidth(12000)).toBe('0%')
  })
})
