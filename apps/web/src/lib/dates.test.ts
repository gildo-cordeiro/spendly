import { describe, expect, it } from 'vitest'
import { formatDate, fromIsoDate, toIsoDate, todayIsoDate } from './dates'

describe('datas', () => {
  it('lê e escreve o formato do contrato no dia local', () => {
    const date = fromIsoDate('2026-12-05')

    expect(date?.getDate()).toBe(5)
    expect(date && toIsoDate(date)).toBe('2026-12-05')
    expect(date && formatDate(date)).toBe('05/12/2026')
  })

  it('recusa datas inexistentes ou fora do formato', () => {
    expect(fromIsoDate('2026-02-30')).toBeNull()
    expect(fromIsoDate('05/12/2026')).toBeNull()
  })

  it('usa o fuso do produto para o dia de hoje', () => {
    expect(todayIsoDate(new Date('2026-12-15T02:00:00Z'))).toBe('2026-12-14')
  })
})
