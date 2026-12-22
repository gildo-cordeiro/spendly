import type { MonthlyPlan } from '@spendly/api-client'
import { CreditCard } from 'lucide-react'
import type { CSSProperties } from 'react'
import { Card } from '../../components/ui'
import { formatBrl } from '../../lib/money'
import { type ReferenceMonth } from '../../lib/referenceMonth'
import { formatShare, shareWidth } from '../../lib/share'
import { ErrorMessage } from '../ErrorMessage'
import { paymentMethodLabels } from '../expenses/expenseLabels'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { type ApiResource, useApiResource } from '../expenses/useApiResource'
import { Indicators } from '../planning/PlanCard'

export function PaymentMethodCard({ month }: { month: ReferenceMonth }) {
  const gateway = useExpensesGateway()
  const distribution = useApiResource(`distribution:${month}`, () => gateway.monthDistribution(month))
  const shares = distribution.data?.byPaymentMethod ?? []
  return (
    <Card heading="Despesas por forma de pagamento">
      {distribution.failure ? (
        <ErrorMessage failure={distribution.failure} onRetry={distribution.reload} />
      ) : !distribution.data ? (
        <div className="h-32 animate-pulse rounded-2xl bg-muted" role="status" aria-label="Carregando formas de pagamento" />
      ) : shares.length === 0 ? (
        <p className="flex items-center gap-2 text-sm text-muted-foreground">
          <CreditCard className="size-4" aria-hidden="true" />
          Sem despesas neste mês.
        </p>
      ) : (
        <ul className="flex flex-col gap-4">
          {shares.map((share, index) => (
            <li key={share.paymentMethod} className="flex flex-col gap-2" style={{ '--i': index } as CSSProperties}>
              <div className="flex items-baseline justify-between gap-3">
                <span className="font-medium">{paymentMethodLabels[share.paymentMethod]}</span>
                <span className="flex flex-col items-end">
                  <span className="font-semibold tabular-nums">{formatBrl(share.totalCents)}</span>
                  <span className="text-xs text-muted-foreground tabular-nums">{formatShare(share.shareBasisPoints)} do mês</span>
                </span>
              </div>
              <div className="h-2 overflow-hidden rounded-full bg-muted" aria-hidden="true">
                <div className="chart-grow-x h-full rounded-full bg-accent" style={{ width: shareWidth(share.shareBasisPoints) }} />
              </div>
            </li>
          ))}
        </ul>
      )}
    </Card>
  )
}

export function PlanTargetsCard({ plan }: { plan: ApiResource<MonthlyPlan> }) {
  return (
    <Card heading="Metas do 50/30/20">
      {plan.failure ? (
        <ErrorMessage failure={plan.failure} onRetry={plan.reload} />
      ) : !plan.data || plan.data.incomeCents === 0 ? (
        plan.loading ? (
          <div className="h-32 animate-pulse rounded-2xl bg-muted" role="status" aria-label="Carregando metas" />
        ) : (
          <p className="text-sm text-muted-foreground">Cadastre as receitas do mês para acompanhar as metas.</p>
        )
      ) : (
        <Indicators plan={plan.data} />
      )}
    </Card>
  )
}

