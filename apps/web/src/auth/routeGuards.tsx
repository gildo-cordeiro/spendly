import { LoaderCircle, WifiOff } from 'lucide-react'
import type { ReactNode } from 'react'
import { Navigate, useLocation } from 'react-router'
import { BrandMark } from '../components/brand/BrandMark'
import { Button } from '../components/app'
import { useAuthSession, useSessionState } from './authContext'
import { loginPath, redirectParam, useRedirectTarget } from './redirect'

export function RequireAuth({ children }: { children: ReactNode }) {
  const state = useSessionState()
  const location = useLocation()
  if (state.status === 'loading') return <SessionLoading />
  if (state.status === 'unavailable') return <SessionUnavailable />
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
  if (state.status === 'unavailable') return <SessionUnavailable />
  if (state.status === 'signedIn') return <Navigate to={destination} replace />
  return children
}

function SessionLoading() {
  return (
    <div className="grid min-h-dvh place-items-center" role="status">
      <div className="flex animate-in flex-col items-center gap-4 duration-500 fade-in">
        <BrandMark />
        <span className="inline-flex items-center gap-2 text-sm text-muted-foreground">
          <LoaderCircle className="size-4 animate-spin text-primary" aria-hidden="true" />
          Carregando…
        </span>
      </div>
    </div>
  )
}

function SessionUnavailable() {
  const session = useAuthSession()
  return (
    <div className="grid min-h-dvh place-items-center px-4">
      <div className="flex animate-in flex-col items-center gap-4 text-center duration-500 fade-in" role="alert">
        <span
          className="grid size-12 place-items-center rounded-2xl bg-destructive-soft text-destructive-text"
          aria-hidden="true"
        >
          <WifiOff className="size-5" />
        </span>
        <p className="font-medium">Não foi possível falar com o servidor agora.</p>
        <Button onClick={() => void session.restore()}>Tentar de novo</Button>
      </div>
    </div>
  )
}
