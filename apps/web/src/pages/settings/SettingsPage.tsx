import type { MascotPreference } from '@spendly/api-client'
import { useState } from 'react'
import { Alert, Card } from '../../components/ui'
import { useMascotGateway } from '../../mascot/mascotGateway'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { useActiveProfile } from '../../profile/profileContext'
import { PageHeader } from '../PageHeader'
import { AppearanceCard } from './AppearanceCard'
import { MascotPicker } from './MascotPicker'
import { SalaryDaysCard } from './SalaryDaysCard'

export function SettingsPage() {
  useDocumentTitle('Configurações')
  const profile = useActiveProfile()
  const gateway = useMascotGateway()
  const resource = useApiResource<{ mascot: MascotPreference | null }>('settings:mascot', async () => ({
    mascot: await gateway.mascot(),
  }))
  const [notice, setNotice] = useState<{ tone: 'success' | 'error'; text: string }>()
  const [busy, setBusy] = useState(false)

  async function save(mascot: MascotPreference) {
    setBusy(true)
    setNotice(undefined)
    try {
      await gateway.setMascot(mascot)
      setNotice({ tone: 'success', text: 'Mascote salvo.' })
      resource.reload()
    } catch (error) {
      setNotice({ tone: 'error', text: toFailure(error).message })
    } finally {
      setBusy(false)
    }
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader title="Configurações" description="Preferências da sua conta." />
      {profile === 'COUPLE' && <SalaryDaysCard />}
      <AppearanceCard />
      {notice && (
        <Alert tone={notice.tone} role={notice.tone === 'error' ? 'alert' : 'status'}>
          {notice.text}
        </Alert>
      )}
      {resource.failure ? (
        <Card>
          <ErrorMessage failure={resource.failure} onRetry={resource.reload} />
        </Card>
      ) : !resource.data ? (
        <p role="status" className="text-sm text-muted-foreground">Carregando preferências…</p>
      ) : (
        <MascotPicker key={resource.data.mascot?.character ?? 'none'} saved={resource.data.mascot} busy={busy} onSave={save} />
      )}
    </div>
  )
}
