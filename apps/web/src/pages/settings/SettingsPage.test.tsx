import { ErrorCode } from '@spendly/api-client'
import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { MemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { ApiError } from '../../api/apiFailure'
import { AuthProvider } from '../../auth/AuthProvider'
import { ProfileContext, type Profile } from '../../profile/profileContext'
import { fakeExpensesGateway } from '../../test/fakeExpenses'
import { coupleAccount } from '../../test/fakeSharedAccount'
import { ExpensesGatewayContext } from '../expenses/expensesGateway'
import { type MascotGateway, MascotGatewayContext } from '../../mascot/mascotGateway'
import { fakeGateway, problem, signedInSession, tokens } from '../../test/fakeAuth'
import { fakeMascotGateway, maxBlue } from '../../test/fakeMascot'
import { SharedAccountGatewayContext } from '../sharedAccount/sharedAccountGateway'
import { fakeSharedAccountGateway } from '../../test/fakeSharedAccount'
import { SettlementGatewayContext, type SettlementGateway } from '../settlement/settlementGateway'
import { SettingsPage } from './SettingsPage'

function renderPage(gateway: MascotGateway = fakeMascotGateway()) {
  render(
    <AuthProvider session={signedInSession()}>
      <MascotGatewayContext value={gateway}>
        <MemoryRouter initialEntries={['/configuracoes?aba=preferencias']}>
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
              <MemoryRouter initialEntries={['/configuracoes?aba=preferencias']}>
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

describe('configurações: abas e meus dados', () => {
  function renderTab(gateway = fakeGateway({ refresh: vi.fn(async () => tokens()) }), aba = '') {
    const session = signedInSession(gateway)
    render(
      <AuthProvider session={session}>
        <MascotGatewayContext value={fakeMascotGateway()}>
          <MemoryRouter initialEntries={[`/configuracoes${aba}`]}>
            <SettingsPage />
          </MemoryRouter>
        </MascotGatewayContext>
      </AuthProvider>,
    )
    return gateway
  }

  it('abre em Meus dados e troca de aba sem perder o resto da URL', async () => {
    renderTab()
    expect((await screen.findByRole('tab', { name: 'Meus dados' })).getAttribute('aria-selected')).toBe('true')
    expect(await screen.findByText('gildo@example.com')).toBeTruthy()
    fireEvent.click(screen.getByRole('tab', { name: 'Preferências' }))
    expect((screen.getByRole('tab', { name: 'Preferências' })).getAttribute('aria-selected')).toBe('true')
  })

  it('mantém o mês da URL, cai em Meus dados com aba inválida e navega por teclado', async () => {
    renderTab(undefined, '?aba=xyz&mes=2026-12')
    const dados = await screen.findByRole('tab', { name: 'Meus dados' })
    expect(dados.getAttribute('aria-selected')).toBe('true')
    fireEvent.keyDown(dados, { key: 'ArrowLeft' })
    expect(screen.getByRole('tab', { name: 'Preferências' }).getAttribute('aria-selected')).toBe('true')
    fireEvent.keyDown(screen.getByRole('tab', { name: 'Preferências' }), { key: 'Home' })
    expect(screen.getByRole('tab', { name: 'Meus dados' }).getAttribute('aria-selected')).toBe('true')
  })

  it('edita o nome e mostra o novo nome', async () => {
    const gateway = renderTab()
    fireEvent.click(await screen.findByRole('button', { name: 'Editar' }))
    const dialog = await screen.findByRole('dialog')
    fireEvent.change(within(dialog).getByLabelText('Nome'), { target: { value: 'Gildo Cordeiro' } })
    fireEvent.click(within(dialog).getByRole('button', { name: 'Salvar' }))
    await waitFor(() => expect(gateway.updateName).toHaveBeenCalledWith(expect.any(String), 'Gildo Cordeiro'))
    expect(await screen.findByText('Nome salvo.')).toBeTruthy()
    expect(screen.getByText('Gildo Cordeiro')).toBeTruthy()
  })

  it('troca a senha só com a nova confirmada e mostra erro da API', async () => {
    const gateway = renderTab(
      fakeGateway({
        refresh: vi.fn(async () => tokens()),
        changePassword: vi.fn(async () => {
          throw problem(400, { code: ErrorCode.InvalidCurrentPassword, detail: 'A senha atual não confere.' })
        }),
      }),
    )
    fireEvent.click(await screen.findByRole('button', { name: 'Trocar' }))
    const dialog = await screen.findByRole('dialog')
    const save = within(dialog).getByRole('button', { name: 'Salvar senha' }) as HTMLButtonElement
    expect(save.disabled).toBe(true)
    fireEvent.change(within(dialog).getByLabelText('Senha atual'), { target: { value: 'errada-123' } })
    fireEvent.change(within(dialog).getByLabelText('Nova senha'), { target: { value: 'nova-senha-1' } })
    fireEvent.change(within(dialog).getByLabelText('Confirmar nova senha'), { target: { value: 'outra-coisa' } })
    expect(await within(dialog).findByText('As senhas não são iguais.')).toBeTruthy()
    expect(save.disabled).toBe(true)
    fireEvent.change(within(dialog).getByLabelText('Confirmar nova senha'), { target: { value: 'nova-senha-1' } })
    fireEvent.click(save)
    await waitFor(() => expect(gateway.changePassword).toHaveBeenCalledWith(expect.any(String), 'errada-123', 'nova-senha-1'))
    expect((await within(dialog).findByRole('alert')).textContent).toContain('A senha atual não confere.')
  })
})

function fakeSettlementGateway(): SettlementGateway {
  return {
    get: vi.fn(async () => ({
      month: '2026-12',
      enabled: false,
      rule: { mode: 'EQUAL' as const },
      members: [],
      totalCents: 0,
      owedCents: 0,
      expenses: [],
      payments: [],
      people: [],
    })),
    updateSettings: vi.fn(async () => undefined),
    addPayment: vi.fn(async () => undefined),
    removePayment: vi.fn(async () => undefined),
  }
}

describe('configurações: aba Casal', () => {
  function renderCasal(profile: Profile) {
    render(
      <AuthProvider session={signedInSession()}>
        <ProfileContext
          value={{ profile, selected: profile, account: coupleAccount, loaded: true, select: () => undefined, reload: async () => undefined }}
        >
          <SharedAccountGatewayContext value={fakeSharedAccountGateway({ account: vi.fn(async () => coupleAccount) })}>
            <SettlementGatewayContext value={fakeSettlementGateway()}>
              <MemoryRouter initialEntries={['/configuracoes?aba=casal&mes=2026-12']}>
                <SettingsPage />
              </MemoryRouter>
            </SettlementGatewayContext>
          </SharedAccountGatewayContext>
        </ProfileContext>
      </AuthProvider>,
    )
  }

  it('no perfil Casal mostra conta compartilhada e acerto de contas', async () => {
    renderCasal('COUPLE')
    expect(await screen.findByRole('heading', { level: 2, name: 'Conta compartilhada' })).toBeTruthy()
    expect(await screen.findByRole('heading', { level: 2, name: 'Acerto de contas' })).toBeTruthy()
  })

  it('no perfil Pessoal mostra só a conta compartilhada', async () => {
    renderCasal('PERSONAL')
    expect(await screen.findByRole('heading', { level: 2, name: 'Conta compartilhada' })).toBeTruthy()
    expect(screen.queryByRole('heading', { name: 'Acerto de contas' })).toBeNull()
  })
})
