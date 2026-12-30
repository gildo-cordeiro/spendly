import type { CategoryChange, CategoryComparison } from '@spendly/api-client'
import type { ReactNode } from 'react'
import { GitCompareArrows, TrendingDown, TrendingUp } from 'lucide-react'
import { Card } from '../../components/app'
import { cn } from '../../lib/utils'
import { formatBrl } from '../../lib/money'
import { type ReferenceMonth, formatReferenceMonth } from '../../lib/referenceMonth'
import { formatUsage } from '../../lib/share'
import { categoryBackground, hasCategoryColor } from '../categories/categoryAppearance'
import { ErrorMessage } from '../ErrorMessage'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { useApiResource } from '../expenses/useApiResource'

export function CategoryComparisonCard({ month }: { month: ReferenceMonth }) {
  const gateway = useExpensesGateway()
  const comparison = useApiResource(`category-comparison:${month}`, () => gateway.categoryComparison(month))
  const data = comparison.data

  return (
    <Card heading="Comparativo por categoria">
      <div className="flex flex-col gap-5" aria-busy={comparison.loading || undefined}>
        {comparison.failure ? (
          <ErrorMessage failure={comparison.failure} onRetry={comparison.reload} />
        ) : !data ? (
          <div className="h-56 animate-pulse rounded-2xl bg-muted" role="status" aria-label="Carregando comparativo" />
        ) : data.items.length === 0 ? (
          <p className="flex items-center gap-2 text-sm text-muted-foreground">
            <GitCompareArrows className="size-4" aria-hidden="true" />
            Sem despesas em {formatReferenceMonth(data.month).toLocaleLowerCase('pt-BR')} nem no mês anterior.
          </p>
        ) : (
          <ComparisonContent data={data} />
        )}
      </div>
    </Card>
  )
}

function ComparisonContent({ data }: { data: CategoryComparison }) {
  const monthName = formatReferenceMonth(data.month)
  const previousName = formatReferenceMonth(data.previousMonth)
  const highest = Math.max(...data.items.flatMap((item) => [item.totalCents, item.previousTotalCents]), 1)

  return (
    <>
      <p className="text-sm text-muted-foreground">
        {monthName} comparado com {previousName}. Soma as parcelas que vencem em cada mês.
      </p>
      <div className="grid gap-3 sm:grid-cols-3">
        <Highlight
          label="Maior alta"
          icon={<TrendingUp className="size-4" aria-hidden="true" />}
          change={data.biggestIncrease}
          empty="Nenhuma categoria subiu."
        />
        <Highlight
          label="Maior queda"
          icon={<TrendingDown className="size-4" aria-hidden="true" />}
          change={data.biggestDecrease}
          empty="Nenhuma categoria caiu."
        />
        <div className="rounded-2xl bg-secondary/60 px-4 py-3 text-sm">
          <p className="text-muted-foreground">Total do mês</p>
          <p className="mt-1 text-base font-semibold tabular-nums">{formatBrl(data.totalCents)}</p>
          <p className="text-xs text-muted-foreground tabular-nums">
            {variationLabel(data.differenceCents, data.changeBasisPoints)} em relação a {previousName} ({formatBrl(data.previousTotalCents)})
          </p>
        </div>
      </div>
      <div className="overflow-x-auto">
        <table className="w-full min-w-[40rem] border-collapse text-sm">
          <caption className="sr-only">Gasto por categoria em {monthName} e {previousName}</caption>
          <thead>
            <tr className="text-xs text-muted-foreground">
              <th scope="col" className="py-2 pr-3 text-left font-semibold">Categoria</th>
              <th scope="col" className="px-3 py-2 text-right font-semibold">{previousName}</th>
              <th scope="col" className="px-3 py-2 text-right font-semibold">{monthName}</th>
              <th scope="col" className="px-3 py-2 text-right font-semibold">Diferença</th>
              <th scope="col" className="px-3 py-2 text-right font-semibold">Variação</th>
              <th scope="col" className="py-2 pl-3 text-left font-semibold">Comparação</th>
            </tr>
          </thead>
          <tbody>
            {data.items.map((item) => (
              <ComparisonRow key={item.category.id} item={item} highest={highest} />
            ))}
          </tbody>
          <tfoot>
            <tr className="border-t border-border/70 font-semibold">
              <th scope="row" className="py-3 pr-3 text-left">Total</th>
              <td className="px-3 py-3 text-right tabular-nums">{formatBrl(data.previousTotalCents)}</td>
              <td className="px-3 py-3 text-right tabular-nums">{formatBrl(data.totalCents)}</td>
              <td className={cn('px-3 py-3 text-right tabular-nums', toneOf(data.differenceCents))}>{signedBrl(data.differenceCents)}</td>
              <td className={cn('px-3 py-3 text-right tabular-nums', toneOf(data.differenceCents))}>
                {data.changeBasisPoints == null ? '—' : variationText(data.differenceCents, data.changeBasisPoints)}
              </td>
              <td />
            </tr>
          </tfoot>
        </table>
      </div>
    </>
  )
}

