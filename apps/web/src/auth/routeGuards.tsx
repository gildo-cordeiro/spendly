import type { ReactNode } from 'react'
import { Navigate, useLocation } from 'react-router'
import { useSessionState } from './authContext'
import { loginPath, redirectParam, useRedirectTarget } from './redirect'
import styles from './routeGuards.module.css'

export function RequireAuth({ children }: { children: ReactNode }) {
  const state = useSessionState()
  const location = useLocation()
  if (state.status === 'loading') return <SessionLoading />
  if (state.status === 'signedOut') {
    const back = location.pathname + location.search
    const search = back === '/' ? '' : `?${new URLSearchParams({ [redirectParam]: back })}`
    return <Navigate to={`${loginPath}${search}`} replace />
  }
  return children
}

export function GuestOnly({ children }: { children: ReactNode }) {
  const state = useSessionState()
  const destination = useRedirectTarget()
  if (state.status === 'loading') return <SessionLoading />
  if (state.status === 'signedIn') return <Navigate to={destination} replace />
  return children
}

function SessionLoading() {
  return (
    <div className={styles.loading} role="status">
      Carregando…
    </div>
  )
}
