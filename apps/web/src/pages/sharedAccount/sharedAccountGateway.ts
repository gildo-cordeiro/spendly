import {
  Configuration,
  type InvitationPreview,
  type SharedAccount,
  SharedAccountApi,
  type SharedAccountInvitation,
} from '@spendly/api-client'
import { createContext, use, useMemo } from 'react'
import { apiBasePath } from '../../api/apiClient'
import { ApiError } from '../../api/apiFailure'
import { useAuthSession } from '../../auth/authContext'
import type { AuthSession } from '../../auth/authSession'

const defaultAccountName = 'Casa'

export type SharedAccountGateway = {
  account(): Promise<SharedAccount | null>
  invitations(): Promise<SharedAccountInvitation[]>
  invite(email: string): Promise<SharedAccountInvitation>
  cancelInvitation(id: string): Promise<void>
  inspectInvitation(token: string): Promise<InvitationPreview>
  acceptInvitation(token: string): Promise<SharedAccount>
  declineInvitation(token: string): Promise<void>
  leave(): Promise<void>
}

function isNotFound(error: unknown) {
  return error instanceof ApiError && error.failure.kind === 'request' && error.failure.code === 'NOT_FOUND'
}

export function apiSharedAccountGateway(session: AuthSession): SharedAccountGateway {
  const call = <T>(request: (api: SharedAccountApi) => Promise<T>) =>
    session.authorized((token) =>
      request(new SharedAccountApi(new Configuration({ basePath: apiBasePath, accessToken: token }))),
    )
  const account = async () => {
    try {
      return await call((api) => api.getSharedAccount())
    } catch (error) {
      if (isNotFound(error)) return null
      throw error
    }
  }
  return {
    account,
    invitations: () => call((api) => api.listSharedAccountInvitations()),
    invite: async (email) => {
      if ((await account()) === null) {
        await call((api) => api.createSharedAccount({ sharedAccountRequest: { name: defaultAccountName } }))
      }
      return call((api) => api.inviteToSharedAccount({ invitationRequest: { email } }))
    },
    cancelInvitation: (id) => call((api) => api.cancelSharedAccountInvitation({ id })),
    inspectInvitation: (token) =>
      call((api) => api.inspectSharedAccountInvitation({ invitationTokenRequest: { token } })),
    acceptInvitation: (token) => call((api) => api.acceptSharedAccountInvitation({ invitationTokenRequest: { token } })),
    declineInvitation: (token) =>
      call((api) => api.declineSharedAccountInvitation({ invitationTokenRequest: { token } })),
    leave: () => call((api) => api.leaveSharedAccount()),
  }
}

export const SharedAccountGatewayContext = createContext<SharedAccountGateway | null>(null)

export function useSharedAccountGateway(): SharedAccountGateway {
  const provided = use(SharedAccountGatewayContext)
  const session = useAuthSession()
  return useMemo(() => provided ?? apiSharedAccountGateway(session), [provided, session])
}
