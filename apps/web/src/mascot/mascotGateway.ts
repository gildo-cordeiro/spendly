import { AccountApi, type MascotPreference, MoodApi, type Mood } from '@spendly/api-client'
import { createContext, use, useMemo } from 'react'
import { useAuthSession } from '../auth/authContext'
import type { AuthSession } from '../auth/authSession'
import { configuration } from '../pages/expenses/expensesGateway'
import { type Profile, useActiveProfile } from '../profile/profileContext'

export type MascotGateway = {
  mascot(): Promise<MascotPreference | null>
  setMascot(mascot: MascotPreference): Promise<MascotPreference>
  mood(month: string): Promise<Mood>
}

export function apiMascotGateway(session: AuthSession, profile: Profile = 'PERSONAL'): MascotGateway {
  const account = <T>(call: (api: AccountApi) => Promise<T>) =>
    session.authorized((token) => call(new AccountApi(configuration(token))))
  return {
    mascot: async () => (await account((api) => api.getPreferences())).mascot ?? null,
    setMascot: async (mascot) => {
      const saved = await account((api) => api.updatePreferences({ preferencesRequest: { mascot } }))
      return saved.mascot ?? mascot
    },
    mood: (month) =>
      session.authorized((token) => new MoodApi(configuration(token, profile)).getMood({ month })),
  }
}

export const MascotGatewayContext = createContext<MascotGateway | null>(null)

export function useMascotGateway(): MascotGateway {
  const provided = use(MascotGatewayContext)
  const session = useAuthSession()
  const profile = useActiveProfile()
  return useMemo(() => provided ?? apiMascotGateway(session, profile), [provided, session, profile])
}
