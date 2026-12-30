import type { ForecastDayTotal, ForecastItem, MonthlySummary } from '@spendly/api-client'
import { ChevronRight } from 'lucide-react'
import { useState } from 'react'
import { CountUp } from '../../components/charts/CountUp'
import { Card, DetailsModal } from '../../components/app'
import { cn } from '../../lib/utils'
import { toIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { formatShare, shareWidth } from '../../lib/share'
import { CategoryBadge } from '../categories/CategoryBadge'
import { SpendableHeadline, SpendableSetup } from './SpendableHeadline'

const shortDate = new Intl.DateTimeFormat('pt-BR', { day: '2-digit', month: '2-digit' })
const dayHeading = new Intl.DateTimeFormat('pt-BR', { weekday: 'long', day: '2-digit', month: '2-digit' })
const PREVIEW_COUNT = 6

type Slice = { label: string; cents: number; basisPoints: number; swatch: string }


export function ForecastCard({ summary, onChanged }: { summary: MonthlySummary; onChanged: () => void }) {
  const { forecast, spendable } = summary
  const spendableMode = Boolean(spendable) || summary.spendableSetupPending
  const { shares } = forecast
  const negative = forecast.balanceCents < 0
  const transfers = forecast.transfersCents
  const slices: Slice[] = [
    { label: 'Já gasto', cents: forecast.spentCents, basisPoints: shares.spentBasisPoints, swatch: 'bg-primary' },
    { label: 'Compras e parcelas a vencer', cents: forecast.upcomingInstallmentsCents, basisPoints: shares.upcomingInstallmentsBasisPoints, swatch: 'bg-[var(--mascot-blue)]' },
    { label: 'Fixas a vencer', cents: forecast.upcomingFixedCents, basisPoints: shares.upcomingFixedBasisPoints, swatch: 'bg-warning' },
    ...(transfers > 0
      ? [{ label: 'Guardado em metas', cents: transfers, basisPoints: shares.transfersBasisPoints, swatch: 'bg-secondary-foreground' }]
      : []),
  ]
  const balanceSlice: Slice = {
    label: negative ? 'Falta' : 'Saldo previsto',
    cents: Math.abs(forecast.balanceCents),
    basisPoints: shares.balanceBasisPoints,
    swatch: negative ? 'bg-destructive' : 'bg-success',
  }
  const barSlices = spendableMode ? slices : [...slices, balanceSlice]

  return (
    <Card heading={spendableMode ? 'Saldo livre' : 'Previsão do mês'}>
      <div className="grid grid-cols-[minmax(0,1fr)] gap-8 lg:grid-cols-[minmax(0,1fr)_minmax(0,1fr)]">
        <div className="flex flex-col gap-5">
          {spendable ? (
            <SpendableHeadline spendable={spendable} onChanged={onChanged} />
          ) : summary.spendableSetupPending ? (
            <SpendableSetup onChanged={onChanged} />
          ) : (
            <div className="flex flex-col">
              <CountUp
                cents={forecast.balanceCents}
                className={cn('text-3xl font-bold tabular-nums', negative ? 'text-destructive-text' : 'text-primary')}
              />
              <span className="flex items-center gap-2 text-sm text-muted-foreground">
                <span aria-hidden="true" className={cn('size-2.5 shrink-0 rounded-full', balanceSlice.swatch)} />
                {negative ? 'falta até o fim do mês' : 'saldo previsto para o fim do mês'} · receitas − despesas{transfers > 0 ? ' − metas' : transfers < 0 ? ' + retiradas de metas' : ''}
              </span>
            </div>
          )}
          {negative && !spendableMode && (
            <p role="alert" className="rounded-lg bg-destructive-soft px-3 py-2 text-sm font-semibold text-destructive-text">
              Previsto faltar {formatBrl(-forecast.balanceCents)} até o fim do mês.
            </p>
          )}
          <div className="flex flex-col gap-3">
            <div className="flex items-baseline justify-between gap-3 text-sm">
              <span className="text-muted-foreground">Receitas do mês</span>
              <span className="font-semibold tabular-nums">{formatBrl(forecast.incomeCents)}</span>
            </div>
            <div
              role="img"
              aria-label={`Para onde vai a receita do mês: ${barSlices.map((slice) => `${slice.label} ${formatBrl(slice.cents)}`).join(', ')}`}
              className="flex h-3.5 gap-0.5 overflow-hidden rounded-full bg-muted"
            >
              {barSlices
                .filter((slice) => slice.cents > 0)
                .map((slice) => (
                  <span key={slice.label} className={cn('h-full first:rounded-l-full last:rounded-r-full', slice.swatch)} style={{ width: shareWidth(slice.basisPoints) }} />
                ))}
            </div>
            <ul className="flex flex-col gap-2.5 text-sm">
              {slices.map((slice) => (
                <li key={slice.label} className="flex items-center gap-3">
                  <span aria-hidden="true" className={cn('size-2.5 shrink-0 rounded-full', slice.swatch)} />
                  <span className="min-w-0 flex-1 truncate text-muted-foreground">{slice.label}</span>
                  <span className="w-14 text-right text-xs text-muted-foreground tabular-nums">{formatShare(slice.basisPoints)}</span>
                  <span className="w-28 text-right font-semibold tabular-nums">{formatBrl(slice.cents)}</span>
                </li>
              ))}
            </ul>
          </div>
        </div>
        <UpcomingList items={forecast.upcoming} totalCents={forecast.upcomingTotalCents} dailyTotals={forecast.dailyTotals} />
      </div>
      <p className="mt-6 border-t border-border pt-3 text-xs text-muted-foreground">
        Só conta o que já está lançado. Compras novas ainda vão reduzir o saldo.
      </p>
    </Card>
  )
}

function UpcomingList({ items, totalCents, dailyTotals }: { items: ForecastItem[]; totalCents: number; dailyTotals: ForecastDayTotal[] }) {
  const [open, setOpen] = useState(false)
  return (
    <section aria-label="O que ainda vence no mês" className="flex flex-col gap-3">
      <div className="flex items-baseline justify-between gap-3">
        <h3 className="text-xs font-bold tracking-wide text-muted-foreground uppercase">Ainda vence no mês</h3>
        {items.length > 0 && (
          <span className="text-xs text-muted-foreground tabular-nums">
            {items.length} {items.length === 1 ? 'vencimento' : 'vencimentos'} · {formatBrl(totalCents)}
          </span>
        )}
      </div>
      {items.length === 0 ? (
        <p className="text-sm text-muted-foreground">Nada pendente até o fim do mês.</p>
      ) : (
        <>
          <ul className="flex flex-col gap-1">
            {items.slice(0, PREVIEW_COUNT).map((item) => (
              <UpcomingRow key={`${item.expenseId}-${toIsoDate(item.dueDate)}`} item={item} />
            ))}
          </ul>
          {items.length > PREVIEW_COUNT && (
            <button
              type="button"
              aria-haspopup="dialog"
              onClick={() => setOpen(true)}
              className="flex items-center gap-1 self-start rounded-lg text-sm font-medium text-primary outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              Ver todos os {items.length}
              <ChevronRight className="size-4" aria-hidden="true" />
            </button>
          )}
        </>
      )}
      {open && (
        <DetailsModal title="Ainda vence no mês" subtitle={`${items.length} vencimentos · ${formatBrl(totalCents)}`} onClose={() => setOpen(false)}>
          <UpcomingByDay items={items} dailyTotals={dailyTotals} />
        </DetailsModal>
      )}
    </section>
  )
}

function UpcomingRow({ item }: { item: ForecastItem }) {
  return (
    <li className="flex items-center gap-3 rounded-xl px-2 py-1.5">
      <CategoryBadge icon={item.category.icon} color={item.category.color} className="size-9 rounded-lg [&_svg]:size-4" />
      <span className="flex min-w-0 flex-1 flex-col">
        <span className="truncate text-sm font-medium">{item.description}</span>
        <span className="text-xs text-muted-foreground">
          <time dateTime={toIsoDate(item.dueDate)}>{shortDate.format(item.dueDate)}</time> · {item.category.name}
          {item.fixed && (
            <span className="ml-2 rounded-full bg-secondary px-1.5 py-0.5 text-xs font-semibold text-secondary-foreground">fixa</span>
          )}
        </span>
      </span>
      <span className="shrink-0 text-sm font-semibold tabular-nums">{formatBrl(item.amountCents)}</span>
    </li>
  )
}

function UpcomingByDay({ items, dailyTotals }: { items: ForecastItem[]; dailyTotals: ForecastDayTotal[] }) {
  const totalsByDay = new Map(dailyTotals.map((day) => [toIsoDate(day.date), day.totalCents]))
  const days = new Map<string, ForecastItem[]>()
  for (const item of items) {
    const key = toIsoDate(item.dueDate)
    days.set(key, [...(days.get(key) ?? []), item])
  }
  return (
    <div className="flex flex-col gap-5">
      {[...days.entries()].map(([key, dayItems]) => (
        <section key={key} aria-label={dayHeading.format(dayItems[0].dueDate)} className="flex flex-col gap-1">
          <h3 className="flex items-baseline justify-between gap-3 border-b border-border pb-1.5 text-xs font-bold tracking-wide text-muted-foreground uppercase">
            <span>{dayHeading.format(dayItems[0].dueDate)}</span>
            {totalsByDay.has(key) && <span className="tabular-nums">{formatBrl(totalsByDay.get(key) ?? 0)}</span>}
          </h3>
          <ul className="flex flex-col gap-1">
            {dayItems.map((item) => (
              <UpcomingRow key={`${item.expenseId}-${key}`} item={item} />
            ))}
          </ul>
        </section>
      ))}
    </div>
  )
}
