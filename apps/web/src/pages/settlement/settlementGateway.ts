import type {
  Settlement,
  SettlementPaymentRequest,
  SettlementSettingsRequest,
} from '@spendly/api-client'
import { Configuration, SettlementApi } from '@spendly/api-client'
import { createContext, use, useMemo } from 'react'
import { apiBasePath } from '../../api/apiClient'
import { useAuthSession } from '../../auth/authContext'
import type { AuthSession } from '../../auth/authSession'

export type SettlementGateway = {
  get(month: string): Promise<Settlement>
  updateSettings(request: SettlementSettingsRequest): Promise<void>
  addPayment(request: SettlementPaymentRequest): Promise<void>
  removePayment(id: string): Promise<void>
}

export function apiSettlementGateway(session: AuthSession): SettlementGateway {
  const call = <T>(request: (api: SettlementApi) => Promise<T>) =>
    session.authorized((token) =>
      request(new SettlementApi(new Configuration({ basePath: apiBasePath, accessToken: token }))),
    )
  return {
    get: (month) => call((api) => api.getSettlement({ month })),
    updateSettings: (request) => call((api) => api.updateSettlementSettings({ settlementSettingsRequest: request })),
    addPayment: (request) => call((api) => api.createSettlementPayment({ settlementPaymentRequest: request })),
    removePayment: (id) => call((api) => api.deleteSettlementPayment({ id })),
  }
}

export const SettlementGatewayContext = createContext<SettlementGateway | null>(null)

export function useSettlementGateway(): SettlementGateway {
  const provided = use(SettlementGatewayContext)
  const session = useAuthSession()
  return useMemo(() => provided ?? apiSettlementGateway(session), [provided, session])
}
