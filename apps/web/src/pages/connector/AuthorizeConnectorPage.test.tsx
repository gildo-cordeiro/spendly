import { fireEvent, render, screen, waitFor } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { AuthProvider } from '../../auth/AuthProvider'
import { signedInSession } from '../../test/fakeAuth'
import { AuthorizeConnectorPage } from './AuthorizeConnectorPage'
import { type ConnectorGateway, ConnectorGatewayContext } from './connectorGateway'

const query =
  '?clientId=c-1&redirectUri=https%3A%2F%2Fclaude.ai%2Fcb&responseType=code&codeChallenge=abc&codeChallengeMethod=S256&state=xyz'

function fakeGateway(overrides: Partial<ConnectorGateway> = {}): ConnectorGateway {
  return {
    preview: vi.fn(async () => ({
      clientName: 'Claude',
      redirectUri: 'https://claude.ai/cb',
      redirectHost: 'claude.ai',
      permissions: ['Lançar despesas e receitas', 'Consultar o resumo do mês'],
    })),
    decide: vi.fn(async () => 'https://claude.ai/cb?code=123&state=xyz'),
    ...overrides,
  }
}

function renderPage(gateway: ConnectorGateway, search = query) {
  const router = createMemoryRouter([{ path: '/autorizar', element: <AuthorizeConnectorPage /> }], {
    initialEntries: [`/autorizar${search}`],
  })
  render(
    <AuthProvider session={signedInSession()}>
      <ConnectorGatewayContext value={gateway}>
        <RouterProvider router={router} />
      </ConnectorGatewayContext>
    </AuthProvider>,
  )
}

describe('AuthorizeConnectorPage', () => {
  const assign = vi.fn()
  afterEach(() => {
    assign.mockReset()
    vi.unstubAllGlobals()
  })

  function stubLocation() {
    vi.stubGlobal('location', { ...window.location, assign })
  }

  it('mostra quem pede acesso, o destino e o que será liberado, sem autorizar sozinho', async () => {
    const gateway = fakeGateway()
    renderPage(gateway)
    expect(await screen.findByText('Claude')).toBeTruthy()
    expect(screen.getByText('claude.ai')).toBeTruthy()
    expect(screen.getByText('Lançar despesas e receitas')).toBeTruthy()
    expect(gateway.decide).not.toHaveBeenCalled()
  })

  it('autoriza só ao clicar e segue para o endereço devolvido pela API', async () => {
    stubLocation()
    const gateway = fakeGateway()
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Autorizar' }))
    await waitFor(() => expect(assign).toHaveBeenCalledWith('https://claude.ai/cb?code=123&state=xyz'))
    expect(gateway.decide).toHaveBeenCalledWith(expect.objectContaining({ clientId: 'c-1', state: 'xyz' }), true)
  })

  it('recusa quando o usuário escolhe Recusar', async () => {
    stubLocation()
    const gateway = fakeGateway({ decide: vi.fn(async () => 'https://claude.ai/cb?error=access_denied&state=xyz') })
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Recusar' }))
    await waitFor(() => expect(assign).toHaveBeenCalledWith('https://claude.ai/cb?error=access_denied&state=xyz'))
    expect(gateway.decide).toHaveBeenCalledWith(expect.anything(), false)
  })

  it('não navega se o endereço devolvido não bate com o host mostrado', async () => {
    stubLocation()
    const gateway = fakeGateway({ decide: vi.fn(async () => 'https://evil.example/cb?code=123') })
    renderPage(gateway)
    fireEvent.click(await screen.findByRole('button', { name: 'Autorizar' }))
    expect((await screen.findByRole('alert')).textContent).toContain('não bate')
    expect(assign).not.toHaveBeenCalled()
  })

  it('mostra o erro quando o pedido é recusado pela API', async () => {
    const gateway = fakeGateway({ preview: vi.fn(async () => Promise.reject(new Error('x'))) })
    renderPage(gateway)
    expect(await screen.findByRole('alert')).toBeTruthy()
    expect(screen.queryByRole('button', { name: 'Autorizar' })).toBeNull()
  })

  it('avisa quando o pedido está incompleto e não chama a API', () => {
    const gateway = fakeGateway()
    renderPage(gateway, '?clientId=c-1')
    expect(screen.getByRole('alert').textContent).toContain('incompleto')
    expect(gateway.preview).not.toHaveBeenCalled()
  })
})
