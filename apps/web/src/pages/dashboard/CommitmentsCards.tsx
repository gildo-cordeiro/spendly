import type { InstallmentPurchase, MonthlySummary } from '@spendly/api-client'
import { AlertTriangle, ChevronDown } from 'lucide-react'
import { useState } from 'react'
import { Card } from '../../components/ui'
import { cn } from '../../lib/cn'
import { toIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { type ReferenceMonth, formatReferenceMonth } from '../../lib/referenceMonth'
import { shareWidth } from '../../lib/share'
import { budgetGroupLabels } from '../categories/categoryAppearance'
import { ErrorMessage } from '../ErrorMessage'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { useApiResource } from '../expenses/useApiResource'

const dueDate = new Intl.DateTimeFormat('pt-BR', { day: '2-digit', month: '2-digit' })

export function CommitmentsCard({ summary }: { summary: MonthlySummary }) {
  const [open, setOpen] = useState(false)
  const { nextMonthInstallments: installments, nextMonthRecurring: recurring } = summary
  const monthName = formatReferenceMonth(summary.nextMonth as ReferenceMonth).toLocaleLowerCase('pt-BR')
  const empty = summary.committedCents === 0

  return (
    <Card heading={`Compromissos de ${monthName}`}>
      {empty ? (
        <p className="text-sm text-muted-foreground">Nenhuma parcela ou despesa fixa prevista para {monthName}.</p>
      ) : (
        <div className="flex flex-col gap-4">
          <div className="flex flex-col">
            <span className="text-3xl font-bold tabular-nums">{formatBrl(summary.committedCents)}</span>
            <span className="text-xs text-muted-foreground">Previsão de compromissos já conhecidos, não o saldo.</span>
          </div>
          <dl className="flex flex-col gap-2 text-sm">
            <div className="flex items-baseline justify-between gap-3">
              <dt>
                Parcelas
                <span className="text-xs text-muted-foreground"> · {installments.purchases.length} {installments.purchases.length === 1 ? 'compra' : 'compras'}</span>
              </dt>
              <dd className="font-semibold tabular-nums">{formatBrl(installments.totalCents)}</dd>
            </div>
            <div className="flex items-baseline justify-between gap-3">
              <dt>
                Despesas fixas
                <span className="text-xs text-muted-foreground"> · {recurring.items.length} {recurring.items.length === 1 ? 'despesa' : 'despesas'}</span>
              </dt>
              <dd className="font-semibold tabular-nums">{formatBrl(recurring.totalCents)}</dd>
            </div>
          </dl>
          <button
            type="button"
            aria-expanded={open}
            onClick={() => setOpen((value) => !value)}
            className="flex items-center gap-1 self-start rounded-lg text-sm font-medium text-primary outline-none focus-visible:ring-2 focus-visible:ring-ring"
          >
            {open ? 'Ocultar detalhes' : 'Ver detalhes'}
            <ChevronDown className={cn('size-4 transition-transform duration-200', open && 'rotate-180')} aria-hidden="true" />
          </button>
          {open && (
            <div className="flex flex-col gap-5">
              {installments.purchases.length > 0 && (
                <section aria-label="Parcelas">
                  <h3 className="mb-2 text-sm font-semibold">Parcelas</h3>
                  <ul className="flex flex-col gap-4">
                    {installments.purchases.map((purchase) => (
                      <PurchaseRow key={purchase.expenseId} purchase={purchase} />
                    ))}
                  </ul>
                </section>
              )}
              {recurring.items.length > 0 && (
                <section aria-label="Despesas fixas">
                  <h3 className="mb-2 text-sm font-semibold">Despesas fixas</h3>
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
                </section>
              )}
            </div>
          )}
        </div>
      )}
    </Card>
  )
}

function PurchaseRow({ purchase }: { purchase: InstallmentPurchase }) {
  const progress = Math.round((purchase.paidCount / purchase.installmentCount) * 10000)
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
          className="h-full rounded-full bg-linear-to-r from-primary to-accent transition-[width] duration-500 ease-out"
          style={{ width: shareWidth(progress) }}
        />
      </div>
    </li>
  )
}

export function AttentionCard({ month }: { month: ReferenceMonth }) {
  const gateway = useExpensesGateway()
  const plan = useApiResource(`attention-plan:${month}`, () => gateway.monthlyPlan(month))
  if (plan.failure) {
    return (
      <Card heading="Atenção neste mês">
        <ErrorMessage failure={plan.failure} onRetry={plan.reload} />
      </Card>
    )
  }
  const groups = (plan.data?.groups ?? []).filter((group) => group.status !== 'ON_TRACK')
  if (groups.length === 0) return null
  return (
    <Card heading="Atenção neste mês">
      <ul className="flex flex-col gap-3">
        {groups.map((group) => {
          const exceeded = group.status === 'EXCEEDED'
          return (
            <li key={group.budgetGroup} className="flex items-start gap-3">
              <AlertTriangle className={cn('mt-0.5 size-4 shrink-0', exceeded ? 'text-danger-text' : 'text-warning-text')} aria-hidden="true" />
              <span className="flex flex-col text-sm">
                <span className="font-medium">
                  {budgetGroupLabels[group.budgetGroup]}: {exceeded ? 'passou do planejado' : 'perto do limite'}
                </span>
                <span className="text-xs text-muted-foreground tabular-nums">
                  {formatBrl(group.usedCents)} de {formatBrl(group.plannedCents)} · {`${Math.round(group.usedBasisPoints / 100)}%`}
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
