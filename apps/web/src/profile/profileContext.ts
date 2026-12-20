import type { SharedAccount } from '@spendly/api-client'
import type { ApiFailure } from '../api/apiFailure'
import { createContext, use } from 'react'

export type Profile = 'PERSONAL' | 'COUPLE'

export type ProfileState = {
  profile: Profile
  selected: Profile
  account: SharedAccount | null
  loaded: boolean
  failure?: ApiFailure
  select(profile: Profile): void
  reload(options?: { selectCouple?: boolean }): Promise<void>
}

export const ProfileContext = createContext<ProfileState | null>(null)

export function useProfile(): ProfileState {
  const state = use(ProfileContext)
  if (!state) throw new Error('useProfile precisa do ProfileProvider')
  return state
}

export function useActiveProfile(): Profile {
  return use(ProfileContext)?.profile ?? 'PERSONAL'
}
