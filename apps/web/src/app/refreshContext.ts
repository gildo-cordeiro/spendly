import { createContext, use } from 'react'

export const RefreshContext = createContext<() => void>(() => undefined)

export function useRefreshApp(): () => void {
  return use(RefreshContext)
}
