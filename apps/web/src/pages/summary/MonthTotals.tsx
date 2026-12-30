import { CircleCheck, Clock, PiggyBank, Wallet } from 'lucide-react'
import type { ReactNode } from 'react'
import { cn } from '../../lib/utils'
import { formatBrl } from '../../lib/money'

export type MonthTotalsValues = {
  totalCents: number
  paidCents: number
  pendingCents: number
  availableBalanceCents?: number | null
}

/** Total, pago, pendente e saldo disponível do mês, como vêm do resumo da API. */
export function MonthTotals({ totals, showBalance = true }: { totals: MonthTotalsValues; showBalance?: boolean }) {
  const balance = showBalance ? (totals.availableBalanceCents ?? null) : null
  return (
    <dl className={cn('grid gap-4', balance === null ? 'sm:grid-cols-3' : 'sm:grid-cols-2 lg:grid-cols-4')}>
      <div className="relative overflow-hidden rounded-xl bg-linear-to-br from-primary-strong to-primary p-4 text-primary-foreground shadow-lg shadow-primary/25">
        <div
          className="pointer-events-none absolute -top-10 -right-8 size-32 rounded-full bg-lilac/50 blur-2xl"
          aria-hidden="true"
        />
        <dt className="relative flex items-center gap-2 text-sm font-medium opacity-90">
          <Wallet className="size-4" aria-hidden="true" />
          Total do mês
        </dt>
        <dd className="relative mt-3 text-2xl font-bold tracking-tight tabular-nums">{formatBrl(totals.totalCents)}</dd>
      </div>
      <TotalTile
        label="Pago"
        value={totals.paidCents}
        icon={<CircleCheck className="size-4" />}
        tone="bg-success-soft text-success-text"
      />
      <TotalTile
        label="Pendente"
        value={totals.pendingCents}
        icon={<Clock className="size-4" />}
        tone="bg-warning-soft text-warning-text"
      />
      {balance !== null && (
        <TotalTile
          label="Saldo disponível"
          value={balance}
          icon={<PiggyBank className="size-4" />}
          tone={balance < 0 ? 'bg-destructive-soft text-destructive-text' : 'bg-success-soft text-success-text'}
        />
      )}
    </dl>
  )
}

export function MonthTotalsSkeleton() {
  return (
    <div className="grid gap-4 sm:grid-cols-3">
      <p className="sr-only">Carregando resumo…</p>
      {[0, 1, 2].map((item) => (
        <div key={item} className="h-24 animate-pulse rounded-xl bg-muted" aria-hidden="true" />
      ))}
    </div>
  )
}

type TotalTileProps = { label: string; value: number; icon: ReactNode; tone: string }

function TotalTile({ label, value, icon, tone }: TotalTileProps) {
  return (
    <div className="rounded-xl border border-border/70 bg-card p-4 transition-shadow duration-200 hover:shadow-card">
      <dt className="flex items-center gap-2 text-sm font-medium text-muted-foreground">
        <span className={cn('grid size-7 place-items-center rounded-lg', tone)} aria-hidden="true">
          {icon}
        </span>
        {label}
      </dt>
      <dd className="mt-3 text-2xl font-bold tracking-tight tabular-nums">{formatBrl(value)}</dd>
    </div>
  )
}
