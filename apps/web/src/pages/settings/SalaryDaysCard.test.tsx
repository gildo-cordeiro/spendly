import { fireEvent, render, screen, waitFor } from '@testing-library/react'
import { describe, expect, it, vi } from 'vitest'
import { AuthProvider } from '../../auth/AuthProvider'
import { ProfileContext } from '../../profile/profileContext'
import { signedInSession } from '../../test/fakeAuth'
import { fakeExpensesGateway } from '../../test/fakeExpenses'
import { coupleAccount } from '../../test/fakeSharedAccount'
import { ExpensesGatewayContext, type ExpensesGateway } from '../expenses/expensesGateway'
import { SalaryDaysCard } from './SalaryDaysCard'

function renderCard(gateway: ExpensesGateway) {
  render(
    <AuthProvider session={signedInSession()}>
      <ProfileContext
        value={{
          profile: 'COUPLE',
          selected: 'COUPLE',
          account: coupleAccount,
          loaded: true,
          select: () => undefined,
          reload: async () => undefined,
        }}
      >
        <ExpensesGatewayContext value={gateway}>
          <SalaryDaysCard />
        </ExpensesGatewayContext>
      </ProfileContext>
    </AuthProvider>,
  )
}

describe('dias de salário', () => {
  it('mostra os dias, adiciona um dia novo e salva', async () => {
    const gateway = fakeExpensesGateway()
    renderCard(gateway)
    expect(await screen.findByText('Dia 15')).toBeTruthy()
    expect(screen.getByText('Dia 30')).toBeTruthy()

    fireEvent.click(screen.getByRole('button', { name: 'Editar dias' }))
    fireEvent.change(await screen.findByLabelText('Adicionar dia (1 a 31)'), { target: { value: '5' } })
    fireEvent.click(screen.getByRole('button', { name: 'Adicionar' }))
    fireEvent.click(screen.getByRole('button', { name: 'Salvar' }))

    await waitFor(() => expect(gateway.setSalaryDays).toHaveBeenCalledWith([5, 15, 30]))
  })

  it('não deixa remover o último dia', async () => {
    renderCard(fakeExpensesGateway({ salaryDays: vi.fn(async () => ({ days: [15], suggestions: [] })) }))
    fireEvent.click(await screen.findByRole('button', { name: 'Editar dias' }))
    expect((screen.getByRole('button', { name: 'Remover o dia 15' }) as HTMLButtonElement).disabled).toBe(true)
  })

  it('sugere o dia de uma receita fixa de salário e só usa quando a pessoa pede', async () => {
    const gateway = fakeExpensesGateway({
      salaryDays: vi.fn(async () => ({
        days: [15, 30],
        suggestions: [
          { description: 'Salário Jenny', amountCents: 70000, day: 5, used: false },
          { description: 'Salário Gildo', amountCents: 367405, day: 30, used: true },
        ],
      })),
    })
    renderCard(gateway)
    expect(await screen.findByText('Salário Jenny · R$ 700,00 · dia 5')).toBeTruthy()
    expect(gateway.setSalaryDays).not.toHaveBeenCalled()

    fireEvent.click(screen.getByRole('button', { name: 'Usar o dia 5 de Salário Jenny' }))
    await waitFor(() => expect(gateway.setSalaryDays).toHaveBeenCalledWith([15, 30, 5]))
  })
})
