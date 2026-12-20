import type { SharedAccount, SharedAccountInvitation } from '@spendly/api-client'
import { vi } from 'vitest'
import type { SharedAccountGateway } from '../pages/sharedAccount/sharedAccountGateway'

export const coupleAccount: SharedAccount = {
  id: 'sa-1',
  name: 'Casa',
  createdAt: new Date(2026, 10, 1),
  members: [
    { userId: 'u-1', name: 'Gildo Cordeiro', joinedAt: new Date(2026, 10, 1) },
    { userId: 'u-2', name: 'Alex Souza', joinedAt: new Date(2026, 10, 5) },
  ],
}

export const soloAccount: SharedAccount = { ...coupleAccount, members: [coupleAccount.members[0]] }

export function pendingInvitation(overrides: Partial<SharedAccountInvitation> = {}): SharedAccountInvitation {
  return {
    id: 'inv-1',
    email: 'alex@example.com',
    status: 'PENDING',
    createdAt: new Date(2026, 11, 1),
    expiresAt: new Date(2026, 11, 8),
    ...overrides,
  }
}

export function fakeSharedAccountGateway(overrides: Partial<SharedAccountGateway> = {}) {
  return {
    account: vi.fn<SharedAccountGateway['account']>(async () => null),
    invitations: vi.fn<SharedAccountGateway['invitations']>(async () => []),
    invite: vi.fn<SharedAccountGateway['invite']>(async () => pendingInvitation()),
    cancelInvitation: vi.fn<SharedAccountGateway['cancelInvitation']>(async () => undefined),
    inspectInvitation: vi.fn<SharedAccountGateway['inspectInvitation']>(async () => ({
      accountName: 'Casa',
      invitedByName: 'Gildo Cordeiro',
      expiresAt: new Date(2026, 11, 8),
    })),
    acceptInvitation: vi.fn<SharedAccountGateway['acceptInvitation']>(async () => coupleAccount),
    declineInvitation: vi.fn<SharedAccountGateway['declineInvitation']>(async () => undefined),
    leave: vi.fn<SharedAccountGateway['leave']>(async () => undefined),
    ...overrides,
  }
}
