import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { ApiError } from '../../api/apiFailure'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { fakeExpensesGateway, food, summary, transport } from '../../test/fakeExpenses'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { DashboardPage } from './DashboardPage'

const filledSummary = summary({
  byCategory: [
    { category: { ...food, color: '#5275D8' }, totalCents: 100000, shareBasisPoints: 8100 },
    { category: { ...transport, budgetGroup: 'WANTS' }, totalCents: 23456, shareBasisPoints: 1900 },
  ],
  byBudgetGroup: [
    { budgetGroup: 'NEEDS', totalCents: 100000, shareBasisPoints: 8100 },
    { budgetGroup: 'WANTS', totalCents: 23456, shareBasisPoints: 1900 },
    { budgetGroup: 'SAVINGS', totalCents: 0, shareBasisPoints: 0 },
    { budgetGroup: 'UNCLASSIFIED', totalCents: 0, shareBasisPoints: 0 },
  ],
  upcomingInstallments: [
    {
      expenseId: 'e-2',
      description: 'Televisão',
      number: 4,
      installmentCount: 10,
      amountCents: 30000,
      dueDate: new Date(2027, 0, 20),
      category: transport,
    },
  ],
})

function renderPage(gateway = fakeExpensesGateway(), path = '/?mes=2026-12') {
  const router = createMemoryRouter(
    [
      { path: '/', element: <DashboardPage /> },
      { path: '/planilha', element: <p>Planilha aberta</p> },
    ],
    { initialEntries: [path] },
  )
  render(
    <AuthProvider session={signedInSession()}>
      <ExpensesGatewayContext value={gateway}>
        <RouterProvider router={router} />
      </ExpensesGatewayContext>
    </AuthProvider>,
  )
  return { gateway, router }
}

function text(element: HTMLElement) {
  return element.textContent?.replace(/\s+/g, ' ')
}

describe('dashboard', () => {
  it('mostra os totais, as categorias, o 50/30/20 e as próximas parcelas vindos da API', async () => {
    const { gateway } = renderPage(fakeExpensesGateway({ monthlySummary: vi.fn(async () => filledSummary) }))

    const totals = await screen.findByRole('region', { name: 'Resumo do mês' })
    expect(gateway.monthlySummary).toHaveBeenCalledWith('2026-12', undefined)
    expect(within(totals).getByText('R$ 1.234,56')).toBeTruthy()
    expect(within(totals).getByText('R$ 234,56')).toBeTruthy()
    expect(within(totals).getByText('R$ 1.000,00')).toBeTruthy()

    const categories = screen.getByRole('region', { name: 'Despesas por categoria' })
    const rows = within(categories).getAllByRole('listitem')
    expect(rows.map((row) => text(row))).toEqual([
      'AlimentaçãoNecessidadesR$ 1.000,0081% do mês',
      'TransporteDesejosR$ 234,5619% do mês',
    ])

    const groups = screen.getByRole('region', { name: 'Distribuição no 50/30/20' })
    expect(within(groups).getAllByRole('term').map((term) => term.textContent)).toEqual([
      'Necessidades',
      'Desejos',
      'Poupança e investimentos',
      'Sem classificação',
    ])
    expect(within(groups).getAllByRole('definition').map((value) => text(value))).toEqual([
      'R$ 1.000,0081%',
      'R$ 234,5619%',
      'R$ 0,000%',
      'R$ 0,000%',
    ])

    const upcoming = screen.getByRole('region', { name: 'Próximas parcelas' })
    const link = within(upcoming).getByRole('link')
    expect(text(link)).toContain('Vence em 20 de janeiro de 2027')
    expect(text(link)).toContain('Parcela 4 de 10 · Transporte')
    expect(text(link)).toContain('R$ 300,00')
    expect(link.getAttribute('href')).toBe('/planilha?mes=2027-01')
  })

  it('pede o resumo de novo ao trocar entre pessoais e compartilhadas', async () => {
    const { gateway } = renderPage()
    await screen.findByRole('region', { name: 'Resumo do mês' })

    const scope = screen.getByRole('group', { name: 'Despesas consideradas' })
    expect(within(scope).getByRole('button', { name: 'Tudo' }).getAttribute('aria-pressed')).toBe('true')

    fireEvent.click(within(scope).getByRole('button', { name: 'Compartilhadas' }))
    await waitFor(() => expect(gateway.monthlySummary).toHaveBeenLastCalledWith('2026-12', 'SHARED'))
    expect(within(scope).getByRole('button', { name: 'Compartilhadas' }).getAttribute('aria-pressed')).toBe('true')

    fireEvent.click(within(scope).getByRole('button', { name: 'Pessoais' }))
    await waitFor(() => expect(gateway.monthlySummary).toHaveBeenLastCalledWith('2026-12', 'PERSONAL'))
  })

  it('mostra os estados vazios do mês sem despesas', async () => {
    renderPage(
      fakeExpensesGateway({
        monthlySummary: vi.fn(async () =>
          summary({ month: '2027-02', totalCents: 0, paidCents: 0, pendingCents: 0 }),
        ),
      }),
      '/?mes=2027-02',
    )

    const categories = await screen.findByRole('region', { name: 'Despesas por categoria' })
    expect(within(categories).getByText('Nenhuma despesa em fevereiro de 2027.')).toBeTruthy()
    expect(within(categories).getByRole('link', { name: 'Registrar na planilha' }).getAttribute('href')).toBe(
      '/planilha?mes=2027-02',
    )
    expect(screen.getByText('Sem despesas para distribuir neste mês.')).toBeTruthy()
    expect(screen.getByText('Nenhuma parcela pendente nos próximos meses.')).toBeTruthy()
  })

  it('mostra o erro e tenta de novo', async () => {
    const monthlySummary = vi
      .fn()
      .mockRejectedValueOnce(new ApiError({ kind: 'network', message: 'Sem conexão com o servidor.' }))
      .mockResolvedValue(filledSummary)
    renderPage(fakeExpensesGateway({ monthlySummary }))

    const alert = await screen.findByRole('alert')
    expect(alert.textContent).toContain('Sem conexão com o servidor.')
    fireEvent.click(within(alert).getByRole('button', { name: 'Tentar de novo' }))

    expect(await screen.findByRole('region', { name: 'Despesas por categoria' })).toBeTruthy()
  })

  it('segue o mês escolhido na URL', async () => {
    const { gateway, router } = renderPage()
    await screen.findByRole('region', { name: 'Resumo do mês' })

    await router.navigate('/?mes=2027-03')

    await waitFor(() => expect(gateway.monthlySummary).toHaveBeenLastCalledWith('2027-03', undefined))
    expect(screen.getByText('Março de 2027')).toBeTruthy()
  })
})
