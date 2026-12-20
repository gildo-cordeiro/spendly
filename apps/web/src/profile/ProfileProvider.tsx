import type { SharedAccount } from '@spendly/api-client'
import { type ReactNode, useCallback, useEffect, useMemo, useState } from 'react'
import type { ApiFailure } from '../api/apiFailure'
import { toFailure } from '../pages/expenses/useApiResource'
import { useSharedAccountGateway } from '../pages/sharedAccount/sharedAccountGateway'
import { type Profile, ProfileContext } from './profileContext'

const storageKey = 'spendly.profile'

function storedProfile(): Profile {
  try {
    return window.sessionStorage.getItem(storageKey) === 'COUPLE' ? 'COUPLE' : 'PERSONAL'
  } catch {
    return 'PERSONAL'
  }
}

function remember(profile: Profile) {
  try {
    window.sessionStorage.setItem(storageKey, profile)
  } catch {
    return
  }
}

export function ProfileProvider({ children }: { children: ReactNode }) {
  const gateway = useSharedAccountGateway()
  const [selected, setSelected] = useState<Profile>(storedProfile)
  const [account, setAccount] = useState<SharedAccount | null>(null)
  const [loaded, setLoaded] = useState(false)
  const [failure, setFailure] = useState<ApiFailure>()

  const fetchAccount = useCallback(
    (options?: { selectCouple?: boolean }) =>
      gateway.account().then(
        (found) => {
          setAccount(found)
          setFailure(undefined)
          setLoaded(true)
          if (options?.selectCouple !== undefined) {
            const next = options.selectCouple ? 'COUPLE' : 'PERSONAL'
            setSelected(next)
            remember(next)
          }
        },
        (error: unknown) => {
          setFailure(toFailure(error))
          setLoaded(true)
        },
      ),
    [gateway],
  )

  useEffect(() => {
    let active = true
    gateway.account().then(
      (found) => {
        if (!active) return
        setAccount(found)
        setLoaded(true)
      },
      (error: unknown) => {
        if (!active) return
        setFailure(toFailure(error))
        setLoaded(true)
      },
    )
    return () => {
      active = false
    }
  }, [gateway])

  const select = useCallback((profile: Profile) => {
    setSelected(profile)
    remember(profile)
  }, [])

  const value = useMemo(() => {
    const profile: Profile = selected === 'COUPLE' && account ? 'COUPLE' : 'PERSONAL'
    return { profile, account, loaded, failure, select, reload: fetchAccount, selected }
  }, [selected, account, loaded, failure, select, fetchAccount])

  return <ProfileContext value={value}>{children}</ProfileContext>
}
