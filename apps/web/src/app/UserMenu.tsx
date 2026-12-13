import type { User } from '@spendly/api-client'
import { useEffect, useState } from 'react'
import { useNavigate } from 'react-router'
import { useAuthSession, useSessionState } from '../auth/authContext'
import { loginPath } from '../auth/redirect'
import { Button } from '../components/ui'
import styles from './UserMenu.module.css'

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
    <div className={styles.menu}>
      <span className={styles.name}>{name}</span>
      <Button variant="secondary" loading={signingOut} onClick={signOut}>
        Sair
      </Button>
    </div>
  )
}
