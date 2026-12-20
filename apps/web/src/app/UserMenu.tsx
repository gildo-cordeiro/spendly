import type { User } from '@spendly/api-client'
import { LogOut } from 'lucide-react'
import { useEffect, useState } from 'react'
import { useNavigate } from 'react-router'
import { useAuthSession, useSessionState } from '../auth/authContext'
import { loginPath } from '../auth/redirect'
import { initials } from '../lib/initials'
import { Button } from '../components/ui'

export function UserMenu() {
  const session = useAuthSession()
  const state = useSessionState()
  const navigate = useNavigate()
  const [account, setAccount] = useState<User>()
  const [signingOut, setSigningOut] = useState(false)

  useEffect(() => {
    let active = true
    session.account().then(
      (user) => {
        if (active) setAccount(user)
      },
      () => undefined,
    )
    return () => {
      active = false
    }
  }, [session])

  const name = account?.name ?? (state.status === 'signedIn' ? state.user.name : '')

  async function signOut() {
    setSigningOut(true)
    await session.signOut()
    navigate(loginPath, { replace: true })
  }

  return (
    <div className="ml-auto flex min-w-0 items-center gap-2">
      <span
        className="grid size-9 shrink-0 place-items-center rounded-full bg-linear-to-br from-primary to-accent text-xs font-semibold text-primary-foreground shadow-sm ring-2 ring-card"
        aria-hidden="true"
      >
        {initials(name)}
      </span>
      <span className="truncate text-sm font-semibold max-sm:hidden">{name}</span>
      <Button
        variant="ghost"
        size="sm"
        className="max-sm:size-11 max-sm:px-0"
        loading={signingOut}
        onClick={signOut}
        title="Sair"
      >
        {!signingOut && <LogOut aria-hidden="true" />}
        <span className="max-sm:sr-only">Sair</span>
      </Button>
    </div>
  )
}
