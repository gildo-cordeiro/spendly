import type { Settlement } from '@spendly/api-client'
import { fireEvent, render, screen, waitFor } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { SettlementSettingsCard } from './SettlementSettingsCard'
import { SettlementEnabledContext } from './settlementEnabled'
import { type SettlementGateway, SettlementGatewayContext } from './settlementGateway'

const gildo = { id: 'u-1', name: 'Gildo Cordeiro' }
const alex = { id: 'u-2', name: 'Alex Souza' }

const disabled: Settlement = {
  month: '2026-12',
  enabled: false,
  rule: { mode: 'EQUAL' },
  members: [],
  totalCents: 0,
  owedCents: 0,
  expenses: [],
  payments: [],
  people: [gildo, alex],
}

describe('configuração do acerto na conta compartilhada', () => {
  it('liga o acerto de novo e avisa o menu', async () => {
    const gateway: SettlementGateway = {
      get: vi.fn(async () => disabled),
      updateSettings: vi.fn(async () => undefined),
      addPayment: vi.fn(),
      removePayment: vi.fn(),
    }
    const reloadMenu = vi.fn()
    const router = createMemoryRouter([{ path: '/conta-compartilhada', element: <SettlementSettingsCard /> }], {
      initialEntries: ['/conta-compartilhada?mes=2026-12'],
    })
    render(
      <AuthProvider session={signedInSession()}>
        <SettlementEnabledContext value={{ enabled: false, reload: reloadMenu }}>
          <SettlementGatewayContext value={gateway}>
            <RouterProvider router={router} />
          </SettlementGatewayContext>
        </SettlementEnabledContext>
      </AuthProvider>,
    )
    expect(await screen.findByText(/Desligado\. Nada foi apagado/)).toBeTruthy()
    fireEvent.click(screen.getByRole('button', { name: 'Ligar ou configurar' }))
    fireEvent.click(await screen.findByRole('switch'))
    fireEvent.click(screen.getByRole('button', { name: 'Salvar' }))
    await waitFor(() => expect(gateway.updateSettings).toHaveBeenCalledWith(expect.objectContaining({ enabled: true })))
    await waitFor(() => expect(reloadMenu).toHaveBeenCalled())
  })
})
