import type { Budget } from '@spendly/api-client'
import { useState } from 'react'
import { Button, Card, MoneyInput } from '../../components/ui'
import { formatReferenceMonth } from '../../lib/referenceMonth'
import { useExpensesGateway } from '../expenses/expensesGateway'
import type { PlanningActions } from './PlanningPage'

type BudgetCardProps = { month: string; budget: Budget | null; actions: PlanningActions }

export function BudgetCard({ month, budget, actions }: BudgetCardProps) {
  const gateway = useExpensesGateway()
  const [cents, setCents] = useState<number | null>(budget?.amountCents ?? null)
  const valid = cents !== null && cents > 0
  return (
    <Card heading="Orçamento do mês">
      <div className="flex flex-col gap-4">
        <p className="text-sm text-muted-foreground">
          Quanto você quer gastar em {formatReferenceMonth(month)}. O saldo e o percentual usado aparecem no dashboard.
        </p>
        <MoneyInput label="Orçamento" valueCents={cents} onChange={setCents} disabled={actions.busy} />
        <div className="flex flex-wrap gap-3">
          <Button
            disabled={!valid || actions.busy}
            onClick={() => cents !== null && actions.run(() => gateway.setBudget(month, cents), 'Orçamento salvo.')}
          >
            Salvar orçamento
          </Button>
          <Button
            variant="secondary"
            disabled={actions.busy}
            onClick={() => actions.run(() => gateway.repeatPreviousBudget(month), 'Orçamento repetido do mês anterior.')}
          >
            Repetir do mês anterior
          </Button>
          {budget && (
            <Button
              variant="secondary"
              disabled={actions.busy}
              onClick={() => actions.run(() => gateway.deleteBudget(month), 'Orçamento removido.')}
            >
              Remover orçamento
            </Button>
          )}
        </div>
      </div>
    </Card>
  )
}
