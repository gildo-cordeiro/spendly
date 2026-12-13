import { FetchError } from '@spendly/api-client'
import { describe, expect, it, vi } from 'vitest'
import { ApiError } from '../api/apiFailure'
import { expiredSession, fakeGateway, problem, testSession, testUser, tokens } from '../test/fakeAuth'

describe('AuthSession', () => {
  it('restaura a sessão pelo cookie ao abrir a web', async () => {
    const session = testSession(fakeGateway({ refresh: vi.fn(async () => tokens()) }))

    await session.restore()

    expect(session.getState()).toEqual({ status: 'signedIn', user: testUser })
  })

  it('fica deslogada quando não há sessão para restaurar', async () => {
    const session = testSession()

    await session.restore()

    expect(session.getState()).toEqual({ status: 'signedOut' })
  })

  it('servidor fora ao abrir a web deixa a sessão indisponível, sem deslogar, e permite tentar de novo', async () => {
    const refresh = vi
      .fn()
      .mockRejectedValueOnce(new FetchError(new TypeError('Failed to fetch')))
      .mockResolvedValueOnce(tokens())
    const session = testSession(fakeGateway({ refresh }))

    await session.restore()
    expect(session.getState()).toEqual({ status: 'unavailable' })

    await session.restore()
    expect(session.getState()).toEqual({ status: 'signedIn', user: testUser })
  })

  it('login com credenciais erradas lança a mensagem da API e mantém deslogado', async () => {
    const login = vi.fn(async () =>
      Promise.reject(problem(401, { code: 'INVALID_CREDENTIALS', detail: 'E-mail ou senha incorretos.' })),
    )
    const session = testSession(fakeGateway({ login }))
    await session.restore()

    await expect(session.signIn('a@b.c', 'errada')).rejects.toMatchObject({ message: 'E-mail ou senha incorretos.' })
    expect(session.getState().status).toBe('signedOut')
  })

  it('usa o access token em memória enquanto ele vale', async () => {
    const gateway = fakeGateway()
    const session = testSession(gateway)
    await session.signIn('gildo@example.com', 'senha-forte-123')

    await session.account()
    await session.account()

    expect(gateway.account).toHaveBeenCalledWith('access-1')
    expect(gateway.refresh).not.toHaveBeenCalled()
  })

  it('renova antes de chamar quando o access token está para vencer', async () => {
    const gateway = fakeGateway({
      login: vi.fn(async () => tokens('quase-vencido', 10_000)),
      refresh: vi.fn(async () => tokens('novo')),
    })
    const session = testSession(gateway)
    await session.signIn('gildo@example.com', 'senha-forte-123')

    await session.account()

    expect(gateway.account).toHaveBeenCalledWith('novo')
  })

  it('em 401 renova uma vez e repete a chamada', async () => {
    const account = vi
      .fn()
      .mockRejectedValueOnce(problem(401, { code: 'UNAUTHORIZED' }))
      .mockResolvedValueOnce(testUser)
    const gateway = fakeGateway({ account, refresh: vi.fn(async () => tokens('novo')) })
    const session = testSession(gateway)
    await session.signIn('gildo@example.com', 'senha-forte-123')

    await expect(session.account()).resolves.toEqual(testUser)

    expect(account).toHaveBeenNthCalledWith(2, 'novo')
    expect(gateway.refresh).toHaveBeenCalledTimes(1)
  })

  it('renovações simultâneas viram uma só, para não reusar o refresh token', async () => {
    const gateway = fakeGateway({
      login: vi.fn(async () => tokens('vencido', -1)),
      refresh: vi.fn(async () => tokens('novo')),
    })
    const session = testSession(gateway)
    await session.signIn('gildo@example.com', 'senha-forte-123')

    await Promise.all([session.account(), session.account(), session.account()])

    expect(gateway.refresh).toHaveBeenCalledTimes(1)
  })

  it('desloga quando a renovação é recusada', async () => {
    const gateway = fakeGateway({ login: vi.fn(async () => tokens('vencido', -1)), refresh: vi.fn(async () => Promise.reject(expiredSession())) })
    const session = testSession(gateway)
    await session.signIn('gildo@example.com', 'senha-forte-123')

    await expect(session.account()).rejects.toBeInstanceOf(ApiError)

    expect(session.getState().status).toBe('signedOut')
  })

  it('falha de rede na renovação não encerra a sessão', async () => {
    const gateway = fakeGateway({
      login: vi.fn(async () => tokens('vencido', -1)),
      refresh: vi.fn(async () => Promise.reject(new FetchError(new TypeError('Failed to fetch')))),
    })
    const session = testSession(gateway)
    await session.signIn('gildo@example.com', 'senha-forte-123')

    await expect(session.account()).rejects.toMatchObject({ failure: { kind: 'network' } })

    expect(session.getState().status).toBe('signedIn')
  })

  it('logout avisa a API e desloga mesmo se a chamada falhar', async () => {
    const gateway = fakeGateway({ logout: vi.fn(async () => Promise.reject(new TypeError('offline'))) })
    const session = testSession(gateway)
    await session.signIn('gildo@example.com', 'senha-forte-123')

    await session.signOut()

    expect(gateway.logout).toHaveBeenCalled()
    expect(session.getState().status).toBe('signedOut')
  })

  it('avisa quem acompanha a sessão a cada mudança', async () => {
    const session = testSession()
    const listener = vi.fn()
    session.subscribe(listener)

    await session.signIn('gildo@example.com', 'senha-forte-123')
    await session.signOut()

    expect(listener).toHaveBeenCalledTimes(2)
  })
})
