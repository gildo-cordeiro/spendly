import { createContext, use, useSyncExternalStore } from 'react'
import type { AuthSession, SessionState } from './authSession'

export const AuthContext = createContext<AuthSession | null>(null)

export function useAuthSession(): AuthSession {
  const session = use(AuthContext)
  if (!session) throw new Error('useAuthSession precisa de um AuthProvider.')
  return session
}

export function useSessionState(): SessionState {
  const session = useAuthSession()
  return useSyncExternalStore(session.subscribe, session.getState)
}
