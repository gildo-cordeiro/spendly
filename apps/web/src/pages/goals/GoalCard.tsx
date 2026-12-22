import type { Goal, GoalContribution } from '@spendly/api-client'
import { Archive, ArchiveRestore, ChevronDown, ChevronUp, Pencil, Plus, Trash2 } from 'lucide-react'
import { useState } from 'react'
import { Alert, Button, Card, DetailsModal, MoneyInput, TextInput } from '../../components/ui'
import { formatDate, fromIsoDate, todayIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { statusLabels } from './goalLabels'
import { GoalForm, type GoalFormValues } from './GoalForm'
import type { GoalsActions } from './GoalsPage'
import { useGoalsGateway } from './goalsGateway'

type GoalCardProps = { goal: Goal; actions: GoalsActions }

export function GoalCard({ goal, actions }: GoalCardProps) {
  const gateway = useGoalsGateway()
  const [editing, setEditing] = useState(false)
  const [contributing, setContributing] = useState(false)
  const [contributions, setContributions] = useState<GoalContribution[]>()
  const percent = Math.min(100, Math.floor(goal.progressBasisPoints / 100))

  async function toggleContributions() {
    if (contributions) {
      setContributions(undefined)
      return
    }
    await actions.run(async () => setContributions((await gateway.get(goal.id)).contributions), undefined)
  }

  async function save(values: GoalFormValues) {
    const saved = await actions.run(() => gateway.update(goal.id, values), 'Meta salva.')
    if (saved) {
      setEditing(false)
      setContributions(undefined)
    }
  }

  return (
    <Card className={goal.archived ? 'opacity-80' : undefined}>
      <div className="flex flex-col gap-4">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div className="flex flex-col gap-1">
            <h3 className="text-base font-semibold">{goal.name}</h3>
            <p className="text-sm text-muted-foreground">
              {goal.archived ? 'Arquivada' : statusLabels[goal.status]}
              {goal.deadline ? ` · prazo ${formatDate(goal.deadline)}` : ''}
            </p>
          </div>
          <span className="flex items-center gap-1">
            <Button variant="ghost" size="sm" aria-label={`Editar ${goal.name}`} disabled={actions.busy} onClick={() => setEditing(true)}>
              <Pencil aria-hidden="true" />
            </Button>
            <Button
              variant="ghost"
              size="sm"
              aria-label={`${goal.archived ? 'Reativar' : 'Arquivar'} ${goal.name}`}
              disabled={actions.busy}
              onClick={() => {
                setContributions(undefined)
                actions.run(
                  () => (goal.archived ? gateway.unarchive(goal.id) : gateway.archive(goal.id)),
                  goal.archived ? 'Meta reativada.' : 'Meta arquivada.',
                )
              }}
            >
              {goal.archived ? <ArchiveRestore aria-hidden="true" /> : <Archive aria-hidden="true" />}
            </Button>
          </span>
        </div>
        <div className="flex flex-col gap-2">
          <div
            role="progressbar"
            aria-label={`Progresso de ${goal.name}`}
            aria-valuemin={0}
            aria-valuemax={100}
            aria-valuenow={percent}
            className="h-3 overflow-hidden rounded-full bg-secondary-light"
          >
            <div className="h-full rounded-full bg-primary transition-[width]" style={{ width: `${percent}%` }} />
          </div>
          <p className="flex flex-wrap justify-between gap-2 text-sm">
            <span className="font-medium">
              {formatBrl(goal.savedCents)} de {formatBrl(goal.targetCents)} ({percent}%)
            </span>
            <span className="text-muted-foreground">
              {goal.status === 'ACHIEVED' ? '' : `Faltam ${formatBrl(goal.remainingCents)}`}
            </span>
          </p>
        </div>
        {editing && (
          <DetailsModal title="Editar meta" subtitle={goal.name} busy={actions.busy} onClose={() => setEditing(false)}>
            <GoalForm initial={goal} busy={actions.busy} error={actions.error} onSave={save} onCancel={() => setEditing(false)} />
          </DetailsModal>
        )}
        {contributing && (
          <DetailsModal
            title="Novo aporte"
            subtitle={`${goal.name} · ${formatBrl(goal.savedCents)} de ${formatBrl(goal.targetCents)}`}
            busy={actions.busy}
            onClose={() => setContributing(false)}
          >
            <ContributionForm
              goal={goal}
              actions={actions}
              onDone={() => {
                setContributing(false)
                setContributions(undefined)
              }}
              onCancel={() => setContributing(false)}
            />
          </DetailsModal>
        )}
        {!goal.archived && (
          <div>
            <Button variant="secondary" size="sm" icon={<Plus aria-hidden="true" />} disabled={actions.busy} onClick={() => setContributing(true)}>
              Novo aporte
            </Button>
          </div>
        )}
        <div>
          <Button
            variant="ghost"
            size="sm"
            icon={contributions ? <ChevronUp aria-hidden="true" /> : <ChevronDown aria-hidden="true" />}
            aria-expanded={contributions !== undefined}
            disabled={actions.busy}
            onClick={toggleContributions}
          >
            Aportes
          </Button>
          {contributions && (
            <ContributionList goal={goal} contributions={contributions} actions={actions} onChange={setContributions} />
          )}
        </div>
      </div>
    </Card>
  )
}

type ContributionFormProps = { goal: Goal; actions: GoalsActions; onDone: () => void; onCancel: () => void }

function ContributionForm({ goal, actions, onDone, onCancel }: ContributionFormProps) {
  const gateway = useGoalsGateway()
  const [cents, setCents] = useState<number | null>(null)
  const [date, setDate] = useState(todayIsoDate())
  const parsed = fromIsoDate(date)
  const valid = cents !== null && cents > 0 && parsed !== null
  return (
    <form
      className="flex flex-col gap-4"
      aria-label={`Novo aporte em ${goal.name}`}
      onSubmit={async (event) => {
        event.preventDefault()
        if (!valid || cents === null || parsed === null) return
        const saved = await actions.run(() => gateway.contribute(goal.id, { amountCents: cents, date: parsed }), 'Aporte registrado.')
        if (saved) {
          setCents(null)
          setDate(todayIsoDate())
          onDone()
        }
      }}
    >
      {actions.error && <Alert tone="error" role="alert">{actions.error}</Alert>}
      <MoneyInput label="Valor do aporte" valueCents={cents} onChange={setCents} />
      <TextInput label="Data" type="date" value={date} onChange={(event) => setDate(event.target.value)} />
      <div className="form-actions">
        <Button variant="secondary" onClick={onCancel}>
          Cancelar
        </Button>
        <Button type="submit" disabled={!valid || actions.busy}>
          Registrar aporte
        </Button>
      </div>
    </form>
  )
}

type ContributionListProps = {
  goal: Goal
  contributions: GoalContribution[]
  actions: GoalsActions
  onChange: (contributions: GoalContribution[]) => void
}

function ContributionList({ goal, contributions, actions, onChange }: ContributionListProps) {
  const gateway = useGoalsGateway()
  if (contributions.length === 0) return <p className="mt-2 text-sm text-muted-foreground">Nenhum aporte ainda.</p>
  return (
    <ul className="mt-2 flex flex-col divide-y divide-border/70" aria-label={`Aportes de ${goal.name}`}>
      {contributions.map((item) => (
        <li key={item.id} className="flex items-center justify-between gap-3 py-2 text-sm">
          <span className="flex flex-col">
            <span className="font-medium">{formatBrl(item.amountCents)}</span>
            <span className="text-muted-foreground">
              {formatDate(item.date)} · {item.registeredByName}
            </span>
          </span>
          <Button
            variant="ghost"
            size="sm"
            aria-label={`Remover aporte de ${formatBrl(item.amountCents)}`}
            disabled={actions.busy}
            onClick={() =>
              actions.run(async () => onChange((await gateway.removeContribution(goal.id, item.id)).contributions), 'Aporte removido.')
            }
          >
            <Trash2 aria-hidden="true" />
          </Button>
        </li>
      ))}
    </ul>
  )
}
