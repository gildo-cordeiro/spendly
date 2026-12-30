import { Plus } from 'lucide-react'
import { type ReactNode, useState } from 'react'
import { Alert, Button, Card, DetailsModal, Switch } from '../../components/app'
import { Companion } from '../../mascot/Companion'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { GoalCard } from './GoalCard'
import { GoalForm, type GoalFormValues } from './GoalForm'
import { useGoalsGateway } from './goalsGateway'

export type GoalsActions = {
  run: (action: () => Promise<unknown>, successMessage: string | undefined) => Promise<boolean>
  busy: boolean
  error: string | undefined
}

export function GoalsPage() {
  useDocumentTitle('Metas')
  const gateway = useGoalsGateway()
  const [includeArchived, setIncludeArchived] = useState(false)
  const [creating, setCreating] = useState(false)
  const [notice, setNotice] = useState<{ tone: 'success' | 'error'; text: string }>()
  const [busy, setBusy] = useState(false)

  const resource = useApiResource(`goals:${includeArchived}`, () => gateway.list(includeArchived))

  const actions: GoalsActions = {
    busy,
    error: notice?.tone === 'error' ? notice.text : undefined,
    run: async (action, successMessage) => {
      setBusy(true)
      setNotice(undefined)
      try {
        await action()
        if (successMessage) {
          setNotice({ tone: 'success', text: successMessage })
          resource.reload()
        }
        return true
      } catch (error) {
        setNotice({ tone: 'error', text: toFailure(error).message })
        return false
      } finally {
        setBusy(false)
      }
    },
  }

  async function create(values: GoalFormValues) {
    const saved = await actions.run(
      () =>
        gateway.create({
          name: values.name,
          targetCents: values.targetCents ?? undefined,
          deadline: values.deadline,
          emergencyReserve: values.emergencyReserve || undefined,
          reserveTargetMonths: values.reserveTargetMonths ?? undefined,
        }),
      values.emergencyReserve ? 'Reserva de emergência criada.' : 'Meta criada.',
    )
    if (saved) setCreating(false)
  }

  const goals = resource.data
  let content: ReactNode
  if (resource.failure) {
    content = (
      <Card>
        <ErrorMessage failure={resource.failure} onRetry={resource.reload} />
      </Card>
    )
  } else if (!goals) {
    content = <p className="text-sm text-muted-foreground">Carregando metas…</p>
  } else if (goals.length === 0) {
    content = (
      <Card className="flex flex-col items-center gap-3 py-8 text-center">
        <Companion pose="acenando" couplePose="planejando" className="h-36 w-40" />
        <p className="text-sm text-muted-foreground">Nenhuma meta por aqui ainda. Que tal criar a primeira?</p>
      </Card>
    )
  } else {
    content = (
      <ul className="grid gap-6 desk:grid-cols-2" aria-busy={resource.loading || undefined}>
        {goals.map((goal) => (
          <li key={goal.id}>
            <GoalCard goal={goal} actions={actions} />
          </li>
        ))}
      </ul>
    )
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Metas"
        description="Guarde para o que importa. Guardar e retirar movem o saldo do mês, sem contar como despesa nem receita."
        actions={
          <Button icon={<Plus aria-hidden="true" />} onClick={() => setCreating(true)}>
            Nova meta
          </Button>
        }
      />
      {goals && goals.length > 0 && (
        <div className="flex items-center gap-4">
          <Companion pose="moeda" couplePose="meta" className="h-24 w-28 shrink-0" decorative />
          <p className="text-sm text-muted-foreground">Cada valor guardado deixa a meta mais perto.</p>
        </div>
      )}
      {notice && (
        <Alert tone={notice.tone} role={notice.tone === 'error' ? 'alert' : 'status'}>
          {notice.text}
        </Alert>
      )}
      {creating && (
        <DetailsModal title="Nova meta" subtitle="Guarde para o que importa" busy={busy} onClose={() => setCreating(false)}>
          <GoalForm hasActiveReserve={goals?.some((goal) => goal.emergencyReserve && !goal.archived)} busy={busy} error={actions.error} onSave={create} onCancel={() => setCreating(false)} />
        </DetailsModal>
      )}
      <Switch label="Mostrar arquivadas" checked={includeArchived} onChange={setIncludeArchived} />
      {content}
    </div>
  )
}
