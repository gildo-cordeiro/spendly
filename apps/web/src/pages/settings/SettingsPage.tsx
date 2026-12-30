import type { MascotPreference } from '@spendly/api-client'
import { type KeyboardEvent, useState } from 'react'
import { useSearchParams } from 'react-router'
import { Alert, Card } from '../../components/app'
import { cn } from '../../lib/utils'
import { useMascotGateway } from '../../mascot/mascotGateway'
import { useActiveProfile } from '../../profile/profileContext'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { SettlementPage } from '../settlement/SettlementPage'
import { SharedAccountPage } from '../sharedAccount/SharedAccountPage'
import { AppearanceCard } from './AppearanceCard'
import { MascotPicker } from './MascotPicker'
import { MyDataCard } from './MyDataCard'
import { SalaryDaysCard } from './SalaryDaysCard'

const tabs = [
  { key: 'dados', label: 'Meus dados' },
  { key: 'casal', label: 'Casal' },
  { key: 'preferencias', label: 'Preferências' },
] as const

type TabKey = (typeof tabs)[number]['key']

const tabParam = 'aba'

function currentTab(value: string | null): TabKey {
  return tabs.find((tab) => tab.key === value)?.key ?? 'dados'
}

function PreferencesTab() {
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

function CoupleTab() {
  const profile = useActiveProfile()
  return (
    <div className="flex flex-col gap-10">
      <SharedAccountPage />
      {profile === 'COUPLE' && <SettlementPage />}
    </div>
  )
}

export function SettingsPage() {
  useDocumentTitle('Configurações')
  const [params, setParams] = useSearchParams()
  const tab = currentTab(params.get(tabParam))

  function select(key: TabKey) {
    const next = new URLSearchParams(params)
    next.set(tabParam, key)
    setParams(next, { replace: true })
  }

  function moveWithKeys(event: KeyboardEvent<HTMLButtonElement>, index: number) {
    const last = tabs.length - 1
    const target =
      event.key === 'ArrowRight' ? (index + 1) % tabs.length
      : event.key === 'ArrowLeft' ? (index + last) % tabs.length
      : event.key === 'Home' ? 0
      : event.key === 'End' ? last
      : undefined
    if (target === undefined) return
    event.preventDefault()
    select(tabs[target].key)
    document.getElementById(`aba-${tabs[target].key}`)?.focus()
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader title="Configurações" description="Sua conta, o casal e as preferências do app." />
      <div role="tablist" aria-label="Seções de Configurações" className="flex gap-1 border-b border-border">
        {tabs.map(({ key, label }, index) => (
          <button
            key={key}
            type="button"
            role="tab"
            id={`aba-${key}`}
            aria-selected={tab === key}
            aria-controls={`painel-${key}`}
            tabIndex={tab === key ? 0 : -1}
            onKeyDown={(event) => moveWithKeys(event, index)}
            onClick={() => select(key)}
            className={cn(
              '-mb-px border-b-2 px-4 py-2.5 text-sm font-semibold outline-none transition-colors focus-visible:ring-2 focus-visible:ring-ring',
              tab === key ? 'border-primary text-primary' : 'border-transparent text-muted-foreground hover:text-foreground',
            )}
          >
            {label}
          </button>
        ))}
      </div>
      <div role="tabpanel" id={`painel-${tab}`} aria-labelledby={`aba-${tab}`} tabIndex={0} className={cn(tab !== 'casal' && 'max-w-3xl')}>
        {tab === 'dados' && <MyDataCard />}
        {tab === 'casal' && <CoupleTab />}
        {tab === 'preferencias' && <PreferencesTab />}
      </div>
    </div>
  )
}
