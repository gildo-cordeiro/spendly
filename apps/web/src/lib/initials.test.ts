import { describe, expect, it } from 'vitest'
import { initials } from './initials'

describe('initials', () => {
  it('usa a primeira letra do primeiro e do último nome', () => {
    expect(initials('Gildo da Silva Cordeiro')).toBe('GC')
  })

  it('usa uma letra quando há um só nome', () => {
    expect(initials('  ana ')).toBe('A')
  })

  it('mantém acentos e ignora espaços extras', () => {
    expect(initials('élio   óscar')).toBe('ÉÓ')
  })

  it('devolve vazio sem nome', () => {
    expect(initials('   ')).toBe('')
  })
})
