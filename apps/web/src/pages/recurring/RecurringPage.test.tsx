import type { RecurringExpense } from '@spendly/api-client'
import { fireEvent, render, screen, waitFor } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { fakeExpensesGateway, food } from '../../test/fakeExpenses'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { RecurringPage } from './RecurringPage'
import { type RecurringGateway, RecurringGatewayContext } from './recurringGateway'

const rent: RecurringExpense = {
  id: 'r-1',
  description: 'Aluguel',
  amountCents: 150000,
  category: food,
  dayOfMonth: 5,
  active: true,
  createdAt: new Date(2026, 11, 1),
}

function fakeGateway(overrides: Partial<RecurringGateway> = {}): RecurringGateway {
  return {
    list: vi.fn(async () => [rent]),
    create: vi.fn(async () => rent),
    update: vi.fn(async () => rent),
    deactivate: vi.fn(async () => ({ ...rent, active: false })),
    activate: vi.fn(async () => rent),
    ...overrides,
  }
}

function renderPage(gateway: RecurringGateway) {
  const router = createMemoryRouter([{ path: '/despesas-fixas', element: <RecurringPage /> }], {
    initialEntries: ['/despesas-fixas'],
  })
  render(
    <AuthProvider session={signedInSession()}>
      <ExpensesGatewayContext value={fakeExpensesGateway()}>
        <RecurringGatewayContext value={gateway}>
          <RouterProvider router={router} />
        </RecurringGatewayContext>
      </ExpensesGatewayContext>
    </AuthProvider>,
  )
}

describe('despesas fixas', () => {
  it('lista as despesas fixas da API', async () => {
    renderPage(fakeGateway())
    expect(await screen.findByText('Aluguel')).toBeTruthy()
    expect(screen.getByText('Alimentação · todo dia 5')).toBeTruthy()
  })

  it('sem despesas fixas convida a cadastrar', async () => {
    renderPage(fakeGateway({ list: vi.fn(async () => []) }))
    expect(await screen.findByText(/Nenhuma despesa fixa por aqui/)).toBeTruthy()
  })

  it('cria uma despesa fixa', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    await screen.findByText('Aluguel')

    fireEvent.click(screen.getByRole('button', { name: 'Nova despesa fixa' }))
    fireEvent.change(screen.getByLabelText('Descrição'), { target: { value: 'Internet' } })
    fireEvent.change(screen.getByLabelText('Valor mensal'), { target: { value: '12000' } })
    await waitFor(() => expect((screen.getByLabelText('Categoria') as HTMLSelectElement).options.length).toBeGreaterThan(1))
    fireEvent.change(screen.getByLabelText('Categoria'), { target: { value: food.id } })
    fireEvent.change(screen.getByLabelText('Dia do vencimento'), { target: { value: '15' } })
    fireEvent.click(screen.getByRole('button', { name: 'Salvar despesa fixa' }))

    await waitFor(() => expect(gateway.create).toHaveBeenCalled())
    expect(vi.mocked(gateway.create).mock.calls[0][0]).toMatchObject({
      description: 'Internet',
      categoryId: food.id,
      dayOfMonth: 15,
    })
  })

  it('desativa uma despesa fixa', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    await screen.findByText('Aluguel')

    fireEvent.click(screen.getByRole('button', { name: 'Desativar' }))

    await waitFor(() => expect(gateway.deactivate).toHaveBeenCalledWith('r-1'))
    expect(await screen.findByText('Despesa fixa desativada.')).toBeTruthy()
  })
})
