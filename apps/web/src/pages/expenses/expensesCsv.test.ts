import { describe, expect, it } from 'vitest'
import { expense, monthly, nubank, tvInstallments } from '../../test/fakeExpenses'
import { expensesCsvColumns, expensesCsvFileName, expensesToCsv } from './expensesCsv'

describe('expensesToCsv', () => {
  it('escreve cabeçalho, datas dd/mm/aaaa, vírgula decimal e uma linha por parcela do mês', () => {
    const lines = expensesToCsv([monthly(tvInstallments, 3), monthly(expense({ note: 'feira; fixa' }))]).split('\r\n')
    expect(lines[0]).toBe(`\uFEFF${expensesCsvColumns.join(';')}`)
    expect(lines[1]).toBe('20/10/2026;Televisão;Transporte;Necessidades;Crédito;;3 de 3;3.000,00;1.000,00;20/12/2026;Pendente;Ana;Gildo;')
    expect(lines[2]).toBe('05/12/2026;Mercado;Alimentação;Necessidades;Pix;;À vista;234,50;234,50;05/12/2026;Pendente;Gildo;Gildo;"feira; fixa"')
  })

  it('ordena por data da compra e traz o cartão', () => {
    const csv = expensesToCsv([
      monthly(expense({ id: 'b', description: 'Depois', date: new Date(2026, 11, 20) })),
      monthly(expense({ id: 'a', description: 'Antes', date: new Date(2026, 11, 2), paymentMethod: 'CREDIT', card: nubank })),
    ])
    const [, first, second] = csv.split('\r\n')
    expect(first).toContain(';Antes;')
    expect(first).toContain('Nubank •••• 1234')
    expect(second).toContain(';Depois;')
  })

  it('não deixa a descrição virar fórmula', () => {
    const csv = expensesToCsv([monthly(expense({ description: '=1+1' }))])
    expect(csv).toContain(";'=1+1;")
  })

  it('neutraliza também observação e nomes vindos do usuário', () => {
    const csv = expensesToCsv([monthly(expense({ note: '@cmd', registeredBy: { id: 'u', name: '=x' } }))])
    expect(csv).toContain(";'=x;")
    expect(csv).toContain(";'@cmd")
  })

  it('nomeia o arquivo pelo mês e perfil', () => {
    expect(expensesCsvFileName('2026-12', 'COUPLE')).toBe('spendly-2026-12-casal.csv')
    expect(expensesCsvFileName('2026-12', 'PERSONAL')).toBe('spendly-2026-12-pessoal.csv')
  })
})
