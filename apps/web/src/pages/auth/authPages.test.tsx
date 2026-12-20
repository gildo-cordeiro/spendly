import { fireEvent, render, screen, waitFor } from '@testing-library/react'
import { RouterProvider, createMemoryRouter } from 'react-router'
import { describe, expect, it, vi } from 'vitest'
import { routes } from '../../app/routes'
import { AuthProvider } from '../../auth/AuthProvider'
import type { AuthSession } from '../../auth/authSession'
import { SharedAccountGatewayContext } from '../sharedAccount/sharedAccountGateway'
import { fakeSharedAccountGateway } from '../../test/fakeSharedAccount'
import { fakeGateway, problem, signedInSession, testSession, testUser, tokens } from '../../test/fakeAuth'

function renderAt(path: string, session: AuthSession = testSession()) {
  const router = createMemoryRouter(routes, { initialEntries: [path] })
  render(
    <AuthProvider session={session}>
      <SharedAccountGatewayContext value={fakeSharedAccountGateway()}>
        <RouterProvider router={router} />
      </SharedAccountGatewayContext>
    </AuthProvider>,
  )
  return router
}

function fill(label: string, value: string) {
  fireEvent.change(screen.getByLabelText(label), { target: { value } })
}

describe('rotas protegidas', () => {
  it('manda para o login guardando a página pedida', async () => {
    const router = renderAt('/planilha?mes=2026-12')

    await screen.findByRole('heading', { level: 1, name: 'Entrar' })
    expect(router.state.location.pathname).toBe('/entrar')
    expect(router.state.location.search).toBe(`?${new URLSearchParams({ voltar: '/planilha?mes=2026-12' })}`)
  })

  it('com o servidor fora, oferece tentar de novo em vez de deslogar', async () => {
    const refresh = vi
      .fn()
      .mockRejectedValueOnce(problem(503, {}))
      .mockResolvedValueOnce(tokens())
    renderAt('/', testSession(fakeGateway({ refresh })))

    fireEvent.click(await screen.findByRole('button', { name: 'Tentar de novo' }))

    await screen.findByRole('navigation', { name: 'Principal' })
  })

  it('quem já está logado não vê o login', async () => {
    const router = renderAt('/entrar', signedInSession())

    await screen.findByRole('navigation', { name: 'Principal' })
    expect(router.state.location.pathname).toBe('/')
  })
})

describe('login', () => {
  it('entra e volta para a página pedida', async () => {
    const gateway = fakeGateway()
    const router = renderAt('/planilha', testSession(gateway))
    await screen.findByRole('heading', { level: 1, name: 'Entrar' })

    fill('E-mail', 'gildo@example.com')
    fill('Senha', 'senha-forte-123')
    fireEvent.click(screen.getByRole('button', { name: 'Entrar' }))

    await screen.findByRole('heading', { level: 1, name: 'Planilha' })
    expect(router.state.location.pathname).toBe('/planilha')
    expect(gateway.login).toHaveBeenCalledWith('gildo@example.com', 'senha-forte-123')
  })

  it('ignora destino externo depois do login', async () => {
    const router = renderAt('/entrar?voltar=//malicioso.example', testSession())
    await screen.findByRole('heading', { level: 1, name: 'Entrar' })

    fill('E-mail', 'gildo@example.com')
    fill('Senha', 'senha-forte-123')
    fireEvent.click(screen.getByRole('button', { name: 'Entrar' }))

    await screen.findByRole('navigation', { name: 'Principal' })
    expect(router.state.location.pathname).toBe('/')
  })

  it('mostra o erro da API sem dizer qual campo falhou', async () => {
    const login = vi.fn(async () =>
      Promise.reject(problem(401, { code: 'INVALID_CREDENTIALS', detail: 'E-mail ou senha incorretos.' })),
    )
    renderAt('/entrar', testSession(fakeGateway({ login })))
    await screen.findByRole('heading', { level: 1, name: 'Entrar' })

    fill('E-mail', 'gildo@example.com')
    fill('Senha', 'errada-123')
    fireEvent.click(screen.getByRole('button', { name: 'Entrar' }))

    expect((await screen.findByRole('alert')).textContent).toBe('E-mail ou senha incorretos.')
    expect(screen.getByRole('button', { name: 'Entrar' })).toHaveProperty('disabled', false)
  })
})

