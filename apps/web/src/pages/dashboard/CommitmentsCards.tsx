import type { InstallmentPurchase, MonthlyPlan, MonthlySummary } from '@spendly/api-client'
import { AlertTriangle, ChevronRight } from 'lucide-react'
import { type ReactNode, useState } from 'react'
import { Link } from 'react-router'
import { Card, DetailsModal } from '../../components/app'
import { buttonVariants } from '../../components/app/buttonVariants'
import { cn } from '../../lib/utils'
import { toIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { formatReferenceMonth } from '../../lib/referenceMonth'
import { formatUsage, shareWidth } from '../../lib/share'
import { budgetGroupLabels } from '../categories/categoryAppearance'
import { ErrorMessage } from '../ErrorMessage'
import type { ApiResource } from '../expenses/useApiResource'

const dueDate = new Intl.DateTimeFormat('pt-BR', { day: '2-digit', month: '2-digit' })

export function CommitmentsSection({ summary }: { summary: MonthlySummary }) {
  const { nextMonthInstallments: installments, nextMonthRecurring: recurring } = summary
  const monthName = formatReferenceMonth(summary.nextMonth)
  const purchaseCount = installments.purchases.length
  const recurringCount = recurring.items.length

  return (
    <section aria-label={`Compromissos de ${monthName.toLocaleLowerCase('pt-BR')}`} className="flex flex-col gap-3">
      <h2 className="text-xs font-bold tracking-wide text-muted-foreground uppercase">
        Compromissos do próximo mês · {monthName}
      </h2>
      <div className="grid items-start gap-4 sm:grid-cols-2">
        <CommitmentCard
          heading="Parcelas"
          monthName={monthName}
          totalCents={installments.totalCents}
          summaryText={
            purchaseCount === 0
              ? 'Nenhuma parcela prevista'
              : `${purchaseCount} ${purchaseCount === 1 ? 'compra parcelada prevista' : 'compras parceladas previstas'}`
          }
          expandable={purchaseCount > 0}
        >
          <ul className="flex flex-col gap-4">
            {installments.purchases.map((purchase) => (
              <PurchaseRow key={purchase.expenseId} purchase={purchase} />
            ))}
          </ul>
        </CommitmentCard>
        <CommitmentCard
          heading="Despesas fixas"
          monthName={monthName}
          totalCents={recurring.totalCents}
          summaryText={
            recurringCount === 0
              ? 'Nenhuma despesa fixa prevista'
              : `${recurringCount} ${recurringCount === 1 ? 'despesa recorrente prevista' : 'despesas recorrentes previstas'}`
          }
          expandable={recurringCount > 0}
        >
          <ul className="flex flex-col gap-2">
            {recurring.items.map((item) => (
              <li key={item.id} className="flex items-baseline justify-between gap-3 text-sm">
                <span className="flex min-w-0 flex-col">
                  <span className="truncate font-medium">{item.description}</span>
                  <span className="text-xs text-muted-foreground">
                    Vence em {dueDate.format(item.dueDate)} · {item.category.name}
                  </span>
                </span>
                <span className="font-semibold tabular-nums">{formatBrl(item.amountCents)}</span>
              </li>
            ))}
          </ul>
        </CommitmentCard>
      </div>
      <p className="flex items-baseline justify-between gap-3 px-1 text-sm">
        <span className="text-muted-foreground">Total comprometido (previsão)</span>
        <span className="font-bold tabular-nums">{formatBrl(summary.committedCents)}</span>
      </p>
    </section>
  )
}

function CommitmentCard({
  heading,
  monthName,
  totalCents,
  summaryText,
  expandable,
  children,
}: {
  heading: string
  monthName: string
  totalCents: number
  summaryText: string
  expandable: boolean
  children: ReactNode
}) {
  const [open, setOpen] = useState(false)
  return (
    <Card heading={heading}>
      <div className="flex flex-col gap-2">
        <span className="text-2xl font-bold tabular-nums">{formatBrl(totalCents)}</span>
        <span className="text-xs text-muted-foreground">{summaryText}</span>
        {expandable && (
          <button
            type="button"
            aria-haspopup="dialog"
            onClick={() => setOpen(true)}
            className="flex items-center gap-1 self-start rounded-lg text-sm font-medium text-primary outline-none focus-visible:ring-2 focus-visible:ring-ring"
          >
            Ver detalhes
            <ChevronRight className="size-4" aria-hidden="true" />
          </button>
        )}
        {open && (
          <DetailsModal title={heading} subtitle={`${monthName} · ${formatBrl(totalCents)}`} onClose={() => setOpen(false)}>
            {children}
          </DetailsModal>
        )}
      </div>
    </Card>
  )
}

function PurchaseRow({ purchase }: { purchase: InstallmentPurchase }) {
  const progress = purchase.installmentCount > 0 ? Math.round((purchase.paidCount / purchase.installmentCount) * 10000) : 0
  return (
    <li className="flex flex-col gap-2">
      <div className="flex items-baseline justify-between gap-3">
        <span className="flex min-w-0 flex-col">
          <span className="truncate font-medium">{purchase.description}</span>
          <span className="text-xs text-muted-foreground">
            {purchase.paidCount}/{purchase.installmentCount} pagas · próxima: {purchase.nextNumber}ª parcela, vence em{' '}
            <time dateTime={toIsoDate(purchase.dueDate)}>{dueDate.format(purchase.dueDate)}</time>
            {purchase.remainingCount > 0 && ` · restam ${purchase.remainingCount}`}
          </span>
        </span>
        <span className="font-semibold tabular-nums">{formatBrl(purchase.amountCents)}</span>
      </div>
      <div
        className="h-2 overflow-hidden rounded-full bg-muted"
        role="progressbar"
        aria-label={`${purchase.description}: ${purchase.paidCount} de ${purchase.installmentCount} parcelas pagas`}
        aria-valuemin={0}
        aria-valuemax={purchase.installmentCount}
        aria-valuenow={purchase.paidCount}
      >
        <div
          className="h-full rounded-full bg-linear-to-r from-primary to-lilac transition-[width] duration-500 ease-out"
          style={{ width: shareWidth(progress) }}
        />
      </div>
    </li>
  )
}

export function AttentionCard({ plan }: { plan: ApiResource<MonthlyPlan> }) {
  if (plan.failure) {
    return (
      <Card heading="Atenção neste mês">
        <ErrorMessage failure={plan.failure} onRetry={plan.reload} />
      </Card>
    )
  }
  if (!plan.data || plan.data.incomeCents === 0) {
    return (
      <Card heading="Atenção neste mês">
        <div className="flex flex-col gap-3">
          <p className="text-sm text-muted-foreground">
            {plan.loading ? 'Carregando o planejamento…' : 'Cadastre as receitas do mês para acompanhar os grupos 50/30/20.'}
          </p>
          {!plan.loading && (
            <Link to="/planejamento" className={cn(buttonVariants({ variant: 'secondary', size: 'sm' }), 'self-start')}>
              Ver planejamento
            </Link>
          )}
        </div>
      </Card>
    )
  }
  const groups = plan.data.groups.filter((group) => group.status !== 'ON_TRACK')
  if (groups.length === 0) {
    return (
      <Card heading="Atenção neste mês">
        <p className="text-sm text-muted-foreground">Nada pede atenção agora. Tudo dentro do planejado.</p>
      </Card>
    )
  }
  return (
    <Card heading="Atenção neste mês">
      <ul className="flex flex-col gap-3">
        {groups.map((group) => {
          const exceeded = group.status === 'EXCEEDED'
          return (
            <li key={group.budgetGroup} className="flex items-start gap-3">
              <AlertTriangle className={cn('mt-0.5 size-4 shrink-0', exceeded ? 'text-destructive-text' : 'text-warning-text')} aria-hidden="true" />
              <span className="flex flex-col text-sm">
                <span className="font-medium">
                  {budgetGroupLabels[group.budgetGroup]}: {exceeded ? 'passou do planejado' : 'perto do limite'}
                </span>
                <span className="text-xs text-muted-foreground tabular-nums">
                  {formatBrl(group.usedCents)} de {formatBrl(group.plannedCents)} · {formatUsage(group.usedBasisPoints)}
                  {exceeded && ` · excedeu ${formatBrl(-group.remainingCents)}`}
                </span>
              </span>
            </li>
          )
        })}
      </ul>
    </Card>
  )
}
