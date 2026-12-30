import type { Goal, GoalContribution } from '@spendly/api-client'
import { Archive, ArchiveRestore, ChevronDown, ChevronUp, Minus, Pencil, Plus, ShieldCheck, Trash2, TrendingUp } from 'lucide-react'
import { useState } from 'react'
import { Alert, Button, Card, DetailsModal, MoneyInput, TextInput } from '../../components/app'
import { formatDate, fromIsoDate, todayIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { cn } from '../../lib/utils'
import { contributionKindLabels, formatCoverage, statusLabels } from './goalLabels'
import { AdjustYield, YieldLine } from './YieldPanel'
import { GoalForm, type GoalFormValues } from './GoalForm'
import type { GoalsActions } from './GoalsPage'
import { useGoalsGateway } from './goalsGateway'

type GoalCardProps = { goal: Goal; actions: GoalsActions }

export function GoalCard({ goal, actions }: GoalCardProps) {
  const gateway = useGoalsGateway()
  const [editing, setEditing] = useState(false)
  const [contributing, setContributing] = useState(false)
  const [withdrawing, setWithdrawing] = useState(false)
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
    const saved = await actions.run(
      () =>
        gateway.update(goal.id, {
          name: values.name,
          targetCents: values.targetCents ?? undefined,
          deadline: values.deadline,
          reserveTargetMonths: values.reserveTargetMonths ?? undefined,
        }),
      'Meta salva.',
    )
    if (saved) {
      setEditing(false)
      setContributions(undefined)
    }
  }

  return (
    <Card className={cn(goal.archived && 'opacity-80', goal.emergencyReserve && 'border-2 border-secondary')}>
      <div className="flex flex-col gap-4">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div className="flex flex-col gap-1">
            <h3 className="flex items-center gap-2 text-base font-semibold">
              {goal.emergencyReserve && <ShieldCheck className="size-5 text-primary" role="img" aria-label="Reserva de emergência" />}
              {goal.name}
            </h3>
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
          {goal.emergencyReserve && (
            <p className="rounded-lg bg-muted px-3 py-2 text-sm">
              {goal.coverageMonthsHundredths != null ? (
                <>
                  Cobre <strong>{formatCoverage(goal.coverageMonthsHundredths)}</strong> dos seus gastos essenciais
                  {goal.monthlyEssentialCents ? ` (${formatBrl(goal.monthlyEssentialCents)} por mês, alvo de ${goal.reserveTargetMonths} meses)` : ''}
                </>
              ) : (
                'Sem gastos essenciais registrados para calcular a cobertura.'
              )}
            </p>
          )}
          <YieldLine
            goal={goal}
            actions={actions}
            onChanged={() => {
              setContributions(undefined)
            }}
          />
        </div>
        {editing && (
          <DetailsModal title="Editar meta" subtitle={goal.name} busy={actions.busy} onClose={() => setEditing(false)}>
            <GoalForm initial={goal} busy={actions.busy} error={actions.error} onSave={save} onCancel={() => setEditing(false)} />
          </DetailsModal>
        )}
        {contributing && (
          <DetailsModal
            title="Guardar na meta"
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
        {withdrawing && (
          <DetailsModal
            title="Retirar da meta"
            subtitle={`${goal.name} · ${formatBrl(goal.savedCents)} guardados`}
            busy={actions.busy}
            onClose={() => setWithdrawing(false)}
          >
            <WithdrawalForm
              goal={goal}
              actions={actions}
              onDone={() => {
                setWithdrawing(false)
                setContributions(undefined)
              }}
              onCancel={() => setWithdrawing(false)}
            />
          </DetailsModal>
        )}
        {!goal.archived && (
          <div className="flex flex-wrap gap-2">
            <Button variant="secondary" size="sm" icon={<Plus aria-hidden="true" />} disabled={actions.busy} onClick={() => setContributing(true)}>
              Guardar
            </Button>
            <Button
              variant="secondary"
              size="sm"
              icon={<Minus aria-hidden="true" />}
              disabled={actions.busy || goal.savedCents <= 0}
              onClick={() => setWithdrawing(true)}
            >
              Retirar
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
            Movimentações
          </Button>
          {contributions && (
            <ContributionList goal={goal} contributions={contributions} actions={actions} onChange={setContributions} onCollapse={() => setContributions(undefined)} />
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
        const saved = await actions.run(() => gateway.contribute(goal.id, { amountCents: cents, date: parsed }), 'Valor guardado. O saldo do mês foi reduzido.')
        if (saved) {
          setCents(null)
          setDate(todayIsoDate())
          onDone()
        }
      }}
    >
      {actions.error && <Alert tone="error" role="alert">{actions.error}</Alert>}
      <MoneyInput label="Valor a guardar" valueCents={cents} onChange={setCents} />
      <TextInput label="Data" type="date" value={date} onChange={(event) => setDate(event.target.value)} />
      <div className="form-actions">
        <Button variant="secondary" onClick={onCancel}>
          Cancelar
        </Button>
        <Button type="submit" disabled={!valid || actions.busy}>
          Guardar
        </Button>
      </div>
    </form>
  )
}

type WithdrawalFormProps = { goal: Goal; actions: GoalsActions; onDone: () => void; onCancel: () => void }

function WithdrawalForm({ goal, actions, onDone, onCancel }: WithdrawalFormProps) {
  const gateway = useGoalsGateway()
  const [cents, setCents] = useState<number | null>(null)
  const [date, setDate] = useState(todayIsoDate())
  const [note, setNote] = useState('')
  const parsed = fromIsoDate(date)
  const valid = cents !== null && cents > 0 && cents <= goal.savedCents && parsed !== null
  return (
    <form
      className="flex flex-col gap-4"
      aria-label={`Retirar de ${goal.name}`}
      onSubmit={async (event) => {
        event.preventDefault()
        if (!valid || cents === null || parsed === null) return
        const saved = await actions.run(
          () => gateway.withdraw(goal.id, { amountCents: cents, date: parsed, note: note.trim() === '' ? undefined : note.trim() }),
          'Valor retirado. O saldo do mês aumentou.',
        )
        if (saved) onDone()
      }}
    >
      {actions.error && <Alert tone="error" role="alert">{actions.error}</Alert>}
      <p className="text-sm text-muted-foreground">É uma transferência: o valor volta para o saldo do mês e não conta como receita.</p>
      <MoneyInput label="Valor a retirar" valueCents={cents} onChange={setCents} />
      <TextInput label="Data" type="date" value={date} onChange={(event) => setDate(event.target.value)} />
      <TextInput label="Motivo (opcional)" value={note} maxLength={120} onChange={(event) => setNote(event.target.value)} />
      <div className="form-actions">
        <Button variant="secondary" onClick={onCancel}>
          Cancelar
        </Button>
        <Button type="submit" disabled={!valid || actions.busy}>
          Retirar
        </Button>
      </div>
    </form>
  )
}

const kindClass: Record<GoalContribution['kind'], string> = {
  DEPOSIT: 'bg-secondary text-secondary-foreground',
  WITHDRAWAL: 'bg-muted text-muted-foreground',
  YIELD: 'bg-success-soft text-success-text',
}

type ContributionListProps = {
  goal: Goal
  contributions: GoalContribution[]
  actions: GoalsActions
  onChange: (contributions: GoalContribution[]) => void
  onCollapse: () => void
}

function ContributionList({ goal, contributions, actions, onChange, onCollapse }: ContributionListProps) {
  const gateway = useGoalsGateway()
  const [checking, setChecking] = useState<GoalContribution>()
  if (contributions.length === 0) return <p className="mt-2 text-sm text-muted-foreground">Nenhuma movimentação ainda.</p>
  return (
    <>
      <ul className="mt-2 flex flex-col divide-y divide-border/70" aria-label={`Movimentações de ${goal.name}`}>
        {contributions.map((item) => (
          <li key={item.id} className="flex items-center justify-between gap-3 py-2 text-sm">
            <span className="flex flex-col">
              <span className="flex items-center gap-2 font-medium">
                {formatBrl(Math.abs(item.amountCents))}
                <span className={cn('rounded-full px-2 py-0.5 text-xs font-medium', kindClass[item.kind])}>
                  {contributionKindLabels[item.kind]}
                </span>
                {item.automatic && <span className="rounded-full bg-muted px-2 py-0.5 text-xs font-medium text-muted-foreground">Automático</span>}
              </span>
              <span className="text-muted-foreground">
                {formatDate(item.date)} · {item.automatic ? 'lançado pelo Spendly' : item.registeredByName}
                {item.note ? ` · ${item.note}` : ''}
              </span>
            </span>
            <span className="flex items-center">
            {item.automatic && (
              <Button
              variant="ghost"
              size="sm"
              aria-label={`Conferir rendimento de ${formatBrl(item.amountCents)} com o banco`}
              disabled={actions.busy}
              onClick={() => setChecking(item)}
            >
                Conferir com o banco
              </Button>
            )}
            {goal.emergencyReserve && item.kind === 'DEPOSIT' && (
              <Button
                variant="ghost"
                size="sm"
                aria-label={`Marcar ${formatBrl(item.amountCents)} como rendimento`}
                title="Marcar como rendimento"
                disabled={actions.busy}
                onClick={() =>
                  actions.run(
                    async () => onChange((await gateway.setContributionKind(goal.id, item.id, { kind: 'YIELD' })).contributions),
                    'Movimentação marcada como rendimento.',
                  )
                }
              >
                <TrendingUp aria-hidden="true" />
              </Button>
            )}
            {!item.automatic && (
              <Button
                variant="ghost"
                size="sm"
                aria-label={`${item.amountCents < 0 ? 'Remover retirada de' : 'Remover aporte de'} ${formatBrl(Math.abs(item.amountCents))}`}
                disabled={actions.busy}
                onClick={() =>
                  actions.run(async () => onChange((await gateway.removeContribution(goal.id, item.id)).contributions), 'Aporte removido.')
                }
              >
                <Trash2 aria-hidden="true" />
              </Button>
            )}
            </span>
          </li>
        ))}
      </ul>
      {checking && (
        <AdjustYield
          goal={goal}
          actions={actions}
          checking={checking}
          onCancel={() => setChecking(undefined)}
          onDone={() => {
            setChecking(undefined)
            onCollapse()
          }}
        />
      )}
    </>
  )
}
