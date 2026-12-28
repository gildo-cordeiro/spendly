import type { InstallmentSchedule, ScheduleItem } from '@spendly/api-client'
import { CalendarCheck2 } from 'lucide-react'
import { useState } from 'react'
import { Card, CategoryChip, Table, type TableColumn } from '../../components/ui'
import { cn } from '../../lib/cn'
import { toIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { addMonths, formatReferenceMonth } from '../../lib/referenceMonth'
import { useActiveProfile } from '../../profile/profileContext'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { CommitmentsSection } from '../dashboard/CommitmentsCards'
import { useReferenceMonth } from '../../app/useReferenceMonth'
import { ScheduleChart } from './ScheduleChart'

const ranges = [
  { label: '6 meses', months: 6 },
  { label: '12 meses', months: 12 },
  { label: 'Tudo', months: undefined },
] as const

const ALL = 'all'
const NO_CARD = 'none'
const collator = new Intl.Collator('pt-BR', { sensitivity: 'base' })
const monthOf = (date: Date) => toIsoDate(date).slice(0, 7)
const cardKey = (cardId?: string) => cardId ?? NO_CARD

type Totals = { totalCents: number; endingCents: number; endingCount: number }
const noTotals: Totals = { totalCents: 0, endingCents: 0, endingCount: 0 }

function totalsOf(month: InstallmentSchedule['months'][number] | undefined, key: string): Totals {
  if (!month) return noTotals
  if (key === ALL) return month
  return month.byCard.find((entry) => cardKey(entry.cardId) === key) ?? noTotals
}

function firstEndingMonth(schedule: InstallmentSchedule) {
  return (schedule.months.find((month) => month.endingCents > 0) ?? schedule.months[0])?.month
}

export function InstallmentSchedulePage() {
  useDocumentTitle('Compromissos')
  const gateway = useExpensesGateway()
  const profile = useActiveProfile()
  const [months, setMonths] = useState<number | undefined>(12)
  const [chosen, setChosen] = useState<string>()
  const [tab, setTab] = useState(ALL)
  const schedule = useApiResource(`installments:${profile}:${months ?? 'all'}`, () => gateway.installmentSchedule(months))
  const data = schedule.data
  const [refMonth] = useReferenceMonth()
  const summary = useApiResource(`commitments:${profile}:${refMonth}`, () => gateway.monthlySummary(refMonth))
  const selected = data && (data.months.find((month) => month.month === chosen)?.month ?? firstEndingMonth(data))

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Compromissos"
        description="O que já está assumido para o próximo mês e quando cada compra parcelada acaba."
        actions={
          <div className="flex gap-2" role="group" aria-label="Período">
            {ranges.map((range) => (
              <CategoryChip
                key={range.label}
                label={range.label}
                selected={months === range.months}
                onToggle={() => setMonths(range.months)}
              />
            ))}
          </div>
        }
      />
      {summary.failure ? (
        <ErrorMessage failure={summary.failure} onRetry={summary.reload} />
      ) : (
        (summary.data ? (
          <CommitmentsSection summary={summary.data} />
        ) : (
          <div className="h-52 animate-pulse rounded-2xl bg-muted" role="status" aria-label="Carregando os compromissos" />
        ))
      )}
      <h2 className="text-xs font-bold tracking-wide text-muted-foreground uppercase">Parcelas por mês</h2>
      {schedule.failure ? (
        <ErrorMessage failure={schedule.failure} onRetry={schedule.reload} />
      ) : !data || !selected ? (
        <div className="h-72 animate-pulse rounded-2xl bg-muted" role="status" aria-label="Carregando as parcelas" />
      ) : data.purchases.length === 0 ? (
        <Card>
          <p className="flex items-center gap-2 text-sm text-muted-foreground">
            <CalendarCheck2 className="size-4" aria-hidden="true" />
            Nenhuma compra parcelada em aberto.
          </p>
        </Card>
      ) : (
        <ScheduleContent
          data={data}
          selected={selected}
          onSelect={setChosen}
          tab={tab}
          onTab={setTab}
          busy={schedule.loading}
        />
      )}
    </div>
  )
}

