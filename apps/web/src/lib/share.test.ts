import { describe, expect, it } from 'vitest'
import { formatShare, formatUsage, shareWidth, usageWidth } from './share'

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

describe('formatUsage', () => {
  it('aceita uso acima de 100% e rejeita valores inválidos', () => {
    expect(formatUsage(4125)).toBe('41,25%')
    expect(formatUsage(15000)).toBe('150%')
    expect(formatUsage(0)).toBe('0%')
    expect(formatUsage(-1)).toBe('—')
    expect(formatUsage(1.5)).toBe('—')
  })
})

describe('usageWidth', () => {
  it('limita a barra a 100%', () => {
    expect(usageWidth(4125)).toBe('41.25%')
    expect(usageWidth(15000)).toBe('100%')
    expect(usageWidth(-5)).toBe('0%')
  })
})
