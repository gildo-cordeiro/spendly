import type { CategoryComparison } from '@spendly/api-client'
import { fireEvent, render, screen, within } from '@testing-library/react'
import { describe, expect, it, vi } from 'vitest'
import { ApiError } from '../../api/apiFailure'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { fakeExpensesGateway, food, transport } from '../../test/fakeExpenses'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { CategoryComparisonCard } from './CategoryComparisonCard'

const gift = { ...food, id: 'c-gift', name: 'Presentes' }
const lazer = { ...food, id: 'c-lazer', name: 'Lazer' }

const comparison: CategoryComparison = {
  month: '2026-12',
  previousMonth: '2026-11',
  totalCents: 221800,
  previousTotalCents: 207300,
  differenceCents: 14500,
  changeBasisPoints: 699,
  items: [
    { category: gift, totalCents: 74800, previousTotalCents: 0, differenceCents: 74800, trend: 'NEW' },
    { category: transport, totalCents: 0, previousTotalCents: 57300, differenceCents: -57300, changeBasisPoints: -10000, trend: 'NONE' },
    { category: lazer, totalCents: 39000, previousTotalCents: 60000, differenceCents: -21000, changeBasisPoints: -3500, trend: 'DOWN' },
    { category: food, totalCents: 108000, previousTotalCents: 90000, differenceCents: 18000, changeBasisPoints: 2000, trend: 'UP' },
  ],
  biggestIncrease: { category: food, totalCents: 108000, previousTotalCents: 90000, differenceCents: 18000, changeBasisPoints: 2000, trend: 'UP' },
  biggestDecrease: { category: transport, totalCents: 0, previousTotalCents: 57300, differenceCents: -57300, changeBasisPoints: -10000, trend: 'NONE' },
}

function renderCard(gateway = fakeExpensesGateway({ categoryComparison: vi.fn(async () => comparison) })) {
  render(
    <AuthProvider session={signedInSession()}>
      <ExpensesGatewayContext value={gateway}>
        <CategoryComparisonCard month="2026-12" />
      </ExpensesGatewayContext>
    </AuthProvider>,
  )
  return gateway
}

describe('CategoryComparisonCard', () => {
  it('mostra destaques, tabela e total vindos da API', async () => {
    const gateway = renderCard()

    const table = await screen.findByRole('table')
    expect(gateway.categoryComparison).toHaveBeenCalledWith('2026-12')
    const rows = within(table).getAllByRole('row')
    expect(within(rows[1]).getByText('Presentes')).toBeTruthy()
    expect(within(rows[1]).getByText('Novo')).toBeTruthy()
    expect(within(rows[2]).getByText('Sem gasto')).toBeTruthy()
    expect(within(rows[3]).getByText('▼ 35%')).toBeTruthy()
    expect(within(rows[4]).getByText('▲ 20%')).toBeTruthy()
    expect(within(rows[5]).getByText('R$ 2.218,00')).toBeTruthy()
    expect(within(rows[5]).getByText('▲ 6,99%')).toBeTruthy()
    expect(screen.getByText('Maior alta')).toBeTruthy()
    expect(screen.getByText('Maior queda')).toBeTruthy()
  })

  it('avisa quando não há despesas nos dois meses', async () => {
    renderCard(fakeExpensesGateway())

    expect(await screen.findByText(/Sem despesas em/)).toBeTruthy()
  })

  it('mostra o erro e permite tentar de novo', async () => {
    const categoryComparison = vi
      .fn<() => Promise<CategoryComparison>>()
      .mockRejectedValueOnce(new ApiError({ kind: 'server', message: 'Erro no servidor.' }))
      .mockResolvedValue(comparison)
    renderCard(fakeExpensesGateway({ categoryComparison }))

    expect(await screen.findByText('Erro no servidor.')).toBeTruthy()
    fireEvent.click(screen.getByRole('button', { name: /tentar de novo/i }))
    expect(await screen.findByRole('table')).toBeTruthy()
  })
})
