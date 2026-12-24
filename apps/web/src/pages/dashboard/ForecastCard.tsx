import type { MonthlySummary } from '@spendly/api-client'
import { CountUp } from '../../components/charts/CountUp'
import { Card } from '../../components/ui'
import { cn } from '../../lib/cn'
import { toIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'

const dueDate = new Intl.DateTimeFormat('pt-BR', { day: '2-digit', month: '2-digit' })

export function ForecastCard({ summary }: { summary: MonthlySummary }) {
  const { forecast } = summary
  const negative = forecast.balanceCents < 0
  const rows = [
    { label: 'Receitas do mês', cents: forecast.incomeCents, sign: '' },
    { label: 'Já gasto', cents: forecast.spentCents, sign: '− ' },
    { label: 'Parcelas a vencer', cents: forecast.upcomingInstallmentsCents, sign: '− ' },
    { label: 'Fixas a vencer', cents: forecast.upcomingFixedCents, sign: '− ' },
  ]
  return (
    <Card heading="Previsão do mês">
      <div className="flex flex-col gap-4">
        <div className="flex flex-col">
          <CountUp
            cents={forecast.balanceCents}
            className={cn('text-3xl font-bold tabular-nums', negative ? 'text-destructive-text' : 'text-primary')}
          />
          <span className="text-sm text-muted-foreground">saldo previsto para o fim do mês</span>
        </div>
        {negative && (
          <p role="alert" className="rounded-lg bg-destructive-soft px-3 py-2 text-sm font-semibold text-destructive-text">
            Previsto faltar {formatBrl(-forecast.balanceCents)} até o fim do mês.
          </p>
        )}
        <dl className="flex flex-col gap-2 text-sm">
          {rows.map((row) => (
            <div key={row.label} className="flex items-baseline justify-between gap-3">
              <dt className="text-muted-foreground">{row.label}</dt>
              <dd className="font-semibold tabular-nums">
                {row.sign}
                {formatBrl(row.cents)}
              </dd>
            </div>
          ))}
        </dl>
        <section aria-label="O que ainda vence no mês" className="flex flex-col gap-2 border-t border-border pt-3">
          <h3 className="text-xs font-bold tracking-wide text-muted-foreground uppercase">Ainda vence no mês</h3>
          {forecast.upcoming.length === 0 ? (
            <p className="text-sm text-muted-foreground">Nada pendente até o fim do mês.</p>
          ) : (
            <ul className="flex flex-col gap-2">
              {forecast.upcoming.map((item) => (
                <li key={`${item.expenseId}-${toIsoDate(item.dueDate)}`} className="flex items-baseline justify-between gap-3 text-sm">
                  <span className="min-w-0 truncate">
                    <span className="text-muted-foreground tabular-nums">{dueDate.format(item.dueDate)}</span> {item.description}
                    {item.fixed && <span className="ml-2 text-xs text-muted-foreground">fixa</span>}
                  </span>
                  <span className="shrink-0 font-semibold tabular-nums">{formatBrl(item.amountCents)}</span>
                </li>
              ))}
            </ul>
          )}
        </section>
        <p className="text-xs text-muted-foreground">Só conta o que já está lançado. Compras novas ainda vão reduzir o saldo.</p>
      </div>
    </Card>
  )
}