describe('cadastro', () => {
  it('cria a conta, entra e abre o dashboard', async () => {
    const gateway = fakeGateway()
    renderAt('/cadastro', testSession(gateway))
    await screen.findByRole('heading', { level: 1, name: 'Criar conta' })

    fill('Nome', ' Gildo ')
    fill('E-mail', 'gildo@example.com')
    fill('Senha', 'senha-forte-123')
    fireEvent.click(screen.getByRole('button', { name: 'Criar conta' }))

    await screen.findByRole('heading', { level: 1, name: 'Dashboard' })
    expect(gateway.register).toHaveBeenCalledWith({
      name: 'Gildo',
      email: 'gildo@example.com',
      password: 'senha-forte-123',
    })
    expect(gateway.login).toHaveBeenCalledWith('gildo@example.com', 'senha-forte-123')
  })

  it('se o login falhar depois do cadastro, manda para o login com aviso', async () => {
    const gateway = fakeGateway({ login: vi.fn(async () => Promise.reject(new TypeError('offline'))) })
    const router = renderAt('/cadastro', testSession(gateway))
    await screen.findByRole('heading', { level: 1, name: 'Criar conta' })

    fill('Nome', 'Gildo')
    fill('E-mail', 'gildo@example.com')
    fill('Senha', 'senha-forte-123')
    fireEvent.click(screen.getByRole('button', { name: 'Criar conta' }))

    expect(await screen.findByText('Conta criada. Entre com seu e-mail e senha.')).toBeTruthy()
    expect(router.state.location.pathname).toBe('/entrar')
  })

  it('mostra e-mail já cadastrado no campo de e-mail', async () => {
    const register = vi.fn(async () =>
      Promise.reject(
        problem(409, { code: 'EMAIL_ALREADY_REGISTERED', detail: 'Já existe uma conta com este e-mail.' }),
      ),
    )
    renderAt('/cadastro', testSession(fakeGateway({ register })))
    await screen.findByRole('heading', { level: 1, name: 'Criar conta' })

    fill('Nome', 'Gildo')
    fill('E-mail', 'gildo@example.com')
    fill('Senha', 'senha-forte-123')
    fireEvent.click(screen.getByRole('button', { name: 'Criar conta' }))

    await waitFor(() =>
      expect(screen.getByLabelText('E-mail').getAttribute('aria-invalid')).toBe('true'),
    )
    expect(screen.getByText('Já existe uma conta com este e-mail.')).toBeTruthy()
  })

  it('liga os erros de validação da API aos campos', async () => {
    const register = vi.fn(async () =>
      Promise.reject(
        problem(400, {
          code: 'VALIDATION_FAILED',
          detail: 'Um ou mais campos estão inválidos.',
          errors: [{ field: 'password', message: 'deve ter de 8 a 72 caracteres (acentos contam em dobro)' }],
        }),
      ),
    )
    renderAt('/cadastro', testSession(fakeGateway({ register })))
    await screen.findByRole('heading', { level: 1, name: 'Criar conta' })

    fill('Nome', 'Gildo')
    fill('E-mail', 'gildo@example.com')
    fill('Senha', 'ééééééééééééééééééééééééééééééééééééé')
    fireEvent.click(screen.getByRole('button', { name: 'Criar conta' }))

    expect(await screen.findByText('deve ter de 8 a 72 caracteres (acentos contam em dobro)')).toBeTruthy()
    expect(screen.getByRole('alert').textContent).toBe('Um ou mais campos estão inválidos.')
  })
})

describe('sessão no layout', () => {
  it('mostra o nome vindo da conta e sai', async () => {
    const gateway = fakeGateway({
      refresh: vi.fn(async () => tokens()),
      account: vi.fn(async () => ({ ...testUser, name: 'Gildo Cordeiro' })),
    })
    const router = renderAt('/', testSession(gateway))

    expect(await screen.findByText('Gildo Cordeiro')).toBeTruthy()
    fireEvent.click(screen.getByRole('button', { name: 'Sair' }))

    await screen.findByRole('heading', { level: 1, name: 'Entrar' })
    expect(router.state.location.pathname).toBe('/entrar')
    expect(gateway.logout).toHaveBeenCalled()
  })
})

