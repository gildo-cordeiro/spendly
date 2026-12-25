import { describe, expect, it } from 'vitest'
import { buildCsv, csvCell, rawCell } from './csv'

describe('csv', () => {
  it('prefixa texto que o Excel executaria como fórmula', () => {
    for (const text of ['=SOMA(A1)', '+1', '-2', '@cmd', '\tx']) {
      expect(csvCell(text)).toBe(`'${text}`)
    }
  })

  it('não altera texto comum nem números já formatados', () => {
    expect(csvCell('Mercado')).toBe('Mercado')
    expect(csvCell(rawCell('-212,40'))).toBe('-212,40')
    expect(csvCell(undefined)).toBe('')
  })

  it('cita células com separador, aspas ou quebra de linha', () => {
    expect(csvCell('a;b')).toBe('"a;b"')
    expect(csvCell('diz "oi"')).toBe('"diz ""oi"""')
    expect(csvCell('linha 1\nlinha 2')).toBe('"linha 1\nlinha 2"')
  })

  it('gera BOM, separador ponto e vírgula e quebras CRLF', () => {
    expect(buildCsv(['A', 'B'], [['x', rawCell('1,50')]])).toBe('\uFEFFA;B\r\nx;1,50\r\n')
  })
})
