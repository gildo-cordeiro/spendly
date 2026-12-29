import { ResponseError, type User, type WebAuthTokens } from '@spendly/api-client'
import { vi } from 'vitest'
import type { AuthGateway } from '../auth/authGateway'
import { AuthSession, type ExclusiveRunner } from '../auth/authSession'

export const testUser: User = { id: 'u-1', name: 'Gildo', email: 'gildo@example.com', emailVerified: false }

export function tokens(accessToken = 'access-1', expiresInMs = 15 * 60_000, user = testUser): WebAuthTokens {
  return { accessToken, accessTokenExpiresAt: new Date(Date.now() + expiresInMs), tokenType: 'Bearer', user }
}

export function problem(status: number, body: object): ResponseError {
  return new ResponseError(
    new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/problem+json' } }),
  )
}

export const expiredSession = () => problem(401, { code: 'INVALID_REFRESH_TOKEN', detail: 'Sua sessão expirou.' })

export function fakeGateway(overrides: Partial<AuthGateway> = {}) {
  return {
    register: vi.fn<AuthGateway['register']>(async () => testUser),
    confirmEmail: vi.fn<AuthGateway['confirmEmail']>(async () => undefined),
    requestPasswordReset: vi.fn<AuthGateway['requestPasswordReset']>(async () => undefined),
    confirmPasswordReset: vi.fn<AuthGateway['confirmPasswordReset']>(async () => undefined),
    login: vi.fn<AuthGateway['login']>(async () => tokens()),
    refresh: vi.fn<AuthGateway['refresh']>(async () => Promise.reject(expiredSession())),
    logout: vi.fn<AuthGateway['logout']>(async () => undefined),
    account: vi.fn<AuthGateway['account']>(async () => testUser),
    updateName: vi.fn<AuthGateway['updateName']>(async (_token, name) => ({ ...testUser, name })),
    changePassword: vi.fn<AuthGateway['changePassword']>(async () => undefined),
    ...overrides,
  }
}

const sameTab: ExclusiveRunner = (task) => task()

export function testSession(gateway: AuthGateway = fakeGateway()) {
  return new AuthSession(gateway, sameTab)
}

export function signedInSession(gateway = fakeGateway({ refresh: vi.fn(async () => tokens()) })) {
  return testSession(gateway)
}
