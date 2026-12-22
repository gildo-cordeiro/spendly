import type { MonthPoint } from '@spendly/api-client'
import { ChevronRight, LineChart } from 'lucide-react'
import { type CSSProperties, useState } from 'react'
import { TrendLine } from '../../components/charts/TrendLine'
import { Card, DetailsModal, Select } from '../../components/ui'
import { cn } from '../../lib/cn'
import { formatBrl } from '../../lib/money'
import { addMonths, formatReferenceMonth, type ReferenceMonth } from '../../lib/referenceMonth'
import { ErrorMessage } from '../ErrorMessage'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { useApiResource } from '../expenses/useApiResource'

const periods = [
  { value: '3', label: 'Últimos 3 meses' },
  { value: '6', label: 'Últimos 6 meses' },
  { value: '12', label: 'Últimos 12 meses' },
]

const shortMonth = new Intl.DateTimeFormat('pt-BR', { month: 'short', year: '2-digit', timeZone: 'UTC' })

function shortLabel(month: string) {
  const [year, value] = month.split('-').map(Number)
  return shortMonth.format(new Date(Date.UTC(year, value - 1, 1))).replace('.', '')
}

function heightOf(cents: number, highest: number) {
  return highest > 0 ? `${Math.max((cents / highest) * 100, cents > 0 ? 2 : 0)}%` : '0%'
}

export function HistoryCard({ month }: { month: ReferenceMonth }) {
  const gateway = useExpensesGateway()
  const [period, setPeriod] = useState('6')
  const from = addMonths(month, -(Number(period) - 1))
  const history = useApiResource(`history:${from}:${month}`, () => gateway.monthlyHistory(from, month))
  const points = history.data

  return (
    <Card heading="Receitas e despesas">
      <div className="flex flex-col gap-5" aria-busy={history.loading || undefined}>
        <p className="text-sm text-muted-foreground">Inclui despesas pessoais e compartilhadas; o filtro acima não se aplica a este card.</p>
        <Select label="Período" options={periods} value={period} onChange={(event) => setPeriod(event.target.value)} />
        {history.failure ? (
          <ErrorMessage failure={history.failure} onRetry={history.reload} />
        ) : !points ? (
          <div className="h-56 animate-pulse rounded-2xl bg-muted" role="status" aria-label="Carregando histórico" />
        ) : points.length === 0 ? (
          <p className="flex items-center gap-2 text-sm text-muted-foreground">
            <LineChart className="size-4" aria-hidden="true" />
            Sem histórico no período.
          </p>
        ) : (
          <HistoryContent points={points} selected={month} />
        )}
      </div>
    </Card>
  )
}