type ContentProps = {
  data: InstallmentSchedule
  selected: string
  onSelect: (month: string) => void
  tab: string
  onTab: (tab: string) => void
  busy: boolean
}

function ScheduleContent({ data, selected, onSelect, tab, onTab, busy }: ContentProps) {
  const current = data.months.find((month) => month.month === selected) ?? data.months[0]
  const next = data.months.find((month) => month.month === addMonths(current.month, 1))
  const hasNoCard = data.months.some((month) => month.byCard.some((entry) => entry.cardId === undefined))
  const tabs = [
    { key: ALL, label: 'Todos', color: undefined },
    ...data.cards.map((card) => ({ key: card.id, label: card.name, color: card.color })),
    ...(hasNoCard ? [{ key: NO_CARD, label: 'Sem cartão', color: undefined }] : []),
  ]
  const activeTab = tabs.some((entry) => entry.key === tab) ? tab : ALL
  const totals = totalsOf(current, activeTab)
  const nextTotals = totalsOf(next, activeTab)
  const label = formatReferenceMonth(current.month)

  return (
    <div className="flex flex-col gap-4" aria-busy={busy || undefined}>
      <div className="flex flex-wrap gap-3" role="group" aria-label="Cartão">
        {tabs.map((entry) => {
          const active = entry.key === activeTab
          return (
            <button
              key={entry.key}
              type="button"
              aria-pressed={active}
              onClick={() => onTab(entry.key)}
              className={cn(
                'min-w-40 cursor-pointer rounded-2xl border px-4 py-2.5 text-left outline-none transition-colors',
                'focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background',
                active ? 'border-primary bg-primary text-primary-foreground' : 'border-border bg-card hover:border-accent',
              )}
            >
              <span className={cn('flex items-center gap-1.5 text-xs', active ? 'opacity-85' : 'text-muted-foreground')}>
                {entry.color && (
                  <span aria-hidden="true" className="size-2 rounded-full" style={{ backgroundColor: entry.color }} />
                )}
                {entry.label}
              </span>
              <span className="text-base font-bold tabular-nums">{formatBrl(totalsOf(current, entry.key).totalCents)}</span>
            </button>
          )
        })}
      </div>
      <Card>
        <p className="text-xs font-medium text-muted-foreground">{label}</p>
        <div className="mt-1 mb-4 flex flex-wrap items-center gap-3">
          <p className="text-3xl font-bold tracking-tight tabular-nums">{formatBrl(totals.totalCents)}</p>
          <p className="rounded-full bg-success-soft px-3 py-1 text-sm text-success-text">
            {totals.endingCount === 0
              ? 'Nenhuma compra acaba neste mês'
              : `${totals.endingCount} ${totals.endingCount === 1 ? 'acaba' : 'acabam'} · ${formatReferenceMonth(addMonths(current.month, 1)).toLowerCase()} ${next ? `cai para ${formatBrl(nextTotals.totalCents)}` : 'fica fora do período mostrado'}`}
          </p>
        </div>
        <ScheduleChart
          months={data.months.map((month) => ({ month: month.month, totalCents: totalsOf(month, activeTab).totalCents }))}
          selected={current.month}
          onSelect={onSelect}
        />
      </Card>
      <MonthTable data={data} month={current.month} items={current.items} tab={activeTab} />
    </div>
  )
}

type SortKey = 'description' | 'card' | 'installment' | 'amount' | 'remaining' | 'end'
type Sort = { key: SortKey; direction: 'ascending' | 'descending' }

