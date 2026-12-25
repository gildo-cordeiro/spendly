import type { Settlement } from '@spendly/api-client'
import { Settings2 } from 'lucide-react'
import { useState } from 'react'
import { useReferenceMonth } from '../../app/useReferenceMonth'
import { Button, Card, DetailsModal } from '../../components/ui'
import { ErrorMessage } from '../ErrorMessage'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { SettlementSettingsForm } from './SettlementSettingsForm'
import { useSettlementEnabled } from './settlementEnabled'
import { useSettlementGateway } from './settlementGateway'

export function SettlementSettingsCard() {
  const gateway = useSettlementGateway()
  const [month] = useReferenceMonth()
  const { reload: reloadMenu } = useSettlementEnabled()
  const resource = useApiResource<Settlement>(`settlement-card:${month}`, () => gateway.get(month))
  const [open, setOpen] = useState(false)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()
  const settlement = resource.data

  async function save(request: Parameters<typeof gateway.updateSettings>[0]) {
    setBusy(true)
    setError(undefined)
    try {
      await gateway.updateSettings(request)
      setOpen(false)
      resource.reload()
      reloadMenu()
    } catch (failure) {
      setError(toFailure(failure).message)
    } finally {
      setBusy(false)
    }
  }

  return (
    <Card heading="Acerto de contas">
      <div className="flex max-w-lg flex-col gap-4">
        {resource.failure ? (
          <ErrorMessage failure={resource.failure} onRetry={resource.reload} />
        ) : (
          <>
            <p className="text-sm text-muted-foreground">
              {settlement?.enabled === false
                ? 'Desligado. Nada foi apagado e o item some do menu até você ligar de novo.'
                : 'Ligado. Mostra quanto cada um pagou das despesas do casal e quem deve a quem.'}
            </p>
            <div>
              <Button
                variant="secondary"
                icon={<Settings2 aria-hidden="true" />}
                disabled={!settlement}
                onClick={() => {
                  setError(undefined)
                  setOpen(true)
                }}
              >
                {settlement?.enabled === false ? 'Ligar ou configurar' : 'Configurar'}
              </Button>
            </div>
          </>
        )}
      </div>
      {open && settlement && (
        <DetailsModal title="Configurar acerto de contas" subtitle="Vale para o casal" busy={busy} onClose={() => setOpen(false)}>
          <SettlementSettingsForm settlement={settlement} busy={busy} error={error} onSave={save} onCancel={() => setOpen(false)} />
        </DetailsModal>
      )}
    </Card>
  )
}
