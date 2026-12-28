import { fireEvent, render, screen, waitFor } from '@testing-library/react'
import { MemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { ApiError } from '../../api/apiFailure'
import { AuthProvider } from '../../auth/AuthProvider'
import { ProfileContext, type Profile } from '../../profile/profileContext'
import { fakeExpensesGateway } from '../../test/fakeExpenses'
import { coupleAccount } from '../../test/fakeSharedAccount'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { type MascotGateway, MascotGatewayContext } from '../../mascot/mascotGateway'
import { signedInSession } from '../../test/fakeAuth'
import { fakeMascotGateway, maxBlue } from '../../test/fakeMascot'
import { SettingsPage } from './SettingsPage'

function renderPage(gateway: MascotGateway = fakeMascotGateway()) {
  render(
    <AuthProvider session={signedInSession()}>
      <MascotGatewayContext value={gateway}>
        <MemoryRouter>
          <SettingsPage />
        </MemoryRouter>
      </MascotGatewayContext>
    </AuthProvider>,
  )
  return gateway
}

describe('configurações', () => {
  it('sem escolha anterior sugere a Penny lilás e salva a escolha', async () => {
    const gateway = renderPage()
    const penny = await screen.findByRole('radio', { name: /Penny/ })
    expect((penny as HTMLInputElement).checked).toBe(true)
    fireEvent.click(screen.getByRole('radio', { name: /Max/ }))
    fireEvent.click(screen.getByRole('radio', { name: 'Menta' }))
    fireEvent.click(screen.getByRole('button', { name: 'Salvar mascote' }))
    await waitFor(() => expect(gateway.setMascot).toHaveBeenCalledWith({ character: 'MAX', color: '#70C6A5' }))
    expect(await screen.findByText('Mascote salvo.')).toBeTruthy()
  })

  it('carrega o mascote salvo e só habilita salvar quando muda', async () => {
    renderPage(fakeMascotGateway({ mascot: vi.fn(async () => maxBlue) }))
    const max = await screen.findByRole('radio', { name: /Max/ })
    expect((max as HTMLInputElement).checked).toBe(true)
    expect((screen.getByRole('button', { name: 'Salvar mascote' }) as HTMLButtonElement).disabled).toBe(true)
    fireEvent.click(screen.getByRole('radio', { name: 'Coral' }))
    expect((screen.getByRole('button', { name: 'Salvar mascote' }) as HTMLButtonElement).disabled).toBe(false)
  })

  it('mostra o erro da API ao salvar', async () => {
    renderPage(
      fakeMascotGateway({
        setMascot: vi.fn(async () => {
          throw new ApiError({ kind: 'network', message: 'Sem conexão.' })
        }),
      }),
    )
    fireEvent.click(await screen.findByRole('button', { name: 'Salvar mascote' }))
    expect((await screen.findByRole('alert')).textContent).toContain('Sem conexão.')
  })

  it.each([
    ['COUPLE', true],
    ['PERSONAL', false],
  ] as [Profile, boolean][])('perfil %s mostra os dias de salário: %s', async (profile, visible) => {
    const expenses = fakeExpensesGateway()
    render(
      <AuthProvider session={signedInSession()}>
        <ProfileContext
          value={{
            profile,
            selected: profile,
            account: coupleAccount,
            loaded: true,
            select: () => undefined,
            reload: async () => undefined,
          }}
        >
          <ExpensesGatewayContext value={expenses}>
            <MascotGatewayContext value={fakeMascotGateway()}>
              <MemoryRouter>
                <SettingsPage />
              </MemoryRouter>
            </MascotGatewayContext>
          </ExpensesGatewayContext>
        </ProfileContext>
      </AuthProvider>,
    )
    await screen.findByRole('button', { name: 'Salvar mascote' })
    await waitFor(() => expect(expenses.salaryDays).toHaveBeenCalledTimes(visible ? 1 : 0))
  })
})
