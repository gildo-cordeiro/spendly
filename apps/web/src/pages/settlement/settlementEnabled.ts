import { createContext, use } from 'react'

export type SettlementEnabled = { enabled: boolean | undefined; reload: () => void }

export const SettlementEnabledContext = createContext<SettlementEnabled>({ enabled: undefined, reload: () => {} })

export function useSettlementEnabled(): SettlementEnabled {
  return use(SettlementEnabledContext)
}