function HistoryContent({ points, selected }: { points: MonthPoint[]; selected: string }) {
  const [tableOpen, setTableOpen] = useState(false)
  const hasIncome = points.some((point) => point.incomeCents != null)
  const highest = Math.max(...points.map((point) => Math.max(point.expensesCents, point.incomeCents ?? 0)))
  const current = points.find((point) => point.month === selected)
  const previous = points.find((point) => point.month === addMonths(selected, -1))

  return (
    <>
      <ul className="flex flex-wrap gap-4 text-sm" aria-label="Legenda">
        <LegendItem tone="bg-primary" label="Despesas" />
        {hasIncome && <LegendItem tone="bg-accent" label="Receitas" />}
      </ul>
      <div className="group/chart flex h-48 items-end gap-2 border-b border-border/70" role="img" aria-label={chartDescription(points, hasIncome, selected)}>
        {points.map((point, index) => (
          <div key={point.month} className="group/month relative flex h-full transition-opacity duration-200 group-hover/chart:[&:not(:hover)]:opacity-40 min-w-0 flex-1 flex-col justify-end gap-1">
            <span className="pointer-events-none absolute bottom-full left-1/2 z-10 mb-1 -translate-x-1/2 translate-y-1 rounded-lg bg-foreground px-2 py-1 text-xs whitespace-nowrap text-background opacity-0 transition-all duration-200 group-hover/month:translate-y-0 group-hover/month:opacity-100">
              {formatReferenceMonth(point.month)}: despesas {formatBrl(point.expensesCents)}
              {hasIncome && `, receitas ${money(point.incomeCents)}`}
            </span>
            <div className="flex flex-1 items-end justify-center gap-1">
              <div
                className={cn(
                  'chart-grow-y w-full max-w-6 rounded-t-md bg-linear-to-b from-primary/80 to-primary',
                  point.month === selected && 'ring-2 ring-ring ring-offset-1',
                )}
                style={{ height: heightOf(point.expensesCents, highest), '--i': index } as CSSProperties}
              />
              {hasIncome && (
                <div
                  className="chart-grow-y w-full max-w-6 rounded-t-md bg-linear-to-b from-accent/80 to-accent"
                  style={{ height: heightOf(point.incomeCents ?? 0, highest), '--i': index, '--d': '60ms' } as CSSProperties}
                />
              )}
            </div>
          </div>
        ))}
      </div>
      <div className="flex gap-2 text-center text-xs text-muted-foreground" aria-hidden="true">
        {points.map((point) => (
          <span key={point.month} className={cn('min-w-0 flex-1 truncate', point.month === selected && 'font-semibold text-foreground')}>
            {shortLabel(point.month)}
          </span>
        ))}
      </div>

      {hasIncome && points.length > 1 && (
        <section aria-label="Saldo mensal" className="flex flex-col gap-2">
          <h3 className="text-sm font-semibold">Saldo mensal</h3>
          <TrendLine
            points={points.map((point) => ({
              key: point.month,
              label: shortLabel(point.month),
              value: point.balanceCents ?? null,
              display: money(point.balanceCents),
            }))}
          />
        </section>
      )}

      {current && previous && <Comparison current={current} previous={previous} hasIncome={hasIncome} />}

      <button
        type="button"
        aria-haspopup="dialog"
        onClick={() => setTableOpen(true)}
        className="flex items-center gap-1 self-start rounded-lg text-sm font-medium text-primary outline-none focus-visible:ring-2 focus-visible:ring-ring"
      >
        Consultar histórico mês a mês
        <ChevronRight className="size-4" aria-hidden="true" />
      </button>
      {tableOpen && (
        <DetailsModal title="Histórico mês a mês" onClose={() => setTableOpen(false)}>
          <div className="overflow-x-auto">
            <table className="w-full text-sm tabular-nums">
              <caption className="sr-only">Histórico financeiro por mês</caption>
              <thead>
                <tr className="text-left text-muted-foreground">
                  <th scope="col" className="py-1.5 pr-3 font-medium">Mês</th>
                  <th scope="col" className="py-1.5 pr-3 text-right font-medium">Despesas</th>
                  <th scope="col" className="py-1.5 pr-3 text-right font-medium">Pago</th>
                  {hasIncome && <th scope="col" className="py-1.5 pr-3 text-right font-medium">Receitas</th>}
                  {hasIncome && <th scope="col" className="py-1.5 text-right font-medium">Saldo</th>}
                </tr>
              </thead>
              <tbody>
                {[...points].reverse().map((point) => (
                  <tr key={point.month} className="border-t border-border/60">
                    <th scope="row" className="py-1.5 pr-3 text-left font-medium">{formatReferenceMonth(point.month)}</th>
                    <td className="py-1.5 pr-3 text-right">{formatBrl(point.expensesCents)}</td>
                    <td className="py-1.5 pr-3 text-right">{formatBrl(point.paidCents)}</td>
                    {hasIncome && <td className="py-1.5 pr-3 text-right">{money(point.incomeCents)}</td>}
                    {hasIncome && <td className="py-1.5 text-right">{money(point.balanceCents)}</td>}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </DetailsModal>
      )}
    </>
  )
}

function money(cents: number | null | undefined) {
  return cents == null ? '—' : formatBrl(cents)
}

function chartDescription(points: MonthPoint[], hasIncome: boolean, selected: string) {
  const items = points.map(
    (point) =>
      `${formatReferenceMonth(point.month)}${point.month === selected ? ' (mês selecionado)' : ''}: despesas ${formatBrl(point.expensesCents)}${hasIncome ? `, receitas ${money(point.incomeCents)}` : ''}`,
  )
  return `Gráfico de barras por mês. ${items.join('; ')}.`
}

function LegendItem({ tone, label }: { tone: string; label: string }) {
  return (
    <li className="flex items-center gap-2">
      <span className={cn('size-3 rounded-sm', tone)} aria-hidden="true" />
      {label}
    </li>
  )
}

function Comparison({ current, previous, hasIncome }: { current: MonthPoint; previous: MonthPoint; hasIncome: boolean }) {
  return (
    <section aria-label="Comparação com o mês anterior" className="grid gap-3 sm:grid-cols-2">
      <ComparisonColumn title={formatReferenceMonth(current.month)} point={current} hasIncome={hasIncome} />
      <ComparisonColumn title={formatReferenceMonth(previous.month)} point={previous} hasIncome={hasIncome} />
    </section>
  )
}

function ComparisonColumn({ title, point, hasIncome }: { title: string; point: MonthPoint; hasIncome: boolean }) {
  return (
    <dl className="rounded-xl bg-secondary/60 p-3 text-sm">
      <dt className="font-semibold">{title}</dt>
      <dd className="mt-1 flex justify-between tabular-nums"><span className="text-muted-foreground">Despesas</span>{formatBrl(point.expensesCents)}</dd>
      {hasIncome && (
        <>
          <dd className="flex justify-between tabular-nums"><span className="text-muted-foreground">Receitas</span>{money(point.incomeCents)}</dd>
          <dd className="flex justify-between tabular-nums"><span className="text-muted-foreground">Saldo</span>{money(point.balanceCents)}</dd>
        </>
      )}
    </dl>
  )
}
