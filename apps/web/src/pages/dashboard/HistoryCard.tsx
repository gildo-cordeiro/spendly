import type { MonthPoint } from '@spendly/api-client'
import { ChevronRight, LineChart } from 'lucide-react'
import { useState } from 'react'
import { MonthlyBarsChart } from '../../components/charts/MonthlyBarsChart'
import { Card, DetailsModal, Select } from '../../components/ui'
import { cn } from '../../lib/cn'
import { goalTransferLine } from '../../lib/goalTransfers'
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

function hasActivity(point: MonthPoint) {
  return point.expensesCents !== 0 || !!point.incomeCents
}

function isActive(point: MonthPoint) {
  return point.expensesCents !== 0 || !!point.incomeCents || point.goalTransfersCents !== 0
}

function withoutEmptyStart(points: MonthPoint[], selected: string) {
  const first = points.findIndex((point) => point.month === selected || hasActivity(point))
  return first <= 0 ? points : points.slice(first)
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
  const current = points.find((point) => point.month === selected)
  const previous = points.find((point) => point.month === addMonths(selected, -1))
  const chartPoints = withoutEmptyStart(points, selected)

  return (
    <>
      <ul className="flex flex-wrap gap-4 text-sm" aria-label="Legenda">
        {hasIncome && <LegendItem tone="bg-success" label="Receitas" />}
        <LegendItem tone="bg-destructive" label="Despesas" />
        {hasIncome && <LegendItem tone="bg-primary h-1 w-4 rounded-full" label="Saldo do mês" />}
      </ul>
      <div role="img" aria-label={chartDescription(chartPoints, hasIncome, selected)}>
        <MonthlyBarsChart
          selected={selected}
          hasIncome={hasIncome}
          points={chartPoints.map((point) => ({
            key: point.month,
            label: shortLabel(point.month),
            expensesCents: point.expensesCents,
            incomeCents: point.incomeCents ?? null,
            goalTransfersCents: point.goalTransfersCents,
            balanceCents: !isActive(point) ? null : (point.balanceCents ?? null),
          }))}
        />
      </div>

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
                  {hasIncome && <th scope="col" className="py-1.5 pr-3 text-right font-medium">Receitas</th>}
                  <th scope="col" className="py-1.5 pr-3 text-right font-medium">Despesas</th>
                  <th scope="col" className="py-1.5 pr-3 text-right font-medium">Pago</th>
                  {hasIncome && <th scope="col" className="py-1.5 pr-3 text-right font-medium">Metas (− guardado, + retirado)</th>}
                  {hasIncome && <th scope="col" className="py-1.5 text-right font-medium">Saldo</th>}
                </tr>
              </thead>
              <tbody>
                {[...points].reverse().map((point) => (
                  <tr key={point.month} className="border-t border-border/60">
                    <th scope="row" className="py-1.5 pr-3 text-left font-medium">{formatReferenceMonth(point.month)}</th>
                    {hasIncome && <td className="py-1.5 pr-3 text-right">{money(point.incomeCents)}</td>}
                    <td className="py-1.5 pr-3 text-right">{formatBrl(point.expensesCents)}</td>
                    <td className="py-1.5 pr-3 text-right">{formatBrl(point.paidCents)}</td>
                    {hasIncome && <td className="py-1.5 pr-3 text-right">{goalTransferLine(point.goalTransfersCents)?.value ?? '—'}</td>}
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
      `${formatReferenceMonth(point.month)}${point.month === selected ? ' (mês selecionado)' : ''}: ${hasIncome ? `receitas ${money(point.incomeCents)}, ` : ''}despesas ${formatBrl(point.expensesCents)}`,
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
  const transfer = goalTransferLine(point.goalTransfersCents)
  return (
    <dl className="rounded-xl bg-secondary/60 p-3 text-sm">
      <dt className="font-semibold">{title}</dt>
      {hasIncome && <dd className="mt-1 flex justify-between tabular-nums"><span className="text-muted-foreground">Receitas</span>{money(point.incomeCents)}</dd>}
      <dd className={cn('flex justify-between tabular-nums', !hasIncome && 'mt-1')}><span className="text-muted-foreground">Despesas</span>{formatBrl(point.expensesCents)}</dd>
      {hasIncome && (
        <>
          {transfer && <dd className="flex justify-between tabular-nums"><span className="text-primary">{transfer.label}</span>{transfer.value}</dd>}
          <dd className="flex justify-between tabular-nums"><span className="text-muted-foreground">Saldo</span>{money(point.balanceCents)}</dd>
        </>
      )}
    </dl>
  )
}
