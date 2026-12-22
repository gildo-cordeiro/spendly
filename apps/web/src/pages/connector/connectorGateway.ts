import {
  Configuration,
  type ConnectorAuthorizationPreview,
  type ConnectorAuthorizationRequest,
  ConnectorsApi,
} from '@spendly/api-client'
import { createContext, use, useMemo } from 'react'
import { apiBasePath } from '../../api/apiClient'
import { useAuthSession } from '../../auth/authContext'
import type { AuthSession } from '../../auth/authSession'

export type ConnectorGateway = {
  preview(request: ConnectorAuthorizationRequest): Promise<ConnectorAuthorizationPreview>
  decide(request: ConnectorAuthorizationRequest, approve: boolean): Promise<string>
}

export function apiConnectorGateway(session: AuthSession): ConnectorGateway {
  const call = <T>(request: (api: ConnectorsApi) => Promise<T>) =>
    session.authorized((token) =>
      request(new ConnectorsApi(new Configuration({ basePath: apiBasePath, accessToken: token }))),
    )
  return {
    preview: (request) =>
      call((api) =>
        api.previewConnectorAuthorization({
          clientId: request.clientId,
          redirectUri: request.redirectUri,
          responseType: request.responseType,
          codeChallenge: request.codeChallenge,
          codeChallengeMethod: request.codeChallengeMethod,
          state: request.state,
        }),
      ),
    decide: async (request, approve) =>
      (await call((api) => api.decideConnectorAuthorization({ connectorAuthorizationDecision: { request, approve } })))
        .redirectUrl,
  }
}

export const ConnectorGatewayContext = createContext<ConnectorGateway | null>(null)

export function useConnectorGateway(): ConnectorGateway {
  const provided = use(ConnectorGatewayContext)
  const session = useAuthSession()
  return useMemo(() => provided ?? apiConnectorGateway(session), [provided, session])
}
