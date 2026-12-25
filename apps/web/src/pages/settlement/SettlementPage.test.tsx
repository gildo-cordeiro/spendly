import type { Settlement } from '@spendly/api-client'
import { fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { AuthProvider } from '../../auth/AuthProvider'
import { ProfileContext } from '../../profile/profileContext'
import { signedInSession } from '../../test/fakeAuth'
import { coupleAccount } from '../../test/fakeSharedAccount'
import { SettlementPage } from './SettlementPage'
import { type SettlementGateway, SettlementGatewayContext } from './settlementGateway'

const gildo = { id: 'u-1', name: 'Gildo Cordeiro' }
const alex = { id: 'u-2', name: 'Alex Souza' }

const settlement: Settlement = {
  month: '2026-12',
  enabled: true,
  rule: { mode: 'EQUAL' },
  members: [
    { person: gildo, paidCents: 230000, shareBasisPoints: 5000, shareCents: 188750, settledCents: 0, balanceCents: 41250 },
    { person: alex, paidCents: 147500, shareBasisPoints: 5000, shareCents: 188750, settledCents: 0, balanceCents: -41250 },
  ],
  totalCents: 377500,
  owedCents: 41250,
  debtor: alex,
  creditor: gildo,
  expenses: [
    { expenseId: 'e-1', date: new Date(2026, 11, 1), description: 'Aluguel', categoryName: 'Moradia', amountCents: 110200, paidBy: gildo },
    { expenseId: 'e-2', date: new Date(2026, 11, 3), description: 'Mercado', categoryName: 'Mercado', amountCents: 46500, paidBy: alex },
  ],
  payments: [
    { id: 'p-1', payer: alex, receiver: gildo, amountCents: 18000, month: '2026-11', settledOn: new Date(2026, 11, 3), note: 'Acerto de novembro' },
  ],
  people: [gildo, alex],
}

function fakeGateway(overrides: Partial<SettlementGateway> = {}): SettlementGateway {
  return {
    get: vi.fn(async () => settlement),
    updateSettings: vi.fn(async () => undefined),
    addPayment: vi.fn(async () => undefined),
    removePayment: vi.fn(async () => undefined),
    ...overrides,
  }
}

function renderPage(gateway: SettlementGateway, profile: 'PERSONAL' | 'COUPLE' = 'COUPLE') {
  const router = createMemoryRouter([{ path: '/acerto-de-contas', element: <SettlementPage /> }], {
    initialEntries: ['/acerto-de-contas?mes=2026-12'],
  })
  render(
    <AuthProvider session={signedInSession()}>
      <ProfileContext
        value={{ profile, selected: profile, account: coupleAccount, loaded: true, select: vi.fn(), reload: vi.fn(async () => undefined) }}
      >
        <SettlementGatewayContext value={gateway}>
          <RouterProvider router={router} />
        </SettlementGatewayContext>
      </ProfileContext>
    </AuthProvider>,
  )
}

describe('acerto de contas', () => {
  it('mostra quem deve quanto a quem, os cartões de cada um, as despesas e o histórico', async () => {
    renderPage(fakeGateway())
    expect(await screen.findByText('Alex Souza deve R$ 412,50 a Gildo Cordeiro')).toBeTruthy()
    expect(screen.getByText('A receber R$ 412,50')).toBeTruthy()
    expect(screen.getByText('A pagar R$ 412,50')).toBeTruthy()
    expect(screen.getByRole('table', { name: /Despesas do casal/ })).toBeTruthy()
    expect(screen.getByText('Acerto de novembro')).toBeTruthy()
  })

  it('sugere o saldo ao registrar um acerto e envia o mês consultado', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Registrar acerto' }))
    const dialog = await screen.findByRole('dialog')
    expect((within(dialog).getByLabelText('Valor') as HTMLInputElement).value).toBe('412,50')
    fireEvent.click(within(dialog).getByRole('button', { name: 'Salvar acerto' }))
    await waitFor(() => expect(gateway.addPayment).toHaveBeenCalled())
    expect(gateway.addPayment).toHaveBeenCalledWith(
      expect.objectContaining({ payerId: 'u-2', amountCents: 41250, month: '2026-12' }),
    )
    expect(await screen.findByText('Acerto registrado.')).toBeTruthy()
  })

  it('remove um acerto do histórico', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: /Remover o acerto de/ }))
    fireEvent.click(within(await screen.findByRole('dialog')).getByRole('button', { name: 'Remover' }))
    await waitFor(() => expect(gateway.removePayment).toHaveBeenCalledWith('p-1'))
  })

  it('desliga o acerto pela configuração sem enviar regra nova', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Configurar' }))
    const dialog = await screen.findByRole('dialog')
    fireEvent.click(within(dialog).getByRole('switch', { name: /Usar acerto de contas/ }))
    fireEvent.click(within(dialog).getByRole('button', { name: 'Salvar' }))
    await waitFor(() => expect(gateway.updateSettings).toHaveBeenCalledWith({ enabled: false, split: undefined }))
  })

  it('grava a regra personalizada a partir do mês escolhido', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Configurar' }))
    const dialog = await screen.findByRole('dialog')
    fireEvent.click(within(dialog).getByRole('radio', { name: /Personalizado/ }))
    fireEvent.change(within(dialog).getByLabelText('Gildo (%)'), { target: { value: '60' } })
    expect((within(dialog).getByLabelText('Alex (%)') as HTMLInputElement).value).toBe('40')
    fireEvent.click(within(dialog).getByRole('button', { name: 'Salvar' }))
    await waitFor(() => expect(gateway.updateSettings).toHaveBeenCalled())
    expect(gateway.updateSettings).toHaveBeenCalledWith({
      enabled: true,
      split: expect.objectContaining({ mode: 'CUSTOM', customUserId: 'u-1', customBasisPoints: 6000 }),
    })
  })

  it('desligado mostra o convite para ligar e não os saldos', async () => {
    renderPage(fakeGateway({ get: vi.fn(async () => ({ ...settlement, enabled: false, members: [], expenses: [] })) }))
    expect(await screen.findByText('O acerto de contas está desligado.')).toBeTruthy()
    expect(screen.getByRole('button', { name: 'Ligar o acerto' })).toBeTruthy()
    expect(screen.queryByRole('button', { name: 'Registrar acerto' })).toBeNull()
  })

  it('no perfil pessoal pede para escolher o Casal', async () => {
    renderPage(fakeGateway(), 'PERSONAL')
    expect(await screen.findByText(/Escolha Casal no menu/)).toBeTruthy()
  })
})
