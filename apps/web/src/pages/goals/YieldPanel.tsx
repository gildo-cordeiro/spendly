import type { Goal, GoalContribution } from '@spendly/api-client'
import { useState } from 'react'
import { Alert, Button, DetailsModal, MoneyInput, TextInput } from '../../components/app'
import { formatDate, fromIsoDate, todayIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { formatAnnualRate, monthName } from './goalLabels'
import type { GoalsActions } from './GoalsPage'
import { useGoalsGateway } from './goalsGateway'

type YieldProps = { goal: Goal; actions: GoalsActions; onChanged: () => void }

export function YieldLine({ goal, actions, onChanged }: YieldProps) {
  const [open, setOpen] = useState(false)
  const estimate = goal.yieldEstimate
  if (!goal.emergencyReserve || !estimate) return null
  return (
    <>
      <p className="flex items-center justify-between gap-2 text-sm text-muted-foreground">
        <span>
          Rendimento estimado <strong className="font-medium text-success-text">+ {formatBrl(estimate.netCents)}</strong> desde{' '}
          {formatDate(estimate.sinceDate)}
        </span>
        <Button variant="ghost" size="sm" onClick={() => setOpen(true)}>
          Detalhes
        </Button>
      </p>
      {open && (
        <YieldDetails
          goal={goal}
          actions={actions}
          onClose={() => setOpen(false)}
          onChanged={() => {
            setOpen(false)
            onChanged()
          }}
        />
      )}
    </>
  )
}

function YieldDetails({ goal, actions, onClose, onChanged }: YieldProps & { onClose: () => void }) {
  const gateway = useGoalsGateway()
  const estimate = goal.yieldEstimate
  const [percent, setPercent] = useState(String(goal.cdiPercent ?? 100))
  const [adjusting, setAdjusting] = useState(false)
  if (!estimate) return null
  const parsed = /^\d{1,3}$/.test(percent.trim()) ? Number(percent) : null
  const percentValid = parsed !== null && parsed >= 1 && parsed <= 200
  const changed = percentValid && parsed !== goal.cdiPercent

  async function savePercent() {
    if (!percentValid) return
    const saved = await actions.run(
      () =>
        gateway.update(goal.id, {
          name: goal.name,
          targetCents: goal.targetCents,
          deadline: goal.deadline,
          reserveTargetMonths: goal.reserveTargetMonths ?? undefined,
          cdiPercent: parsed,
        }),
      'Percentual do CDI salvo.',
    )
    if (saved) onChanged()
  }

  if (adjusting) {
    return <AdjustYield goal={goal} actions={actions} onCancel={() => setAdjusting(false)} onDone={onChanged} />
  }
  return (
    <DetailsModal title="Rendimento da reserva" subtitle={`Estimativa a ${goal.cdiPercent ?? 100}% do CDI`} busy={actions.busy} onClose={onClose}>
      <div className="flex flex-col gap-4">
        {actions.error && <Alert tone="error" role="alert">{actions.error}</Alert>}
        <dl className="flex flex-col gap-2 text-sm">
          <div className="flex justify-between">
            <dt className="text-muted-foreground">Rendimento bruto</dt>
            <dd>{formatBrl(estimate.grossCents)}</dd>
          </div>
          {estimate.iofCents > 0 && (
            <div className="flex justify-between">
              <dt className="text-muted-foreground">IOF</dt>
              <dd>− {formatBrl(estimate.iofCents)}</dd>
            </div>
          )}
          <div className="flex justify-between">
            <dt className="text-muted-foreground">Imposto de renda</dt>
            <dd>− {formatBrl(estimate.irCents)}</dd>
          </div>
          <div className="flex justify-between font-medium">
            <dt>Rendimento líquido</dt>
            <dd className="text-success-text">{formatBrl(estimate.netCents)}</dd>
          </div>
          <div className="flex justify-between">
            <dt className="text-muted-foreground">CDI</dt>
            <dd>
              {formatAnnualRate(estimate.cdiAnnualBasisPoints)} (até {formatDate(estimate.ratesUpTo)})
            </dd>
          </div>
        </dl>
        <TextInput
          label="Quanto do CDI a caixinha rende (%)"
          inputMode="numeric"
          value={percent}
          error={percentValid ? undefined : 'Informe de 1 a 200.'}
          onChange={(event) => setPercent(event.target.value)}
        />
        <p className="text-sm text-muted-foreground">
          É só uma estimativa e não entra no saldo do mês. Para igualar ao banco, ajuste ao saldo real.
        </p>
        <div className="form-actions">
          <Button variant="secondary" disabled={actions.busy} onClick={() => setAdjusting(true)}>
            Ajustar ao saldo real
          </Button>
          {changed ? (
            <Button disabled={actions.busy} onClick={savePercent}>
              Salvar
            </Button>
          ) : (
            <Button onClick={onClose}>Fechar</Button>
          )}
        </div>
      </div>
    </DetailsModal>
  )
}

type AdjustYieldProps = {
  goal: Goal
  actions: GoalsActions
  onCancel: () => void
  onDone: () => void
  checking?: GoalContribution
}

export function AdjustYield({ goal, actions, onCancel, onDone, checking }: AdjustYieldProps) {
  const gateway = useGoalsGateway()
  const [cents, setCents] = useState<number | null>(null)
  const [date, setDate] = useState(todayIsoDate())
  const parsed = fromIsoDate(date)
  const difference = cents === null ? null : cents - goal.savedCents
  const valid = cents !== null && parsed !== null && difference !== 0
  return (
    <DetailsModal
      title={checking ? `Conferir rendimento de ${monthName(checking.date)}` : 'Ajustar ao saldo real'}
      subtitle={goal.name} busy={actions.busy}
      onClose={onCancel}
    >
      <form
        className="flex flex-col gap-4"
        aria-label={checking ? 'Conferir rendimento' : 'Ajustar ao saldo real'}
        onSubmit={async (event) => {
          event.preventDefault()
          if (!valid || cents === null || parsed === null) return
          const saved = await actions.run(() => gateway.adjustYield(goal.id, { balanceCents: cents, date: parsed }), 'Reserva ajustada ao saldo do banco.')
          if (saved) onDone()
        }}
      >
        {actions.error && <Alert tone="error" role="alert">{actions.error}</Alert>}
        <MoneyInput label="Saldo no banco hoje" valueCents={cents} onChange={setCents} />
        <TextInput label="Data" type="date" value={date} onChange={(event) => setDate(event.target.value)} />
        <dl className="flex flex-col gap-2 text-sm">
          {checking && (
            <div className="flex justify-between">
              <dt className="text-muted-foreground">Rendimento lançado</dt>
              <dd className="text-success-text">+ {formatBrl(checking.amountCents)}</dd>
            </div>
          )}
          <div className="flex justify-between">
            <dt className="text-muted-foreground">Guardado registrado</dt>
            <dd>{formatBrl(goal.savedCents)}</dd>
          </div>
          {difference !== null && (
            <div className="flex justify-between">
              <dt className="text-muted-foreground">Rendimento real</dt>
              <dd className={difference >= 0 ? 'text-success-text' : 'text-destructive-text'}>
                {difference >= 0 ? '+ ' : '− '}
                {formatBrl(Math.abs(difference))}
              </dd>
            </div>
          )}
        </dl>
        <p className="text-sm text-muted-foreground">
          {difference === 0
            ? 'O saldo informado é igual ao guardado; não há o que ajustar.'
            : difference !== null && difference < 0
              ? 'A reserva diminui e o saldo do mês não muda.'
              : 'Lança o rendimento como receita e guarda o mesmo valor na reserva. O saldo do mês não muda.'}
        </p>
        <div className="form-actions">
          <Button variant="secondary" onClick={onCancel}>
            {checking ? 'Está certo' : 'Cancelar'}
          </Button>
          <Button type="submit" disabled={!valid || actions.busy}>
            {checking ? 'Corrigir para o saldo do banco' : 'Confirmar ajuste'}
          </Button>
        </div>
      </form>
    </DetailsModal>
  )
}
