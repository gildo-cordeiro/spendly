import { CreditCard } from 'lucide-react'
import { Card } from '../../components/ui'
import { formatBrl } from '../../lib/money'
import { type ReferenceMonth } from '../../lib/referenceMonth'
import { formatShare, shareWidth } from '../../lib/share'
import { ErrorMessage } from '../ErrorMessage'
import { paymentMethodLabels } from '../expenses/expenseLabels'
import { type ExpenseScope, useExpensesGateway } from '../expenses/expensesGateway'
import { useApiResource } from '../expenses/useApiResource'
import { Indicators } from '../planning/PlanCard'

export function PaymentMethodCard({ month, scope }: { month: ReferenceMonth; scope: ExpenseScope | undefined }) {
  const gateway = useExpensesGateway()
  const distribution = useApiResource(`distribution:${month}:${scope ?? ''}`, () => gateway.monthDistribution(month, scope))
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
          {shares.map((share) => (
            <li key={share.paymentMethod} className="flex flex-col gap-2">
              <div className="flex items-baseline justify-between gap-3">
                <span className="font-medium">{paymentMethodLabels[share.paymentMethod]}</span>
                <span className="flex flex-col items-end">
                  <span className="font-semibold tabular-nums">{formatBrl(share.totalCents)}</span>
                  <span className="text-xs text-muted-foreground tabular-nums">{formatShare(share.shareBasisPoints)} do mês</span>
                </span>
              </div>
              <div className="h-2 overflow-hidden rounded-full bg-muted" aria-hidden="true">
                <div className="h-full rounded-full bg-accent transition-[width] duration-500" style={{ width: shareWidth(share.shareBasisPoints) }} />
              </div>
            </li>
          ))}
        </ul>
      )}
    </Card>
  )
}

export function PlanTargetsCard({ month }: { month: ReferenceMonth }) {
  const gateway = useExpensesGateway()
  const plan = useApiResource(`dashboard-plan:${month}`, () => gateway.monthlyPlan(month))
  return (
    <Card heading="Metas do 50/30/20">
      {plan.failure ? (
        <ErrorMessage failure={plan.failure} onRetry={plan.reload} />
      ) : !plan.data ? (
        plan.loading ? (
          <div className="h-32 animate-pulse rounded-2xl bg-muted" role="status" aria-label="Carregando metas" />
        ) : (
          <p className="text-sm text-muted-foreground">Defina a renda do mês em Planejamento para acompanhar as metas.</p>
        )
      ) : (
        <Indicators plan={plan.data} />
      )}
    </Card>
  )
}