describe('confirmação de e-mail', () => {
  it('confirma o token do link', async () => {
    const gateway = fakeGateway()
    renderAt('/verificar-email?token=abc', testSession(gateway))

    expect((await screen.findByText('E-mail confirmado. Tudo certo com a sua conta.')).textContent).toBeTruthy()
    expect(gateway.confirmEmail).toHaveBeenCalledWith('abc')
  })

  it('mostra o erro de link inválido', async () => {
    const confirmEmail = vi.fn(async () =>
      Promise.reject(problem(400, { code: 'INVALID_VERIFICATION_TOKEN', detail: 'O link de verificação é inválido.' })),
    )
    renderAt('/verificar-email?token=velho', testSession(fakeGateway({ confirmEmail })))

    expect((await screen.findByRole('alert')).textContent).toBe('O link de verificação é inválido.')
  })

  it('avisa quando o link veio sem token', async () => {
    const gateway = fakeGateway()
    renderAt('/verificar-email', testSession(gateway))

    expect((await screen.findByRole('alert')).textContent).toContain('incompleto')
    expect(gateway.confirmEmail).not.toHaveBeenCalled()
  })
})

describe('esqueci minha senha', () => {
  it('pede o link e responde igual exista a conta ou não', async () => {
    const gateway = fakeGateway()
    renderAt('/entrar', testSession(gateway))
    fireEvent.click(await screen.findByRole('link', { name: 'Esqueci minha senha' }))
    await screen.findByRole('heading', { level: 1, name: 'Esqueci minha senha' })

    fill('E-mail', 'gildo@example.com')
    fireEvent.click(screen.getByRole('button', { name: 'Enviar link' }))

    expect(await screen.findByText(/Se houver uma conta com esse e-mail/)).toBeTruthy()
    expect(gateway.requestPasswordReset).toHaveBeenCalledWith('gildo@example.com')
  })

  it('mostra o erro quando o servidor falha', async () => {
    const requestPasswordReset = vi.fn(async () => Promise.reject(problem(503, {})))
    renderAt('/esqueci-minha-senha', testSession(fakeGateway({ requestPasswordReset })))
    await screen.findByRole('heading', { level: 1, name: 'Esqueci minha senha' })

    fill('E-mail', 'gildo@example.com')
    fireEvent.click(screen.getByRole('button', { name: 'Enviar link' }))

    await screen.findByRole('alert')
  })
})

describe('redefinir senha', () => {
  it('troca a senha e manda para o login com aviso', async () => {
    const gateway = fakeGateway()
    const router = renderAt('/redefinir-senha?token=abc', testSession(gateway))
    await screen.findByRole('heading', { level: 1, name: 'Redefinir senha' })

    fill('Nova senha', 'nova-senha-456')
    fireEvent.click(screen.getByRole('button', { name: 'Salvar nova senha' }))

    expect(await screen.findByText('Senha alterada. Entre com a nova senha.')).toBeTruthy()
    expect(router.state.location.pathname).toBe('/entrar')
    expect(gateway.confirmPasswordReset).toHaveBeenCalledWith('abc', 'nova-senha-456')
  })

  it('link vencido oferece pedir outro', async () => {
    const confirmPasswordReset = vi.fn(async () =>
      Promise.reject(problem(400, { code: 'INVALID_PASSWORD_RESET_TOKEN', detail: 'O link expirou.' })),
    )
    renderAt('/redefinir-senha?token=velho', testSession(fakeGateway({ confirmPasswordReset })))
    await screen.findByRole('heading', { level: 1, name: 'Redefinir senha' })

    fill('Nova senha', 'nova-senha-456')
    fireEvent.click(screen.getByRole('button', { name: 'Salvar nova senha' }))

    expect(await screen.findByText('O link expirou.')).toBeTruthy()
    expect(screen.getByRole('link', { name: 'Pedir um novo link' })).toBeTruthy()
  })

  it('sem token no link, avisa e oferece pedir outro', async () => {
    const gateway = fakeGateway()
    renderAt('/redefinir-senha', testSession(gateway))

    expect(await screen.findByText(/link de redefinição está incompleto/)).toBeTruthy()
    expect(gateway.confirmPasswordReset).not.toHaveBeenCalled()
  })
})
