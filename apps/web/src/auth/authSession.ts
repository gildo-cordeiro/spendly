import type { User, WebAuthTokens } from '@spendly/api-client'
import { callApi } from '../api/apiClient'
import { ApiError } from '../api/apiFailure'
import type { AuthGateway, RegistrationData } from './authGateway'

export type SessionState =
  | { status: 'loading' }
  | { status: 'signedOut' }
  | { status: 'unavailable' }
  | { status: 'signedIn'; user: User }

export type ExclusiveRunner = <T>(task: () => Promise<T>) => Promise<T>

const refreshLockName = 'spendly-auth-refresh'
const expiryMarginMs = 30_000

/**
 * Cada refresh token vale uma vez e reusar um já trocado encerra a sessão (ADR 0009), então o
 * refresh roda um por vez, inclusive entre abas, que dividem o mesmo cookie.
 */
export const acrossTabs: ExclusiveRunner = (task) =>
  typeof navigator !== 'undefined' && navigator.locks
    ? navigator.locks.request(refreshLockName, task)
    : task()

/** Sessão da web: access token só em memória; o refresh token fica no cookie HttpOnly da API. */
export class AuthSession {
  private readonly gateway: AuthGateway
  private readonly exclusive: ExclusiveRunner
  private readonly now: () => number
  private readonly listeners = new Set<() => void>()
  private state: SessionState = { status: 'loading' }
  private accessToken: string | undefined
  private accessTokenExpiresAt = 0
  private pendingRefresh: Promise<string> | undefined

  constructor(gateway: AuthGateway, exclusive: ExclusiveRunner = acrossTabs, now: () => number = Date.now) {
    this.gateway = gateway
    this.exclusive = exclusive
    this.now = now
  }

  readonly getState = (): SessionState => this.state

  readonly subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener)
    return () => this.listeners.delete(listener)
  }

  /** Restaura a sessão pelo cookie. Só um 401 desloga; rede ou servidor fora deixam a sessão indisponível. */
  async restore(): Promise<void> {
    if (this.state.status === 'unavailable') this.setState({ status: 'loading' })
    if (this.state.status !== 'loading') return
    try {
      await this.refresh()
    } catch {
      if (this.state.status === 'loading') this.setState({ status: 'unavailable' })
    }
  }

  async register(data: RegistrationData): Promise<User> {
    return callApi(() => this.gateway.register(data))
  }

  async confirmEmail(token: string): Promise<void> {
    await callApi(() => this.gateway.confirmEmail(token))
  }

  async requestPasswordReset(email: string): Promise<void> {
    await callApi(() => this.gateway.requestPasswordReset(email))
  }

  async confirmPasswordReset(token: string, newPassword: string): Promise<void> {
    await callApi(() => this.gateway.confirmPasswordReset(token, newPassword))
  }

  async account(): Promise<User> {
    return this.authorized((accessToken) => this.gateway.account(accessToken))
  }

  async updateName(name: string): Promise<void> {
    const user = await this.authorized((accessToken) => this.gateway.updateName(accessToken, name))
    this.setState({ status: 'signedIn', user })
  }

  async changePassword(currentPassword: string, newPassword: string): Promise<void> {
    await this.authorized((accessToken) => this.gateway.changePassword(accessToken, currentPassword, newPassword))
  }

  async signIn(email: string, password: string): Promise<void> {
    this.accept(await callApi(() => this.gateway.login(email, password)))
  }

  async signOut(): Promise<void> {
    await this.gateway.logout().catch(() => undefined)
    this.signOutLocally()
  }

  /** Executa uma chamada autenticada; em 401 renova a sessão e tenta mais uma vez. */
  async authorized<T>(request: (accessToken: string) => Promise<T>): Promise<T> {
    const token = await this.validAccessToken()
    try {
      return await callApi(() => request(token))
    } catch (error) {
      if (!(error instanceof ApiError) || error.failure.kind !== 'unauthorized') throw error
      const renewed = await this.refresh()
      return callApi(() => request(renewed))
    }
  }

  private async validAccessToken(): Promise<string> {
    if (this.accessToken && this.accessTokenExpiresAt - expiryMarginMs > this.now()) {
      return this.accessToken
    }
    return this.refresh()
  }

  private refresh(): Promise<string> {
    this.pendingRefresh ??= this.exclusive(async () => {
      try {
        const tokens = await callApi(() => this.gateway.refresh())
        this.accept(tokens)
        return tokens.accessToken
      } catch (error) {
        if (error instanceof ApiError && error.failure.kind === 'unauthorized') {
          this.signOutLocally()
        }
        throw error
      }
    }).finally(() => {
      this.pendingRefresh = undefined
    })
    return this.pendingRefresh
  }

  private accept(tokens: WebAuthTokens): void {
    this.accessToken = tokens.accessToken
    this.accessTokenExpiresAt = tokens.accessTokenExpiresAt.getTime()
    this.setState({ status: 'signedIn', user: tokens.user })
  }

  private signOutLocally(): void {
    this.accessToken = undefined
    this.accessTokenExpiresAt = 0
    this.setState({ status: 'signedOut' })
  }

  private setState(state: SessionState): void {
    this.state = state
    this.listeners.forEach((listener) => listener())
  }
}