function ComparisonRow({ item, highest }: { item: CategoryChange; highest: number }) {
  const { category } = item
  return (
    <tr className="border-t border-border/70">
      <th scope="row" className="py-3 pr-3 text-left font-medium">
        <span className="flex items-center gap-2">
          <span
            className={cn('size-3 shrink-0 rounded-full', !hasCategoryColor(category.color) && 'bg-linear-to-br from-primary to-lilac')}
            style={categoryBackground(category.color)}
            aria-hidden="true"
          />
          {category.name}
        </span>
      </th>
      <td className="px-3 py-3 text-right tabular-nums">{item.previousTotalCents > 0 ? formatBrl(item.previousTotalCents) : '—'}</td>
      <td className="px-3 py-3 text-right tabular-nums">{item.totalCents > 0 ? formatBrl(item.totalCents) : '—'}</td>
      <td className={cn('px-3 py-3 text-right tabular-nums', toneOf(item.differenceCents))}>{signedBrl(item.differenceCents)}</td>
      <td className={cn('px-3 py-3 text-right font-medium tabular-nums', toneOf(item.differenceCents))}>{trendLabel(item)}</td>
      <td className="py-3 pl-3">
        <div className="flex w-32 flex-col gap-1" aria-hidden="true">
          <div className="h-1.5 rounded-full bg-muted-foreground/30" style={{ width: widthOf(item.previousTotalCents, highest) }} />
          <div className="h-1.5 rounded-full bg-primary" style={{ width: widthOf(item.totalCents, highest) }} />
        </div>
      </td>
    </tr>
  )
}

function Highlight({
  label,
  icon,
  change,
  empty,
}: {
  label: string
  icon: ReactNode
  change?: CategoryChange | null
  empty: string
}) {
  return (
    <div className="rounded-2xl bg-secondary/60 px-4 py-3 text-sm">
      <p className="flex items-center gap-1.5 text-muted-foreground">
        {icon}
        {label}
      </p>
      {change ? (
        <>
          <p className={cn('mt-1 text-base font-semibold', toneOf(change.differenceCents))}>
            {change.category.name} {trendLabel(change)}
          </p>
          <p className="text-xs text-muted-foreground tabular-nums">{signedBrl(change.differenceCents)}</p>
        </>
      ) : (
        <p className="mt-1 text-muted-foreground">{empty}</p>
      )}
    </div>
  )
}

function widthOf(cents: number, highest: number) {
  return `${cents > 0 ? Math.max((cents / highest) * 100, 2) : 0}%`
}

function toneOf(differenceCents: number) {
  if (differenceCents > 0) return 'text-danger-text'
  if (differenceCents < 0) return 'text-success-text'
  return undefined
}

function signedBrl(cents: number) {
  if (cents === 0) return formatBrl(0)
  return `${cents > 0 ? '+' : '−'} ${formatBrl(Math.abs(cents))}`
}

function variationText(differenceCents: number, basisPoints: number) {
  if (differenceCents === 0) return '= 0%'
  return `${differenceCents > 0 ? '▲' : '▼'} ${formatUsage(Math.abs(basisPoints))}`
}

function variationLabel(differenceCents: number, basisPoints?: number | null) {
  if (basisPoints == null) return differenceCents === 0 ? 'Igual' : signedBrl(differenceCents)
  return variationText(differenceCents, basisPoints)
}

function trendLabel(item: CategoryChange) {
  if (item.trend === 'NEW') return 'Novo'
  if (item.trend === 'NONE') return 'Sem gasto'
  if (item.changeBasisPoints == null) return '—'
  return variationText(item.differenceCents, item.changeBasisPoints)
}
