import type { GroupIndicator, MonthlyPlan } from '@spendly/api-client'
import { useState } from 'react'
import { Button, Card, MoneyInput, TextInput } from '../../components/ui'
import { cn } from '../../lib/cn'
import { formatBrl } from '../../lib/money'
import { parsePercentBasisPoints, percentFieldText } from '../../lib/percent'
import { formatShare, formatUsage, usageWidth } from '../../lib/share'
import { useExpensesGateway } from '../expenses/expensesGateway'
import type { PlanningActions } from './PlanningPage'

const groupLabels: Record<GroupIndicator['budgetGroup'], string> = {
  NEEDS: 'Necessidades',
  WANTS: 'Desejos',
  SAVINGS: 'Poupança',
  UNCLASSIFIED: 'Sem classificação',
}

const groupTones: Record<GroupIndicator['budgetGroup'], string> = {
  NEEDS: 'bg-primary',
  WANTS: 'bg-accent',
  SAVINGS: 'bg-primary',
  UNCLASSIFIED: 'bg-muted-foreground/40',
}

const statusLabels: Record<GroupIndicator['status'], string> = {
  ON_TRACK: 'dentro do planejado',
  NEAR_LIMIT: 'perto do limite',
  EXCEEDED: 'acima do planejado',
}

const defaults = { NEEDS: 5000, WANTS: 3000, SAVINGS: 2000 } as const

type PlanCardProps = { month: string; plan: MonthlyPlan | null; actions: PlanningActions }

export function PlanCard({ month, plan, actions }: PlanCardProps) {
  const gateway = useExpensesGateway()
  const basisPointsOf = (group: keyof typeof defaults) =>
    plan?.groups.find((item) => item.budgetGroup === group)?.basisPoints ?? defaults[group]
  const [income, setIncome] = useState<number | null>(plan?.incomeCents ?? null)
  const [needs, setNeeds] = useState(percentFieldText(basisPointsOf('NEEDS')))
  const [wants, setWants] = useState(percentFieldText(basisPointsOf('WANTS')))
  const [savings, setSavings] = useState(percentFieldText(basisPointsOf('SAVINGS')))
  const parsed = [needs, wants, savings].map(parsePercentBasisPoints)
  const valid = income !== null && income > 0 && parsed.every((value) => value !== null)

  function save() {
    const [needsBasisPoints, wantsBasisPoints, savingsBasisPoints] = parsed
    if (income === null || needsBasisPoints === null || wantsBasisPoints === null || savingsBasisPoints === null) return
    return actions.run(
      () => gateway.setMonthlyPlan(month, { incomeCents: income, needsBasisPoints, wantsBasisPoints, savingsBasisPoints }),
      'Planejamento salvo.',
    )
  }

  return (
    <Card heading="Renda e método 50/30/20" className="desk:col-span-2">
      <div className="flex flex-col gap-6">
        <div className="flex flex-col gap-4">
          <MoneyInput label="Renda do mês" valueCents={income} onChange={setIncome} disabled={actions.busy} />
          <div className="grid gap-4 sm:grid-cols-3">
            <TextInput label="Necessidades (%)" inputMode="decimal" value={needs} onChange={(e) => setNeeds(e.target.value)} disabled={actions.busy} />
            <TextInput label="Desejos (%)" inputMode="decimal" value={wants} onChange={(e) => setWants(e.target.value)} disabled={actions.busy} />
            <TextInput label="Poupança (%)" inputMode="decimal" value={savings} onChange={(e) => setSavings(e.target.value)} disabled={actions.busy} />
          </div>
          <div className="flex flex-wrap gap-3">
            <Button disabled={!valid || actions.busy} onClick={save}>
              Salvar planejamento
            </Button>
            <Button
              variant="secondary"
              disabled={actions.busy}
              onClick={() => actions.run(() => gateway.repeatPreviousPlan(month), 'Planejamento repetido do mês anterior.')}
            >
              Repetir do mês anterior
            </Button>
            {plan && (
              <Button
                variant="secondary"
                disabled={actions.busy}
                onClick={() => actions.run(() => gateway.deleteMonthlyPlan(month), 'Planejamento removido.')}
              >
                Remover planejamento
              </Button>
            )}
          </div>
        </div>
        {plan ? <Indicators plan={plan} /> : <p className="text-sm text-muted-foreground">Informe a renda para ver os indicadores de cada grupo.</p>}
      </div>
    </Card>
  )
}

export function Indicators({ plan }: { plan: MonthlyPlan }) {
  return (
    <div className="flex flex-col gap-4" role="list" aria-label="Indicadores do 50/30/20">
      {plan.groups.map((group) => {
        const exceeded = group.status === 'EXCEEDED'
        const label = groupLabels[group.budgetGroup]
        return (
          <div
            key={group.budgetGroup}
            role="listitem"
            aria-label={`${label}, ${formatShare(group.basisPoints)} da renda: ${formatBrl(group.usedCents)} de ${formatBrl(group.plannedCents)}, ${statusLabels[group.status]}`}
            className="flex flex-col gap-1.5"
          >
            <div className="flex flex-wrap items-baseline justify-between gap-2 text-sm" aria-hidden="true">
              <span className="font-medium">
                {label} · {formatShare(group.basisPoints)}
              </span>
              <span className={cn('text-muted-foreground', exceeded && 'font-medium text-destructive-text')}>
                {formatBrl(group.usedCents)} de {formatBrl(group.plannedCents)} · {formatUsage(group.usedBasisPoints)} · {statusLabels[group.status]}
              </span>
            </div>
            <div className="h-2 overflow-hidden rounded-full bg-secondary" aria-hidden="true">
              <div
                className={cn('h-full rounded-full transition-[width] duration-500', exceeded ? 'bg-destructive' : groupTones[group.budgetGroup])}
                style={{ width: usageWidth(group.usedBasisPoints) }}
              />
            </div>
          </div>
        )
      })}
      {plan.unclassifiedCents > 0 && (
        <p className="text-sm text-muted-foreground">Sem classificação: {formatBrl(plan.unclassifiedCents)}</p>
      )}
    </div>
  )
}
