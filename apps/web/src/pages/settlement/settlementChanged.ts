import { createContext, use } from 'react'

/** Avisa a tela do acerto que as configurações do acerto mudaram e ela precisa recarregar. */
export type SettlementChanged = { reload: () => void }

export const SettlementChangedContext = createContext<SettlementChanged>({ reload: () => {} })

export function useSettlementChanged(): SettlementChanged {
  return use(SettlementChangedContext)
}