function MonthTable({ data, month, items, tab }: { data: InstallmentSchedule; month: string; items: ScheduleItem[]; tab: string }) {
  const [sort, setSort] = useState<Sort>({ key: 'amount', direction: 'descending' })
  const [onlyEnding, setOnlyEnding] = useState(false)
  const purchases = new Map(data.purchases.map((purchase) => [purchase.expenseId, purchase]))
  const cards = new Map(data.cards.map((card) => [card.id, card]))
  const cardName = (item: ScheduleItem) => (item.cardId ? (cards.get(item.cardId)?.name ?? '') : 'Sem cartão')
  const remaining = (item: ScheduleItem) => purchases.get(item.expenseId)?.remainingCents ?? 0
  const endDate = (item: ScheduleItem) => purchases.get(item.expenseId)?.lastDueDate.getTime() ?? 0

  const comparators: Record<SortKey, (a: ScheduleItem, b: ScheduleItem) => number> = {
    description: (a, b) => collator.compare(a.description, b.description),
    card: (a, b) => collator.compare(cardName(a), cardName(b)),
    installment: (a, b) => a.number / a.installmentCount - b.number / b.installmentCount,
    amount: (a, b) => a.amountCents - b.amountCents,
    remaining: (a, b) => remaining(a) - remaining(b),
    end: (a, b) => endDate(a) - endDate(b),
  }
  const rows = items
    .filter((item) => (tab === ALL || cardKey(item.cardId) === tab) && (!onlyEnding || item.last))
    .sort((a, b) => comparators[sort.key](a, b) * (sort.direction === 'ascending' ? 1 : -1))

  function column(key: SortKey, header: string, render: TableColumn<ScheduleItem>['render'], align?: 'end') {
    return {
      key,
      header,
      render,
      align,
      sort: {
        direction: sort.key === key ? sort.direction : 'none',
        onToggle: () =>
          setSort((current) => ({
            key,
            direction: current.key === key && current.direction === 'ascending' ? 'descending' : 'ascending',
          })),
      },
    } satisfies TableColumn<ScheduleItem>
  }

  return (
    <div className="flex flex-col gap-3">
      <label className="flex w-fit cursor-pointer items-center gap-2 self-end text-sm text-muted-foreground">
        <input type="checkbox" checked={onlyEnding} onChange={(event) => setOnlyEnding(event.target.checked)} />
        Só as que acabam
      </label>
      <Table
        caption={`Compras de ${formatReferenceMonth(month).toLowerCase()}`}
        rows={rows}
        rowKey={(item) => `${item.expenseId}:${item.number}`}
        emptyMessage="Nenhuma parcela vence neste mês."
        columns={[
          column('description', 'Compra', (item) => (
            <span>
              {item.description}
              {item.last && (
                <span className="ml-2 rounded-full bg-success-soft px-2 py-0.5 text-xs font-semibold text-success-text">última</span>
              )}
            </span>
          )),
          column('card', 'Cartão', (item) => (
            <span className="flex items-center gap-1.5">
              {item.cardId && (
                <span
                  aria-hidden="true"
                  className="size-2 rounded-full"
                  style={{ backgroundColor: cards.get(item.cardId)?.color }}
                />
              )}
              {cardName(item)}
            </span>
          )),
          column('installment', 'Parcela', (item) => `${item.number} de ${item.installmentCount}`),
          column('amount', 'Valor', (item) => <span className="font-semibold tabular-nums">{formatBrl(item.amountCents)}</span>, 'end'),
          column('remaining', 'Falta pagar', (item) => (purchases.has(item.expenseId) ? formatBrl(remaining(item)) : '—'), 'end'),
          column('end', 'Acaba em', (item) => {
            const purchase = purchases.get(item.expenseId)
            return purchase ? (
              <span className="rounded-full bg-secondary px-2.5 py-0.5 text-xs font-semibold text-secondary-foreground">
                {formatReferenceMonth(monthOf(purchase.lastDueDate))}
              </span>
            ) : (
              '—'
            )
          }, 'end'),
        ]}
      />
    </div>
  )
}
