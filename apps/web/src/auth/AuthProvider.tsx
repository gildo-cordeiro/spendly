import { type ReactNode, useEffect } from 'react'
import { AuthContext } from './authContext'
import type { AuthSession } from './authSession'

export function AuthProvider({ session, children }: { session: AuthSession; children: ReactNode }) {
  useEffect(() => {
    void session.restore()
  }, [session])
  return <AuthContext value={session}>{children}</AuthContext>
}
