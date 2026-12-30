import type { MonthlySummary } from '@spendly/api-client'
import { Link } from 'react-router'
import { CountUp } from '../../components/charts/CountUp'
import { Card } from '../../components/app'
import { buttonVariants } from '../../components/app/buttonVariants'
import { cn } from '../../lib/utils'
import { formatBrl } from '../../lib/money'
import { formatUsage, usageWidth } from '../../lib/share'

export function BudgetOverviewCard({ summary }: { summary: MonthlySummary }) {
  const budget = summary.budget
  if (!budget) {
    return (
      <Card heading="Teto de gastos">
        <div className="flex flex-col gap-3">
          <CountUp cents={summary.totalCents} className="text-3xl font-bold tabular-nums" />
          <span className="text-xs text-muted-foreground">gastos no mês</span>
          <p className="text-sm text-muted-foreground">Cadastre as receitas do mês para ver quanto já foi usado do teto de gastos (necessidades e desejos do 50/30/20).</p>
          <Link to="/planejamento" className={cn(buttonVariants({ variant: 'secondary', size: 'sm' }), 'self-start')}>
            Ver planejamento
          </Link>
        </div>
      </Card>
    )
  }
  const exceeded = budget.balanceCents < 0
  return (
    <Card heading="Teto de gastos">
      <div className="flex flex-col gap-3">
        <div className="flex items-start justify-between gap-3">
          <div className="flex flex-col">
            <CountUp cents={summary.totalCents} className="text-3xl font-bold tabular-nums" />
            <span className="text-sm text-muted-foreground">gastos · teto de {formatBrl(budget.amountCents)}</span>
          </div>
          <span
            className={cn(
              'rounded-full px-3 py-1 text-xs font-bold',
              exceeded ? 'bg-destructive-soft text-destructive-text' : 'bg-success-soft text-success-text',
            )}
          >
            {exceeded ? 'Acima do teto' : 'Controlado'}
          </span>
        </div>
        <div
          className="h-2 overflow-hidden rounded-full bg-muted"
          role="progressbar"
          aria-label="Teto de gastos utilizado"
          aria-valuemin={0}
          aria-valuemax={100}
          aria-valuenow={Math.min(100, Math.round(budget.usedBasisPoints / 100))}
        >
          <div
            className={cn('chart-grow-x h-full rounded-full', exceeded ? 'bg-destructive' : 'bg-primary')}
            style={{ width: usageWidth(budget.usedBasisPoints) }}
          />
        </div>
        <div className="flex justify-between text-xs">
          <span className="text-muted-foreground">{formatUsage(budget.usedBasisPoints)} do teto</span>
          <span className={cn('font-bold tabular-nums', exceeded ? 'text-destructive-text' : 'text-primary')}>
            {exceeded ? `Passou ${formatBrl(-budget.balanceCents)} do teto` : `${formatBrl(budget.balanceCents)} restantes do teto`}
          </span>
        </div>
        <p className="text-xs text-muted-foreground">Teto = necessidades + desejos do planejamento</p>
      </div>
    </Card>
  )
}

export function IncomeExpenseCards({ summary }: { summary: MonthlySummary }) {
  const income = summary.incomeCents ?? null
  return (
    <div className="grid grid-cols-2 gap-4">
      <Card heading="Receitas">
        {income === null ? (
          <span className="text-xl font-bold text-success-text tabular-nums sm:text-2xl">—</span>
        ) : (
          <CountUp cents={income} className="text-xl font-bold text-success-text tabular-nums sm:text-2xl" />
        )}
        {income === null && <p className="mt-1 text-xs text-muted-foreground">Controle de receitas desligado</p>}
      </Card>
      <Card heading="Despesas">
        <CountUp cents={summary.totalCents} className="text-xl font-bold text-destructive-text tabular-nums sm:text-2xl" />
      </Card>
    </div>
  )
}
