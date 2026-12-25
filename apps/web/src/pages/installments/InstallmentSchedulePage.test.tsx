import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it } from 'vitest'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { formatBrl } from '../../lib/money'
import { fakeExpensesGateway, installmentSchedule } from '../../test/fakeExpenses'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { InstallmentSchedulePage } from './InstallmentSchedulePage'

function renderPage(gateway = fakeExpensesGateway()) {
  const router = createMemoryRouter([{ path: '/parcelas', element: <InstallmentSchedulePage /> }], {
    initialEntries: ['/parcelas'],
  })
  render(
    <AuthProvider session={signedInSession()}>
      <ExpensesGatewayContext value={gateway}>
        <RouterProvider router={router} />
      </ExpensesGatewayContext>
    </AuthProvider>,
  )
  return gateway
}

describe('InstallmentSchedulePage', () => {
  it('mostra o alívio do mês seguinte ao que as compras acabam', async () => {
    const gateway = renderPage()
    expect(await screen.findByText('Alívio em março de 2027')).toBeTruthy()
    expect(screen.getByText('− R$ 200,00')).toBeTruthy()
    expect(screen.getByText('1 compra acaba neste mês')).toBeTruthy()
    expect(gateway.installmentSchedule).toHaveBeenCalledWith(12)
  })

  it('lista as parcelas do mês escolhido na barra', async () => {
    renderPage()
    fireEvent.click(await screen.findByRole('button', { name: `Janeiro de 2027: ${formatBrl(30000)}` }))
    const group = await screen.findByRole('region', { name: 'Continuam · 1 compra' })
    expect(within(group).getByText('R$ 300,00')).toBeTruthy()
  })

  it('troca o período e pede de novo à API', async () => {
    const gateway = renderPage()
    await screen.findByText('Alívio em março de 2027')
    fireEvent.click(screen.getByRole('button', { name: 'Tudo' }))
    await waitFor(() => expect(gateway.installmentSchedule).toHaveBeenLastCalledWith(undefined))
  })

  it('mostra a tabela com quanto falta pagar e quando acaba', async () => {
    renderPage()
    const table = await screen.findByRole('table', { name: 'Todas as compras parceladas' })
    expect(within(table).getByText('R$ 500,00')).toBeTruthy()
    expect(within(table).getByText('Fevereiro de 2027')).toBeTruthy()
  })

  it('avisa quando não há compras parceladas em aberto', async () => {
    renderPage(
      fakeExpensesGateway({
        installmentSchedule: async () => installmentSchedule({ purchases: [] }),
      }),
    )
    expect(await screen.findByText('Nenhuma compra parcelada em aberto.')).toBeTruthy()
  })
})
