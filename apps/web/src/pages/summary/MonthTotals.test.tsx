import { render, screen } from '@testing-library/react'
import { describe, expect, it } from 'vitest'
import { MonthTotals } from './MonthTotals'

const totals = { totalCents: 100000, paidCents: 40000, pendingCents: 60000, availableBalanceCents: -50000 }

describe('MonthTotals', () => {
  it('mostra o saldo disponível, em destaque quando negativo', () => {
    render(<MonthTotals totals={totals} />)
    expect(screen.getByText('Saldo disponível').closest('div')?.textContent).toMatch(/-R\$\s500,00/)
  })

  it('esconde o saldo sem controle de receitas ou quando o chamador pede', () => {
    const { rerender } = render(<MonthTotals totals={{ ...totals, availableBalanceCents: null }} />)
    expect(screen.queryByText('Saldo disponível')).toBeNull()
    rerender(<MonthTotals totals={totals} showBalance={false} />)
    expect(screen.queryByText('Saldo disponível')).toBeNull()
  })
})
