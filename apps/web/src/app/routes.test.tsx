import { fireEvent, render, screen, waitFor } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { AuthProvider } from '../auth/AuthProvider'
import { currentReferenceMonth, formatReferenceMonth } from '../lib/referenceMonth'
import { ExpensesGatewayContext } from '../pages/expenses/expensesGateway'
import { MascotGatewayContext } from '../mascot/mascotGateway'
import { signedInSession } from '../test/fakeAuth'
import { fakeMascotGateway } from '../test/fakeMascot'
import { fakeExpensesGateway } from '../test/fakeExpenses'
import { fakeSharedAccountGateway } from '../test/fakeSharedAccount'
import { SharedAccountGatewayContext } from '../pages/sharedAccount/sharedAccountGateway'
import { RouteError } from './RouteError'
import { routes } from './routes'

async function renderAt(path: string, sharedAccount = fakeSharedAccountGateway()) {
  const router = createMemoryRouter(routes, { initialEntries: [path] })
  render(
    <AuthProvider session={signedInSession()}>
      <SharedAccountGatewayContext value={sharedAccount}>
        <MascotGatewayContext value={fakeMascotGateway()}>
          <ExpensesGatewayContext value={fakeExpensesGateway()}>
            <RouterProvider router={router} />
          </ExpensesGatewayContext>
        </MascotGatewayContext>
      </SharedAccountGatewayContext>
    </AuthProvider>,
  )
  await screen.findByRole('navigation', { name: 'Principal' })
  return router
}

describe('perfil na web', () => {
  it('mostra o erro e tenta de novo quando a conta não carrega, sem cair no perfil pessoal', async () => {
    const account = vi.fn().mockRejectedValueOnce(new Error('fora do ar')).mockResolvedValue(null)
    await renderAt('/', fakeSharedAccountGateway({ account }))
    fireEvent.click(await screen.findByRole('button', { name: /Tentar de novo/ }))
    expect(await screen.findByRole('heading', { level: 1, name: 'Dashboard' })).toBeTruthy()
    expect(account).toHaveBeenCalledTimes(2)
  })

  it('pede para criar o casal quando Casal está selecionado sem conta', async () => {
    sessionStorage.setItem('spendly.profile', 'COUPLE')
    await renderAt('/')
    expect(await screen.findByRole('link', { name: /Convidar/ })).toBeTruthy()
    sessionStorage.clear()
  })
})

describe('rotas da web', () => {
  it('mostra o dashboard e o menu com as oito telas', async () => {
    await renderAt('/')
    expect(screen.getByRole('heading', { level: 1, name: 'Dashboard' })).toBeTruthy()
    const nav = screen.getByRole('navigation', { name: 'Principal' })
    expect(nav.querySelectorAll('a')).toHaveLength(8)
    expect(screen.getByRole('link', { name: 'Dashboard' }).getAttribute('aria-current')).toBe('page')
  })

  it('navega pelo menu', async () => {
    const router = await renderAt('/')
    fireEvent.click(screen.getByRole('link', { name: 'Planilha' }))
    expect(router.state.location.pathname).toBe('/planilha')
    expect(screen.getByRole('heading', { level: 1, name: 'Planilha' })).toBeTruthy()
    expect(document.title).toBe('Planilha · Spendly')
  })

  it('guarda o mês escolhido na URL e o mantém nos links', async () => {
    const router = await renderAt('/categorias?mes=2026-12')
    expect(screen.getByRole('link', { name: 'Planilha' }).getAttribute('href')).toBe('/planilha?mes=2026-12')
    fireEvent.click(screen.getByRole('button', { name: 'Próximo mês' }))
    expect(router.state.location.search).toBe('?mes=2027-01')
    expect(screen.getByRole('link', { name: 'Planilha' }).getAttribute('href')).toBe('/planilha?mes=2027-01')
  })

  it('usa o mês atual quando a URL traz um mês inválido', async () => {
    await renderAt('/?mes=2026-13')
    const picker = screen.getByRole('group', { name: 'Mês de referência' })
    expect(picker.textContent).toContain(formatReferenceMonth(currentReferenceMonth()))
    expect(screen.getByRole('link', { name: 'Planilha' }).getAttribute('href')).toBe('/planilha')
  })

  it.each(['/conta-compartilhada', '/acerto-de-contas'])('%s leva para a aba Casal, mantendo o mês', async (path) => {
    const router = await renderAt(`${path}?mes=2026-12`)
    await waitFor(() => expect(router.state.location.pathname).toBe('/configuracoes'))
    expect(new URLSearchParams(router.state.location.search).get('aba')).toBe('casal')
    expect(new URLSearchParams(router.state.location.search).get('mes')).toBe('2026-12')
    expect(screen.getByRole('tab', { name: 'Casal' }).getAttribute('aria-selected')).toBe('true')
  })

  it('mostra página não encontrada para rota desconhecida', async () => {
    await renderAt('/nao-existe')
    expect(screen.getByRole('heading', { level: 1, name: 'Página não encontrada' })).toBeTruthy()
  })

  it('abre e fecha o menu em tela estreita, fechando ao navegar', async () => {
    await renderAt('/')
    const toggle = screen.getByRole('button', { name: 'Menu' })
    expect(toggle.getAttribute('aria-expanded')).toBe('false')
    fireEvent.click(toggle)
    expect(screen.getByRole('button', { name: 'Fechar menu' }).getAttribute('aria-expanded')).toBe('true')
    fireEvent.click(screen.getByRole('link', { name: 'Configurações' }))
    expect(screen.getByRole('button', { name: 'Menu' }).getAttribute('aria-expanded')).toBe('false')
  })

  it('fecha o menu com Esc e devolve o foco ao botão', async () => {
    await renderAt('/')
    fireEvent.click(screen.getByRole('button', { name: 'Menu' }))
    fireEvent.keyDown(document, { key: 'Escape' })
    const toggle = screen.getByRole('button', { name: 'Menu' })
    expect(toggle.getAttribute('aria-expanded')).toBe('false')
    expect(document.activeElement).toBe(toggle)
  })
})

describe('erro de rota', () => {
  it('mostra a página de erro em pt-BR', () => {
    const router = createMemoryRouter(
      [{ path: '/', element: <Broken />, errorElement: <RouteError /> }],
      { initialEntries: ['/'] },
    )
    const consoleError = vi.spyOn(console, 'error').mockImplementation(() => {})
    render(<RouterProvider router={router} />)
    consoleError.mockRestore()
    expect(screen.getByRole('heading', { level: 1, name: 'Algo deu errado' })).toBeTruthy()
  })
})

function Broken(): never {
  throw new Error('falha')
}
