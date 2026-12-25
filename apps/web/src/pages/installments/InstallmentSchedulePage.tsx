import type { InstallmentSchedule, ScheduleItem, SchedulePurchase } from '@spendly/api-client'
import { CalendarCheck2, TrendingDown } from 'lucide-react'
import { useState } from 'react'
import { Card, CategoryChip, Table, type TableColumn } from '../../components/ui'
import { toIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { addMonths, formatReferenceMonth } from '../../lib/referenceMonth'
import { useActiveProfile } from '../../profile/profileContext'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { ScheduleChart } from './ScheduleChart'

const ranges = [
  { label: '6 meses', months: 6 },
  { label: '12 meses', months: 12 },
  { label: 'Tudo', months: undefined },
] as const

const collator = new Intl.Collator('pt-BR', { sensitivity: 'base' })
const monthOf = (date: Date) => toIsoDate(date).slice(0, 7)
const purchaseCount = (count: number) => (count === 1 ? '1 compra' : `${count} compras`)

type SortKey = 'description' | 'category' | 'progress' | 'installment' | 'remaining' | 'end'
type Sort = { key: SortKey; direction: 'ascending' | 'descending' }

const comparators: Record<SortKey, (a: SchedulePurchase, b: SchedulePurchase) => number> = {
  description: (a, b) => collator.compare(a.description, b.description),
  category: (a, b) => collator.compare(a.category.name, b.category.name),
  progress: (a, b) => a.paidCount / a.installmentCount - b.paidCount / b.installmentCount,
  installment: (a, b) => a.installmentCents - b.installmentCents,
  remaining: (a, b) => a.remainingCents - b.remainingCents,
  end: (a, b) => a.lastDueDate.getTime() - b.lastDueDate.getTime(),
}

function firstEndingMonth(schedule: InstallmentSchedule) {
  return (schedule.months.find((month) => month.endingCents > 0) ?? schedule.months[0])?.month
}

export function InstallmentSchedulePage() {
  useDocumentTitle('Parcelas por mês')
  const gateway = useExpensesGateway()
  const profile = useActiveProfile()
  const [months, setMonths] = useState<number | undefined>(12)
  const [chosen, setChosen] = useState<string>()
  const schedule = useApiResource(`installments:${profile}:${months ?? 'all'}`, () => gateway.installmentSchedule(months))
  const data = schedule.data
  const selected = data && (data.months.find((month) => month.month === chosen)?.month ?? firstEndingMonth(data))

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Parcelas por mês"
        description="Quanto vence em cada mês e quando cada compra parcelada acaba."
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
        <ScheduleContent data={data} selected={selected} onSelect={setChosen} busy={schedule.loading} />
      )}
    </div>
  )
}

type ContentProps = { data: InstallmentSchedule; selected: string; onSelect: (month: string) => void; busy: boolean }

function ScheduleContent({ data, selected, onSelect, busy }: ContentProps) {
  const current = data.months.find((month) => month.month === selected) ?? data.months[0]
  const first = data.months[0]
  const next = data.months.find((month) => month.month === addMonths(current.month, 1))
  const ending = current.items.filter((item) => item.last)

  return (
    <div className="flex flex-col gap-4" aria-busy={busy || undefined}>
      <div className="grid gap-4 md:grid-cols-3">
        <Highlight
          label={`Parcelas em ${formatReferenceMonth(first.month).toLowerCase()}`}
          value={formatBrl(first.totalCents)}
          detail={purchaseCount(first.items.length)}
        />
        <Highlight
          label={`Parcelas em ${formatReferenceMonth(current.month).toLowerCase()}`}
          value={formatBrl(current.totalCents)}
          detail={ending.length > 0 ? `${purchaseCount(ending.length)} ${ending.length === 1 ? 'acaba' : 'acabam'} neste mês` : 'Nenhuma compra acaba neste mês'}
        />
        <Highlight
          label={`Alívio em ${formatReferenceMonth(addMonths(current.month, 1)).toLowerCase()}`}
          value={current.endingCents > 0 ? `− ${formatBrl(current.endingCents)}` : formatBrl(0)}
          detail={next ? `parcelas ficam em ${formatBrl(next.totalCents)}` : 'fora do período mostrado'}
          positive={current.endingCents > 0}
          icon={<TrendingDown className="size-4" aria-hidden="true" />}
        />
      </div>
      <div className="grid gap-4 lg:grid-cols-[1.25fr_1fr]">
        <Card heading="Quanto vence por mês">
          <ScheduleChart months={data.months} selected={current.month} onSelect={onSelect} />
          <p className="mt-3 text-xs text-muted-foreground">
            Só o que já está lançado, em reais. Escolha uma barra para ver as compras do mês.
          </p>
        </Card>
        <MonthCard month={current.month} items={current.items} endingCents={current.endingCents} />
      </div>
      <PurchasesTable purchases={data.purchases} />
    </div>
  )
}

function Highlight(props: { label: string; value: string; detail: string; positive?: boolean; icon?: React.ReactNode }) {
  return (
    <Card>
      <p className="text-xs font-medium text-muted-foreground">{props.label}</p>
      <p
        className={`mt-1 flex items-center gap-2 text-2xl font-bold tracking-tight tabular-nums ${props.positive ? 'text-success-text' : ''}`}
      >
        {props.value}
      </p>
      <p className="mt-1 flex items-center gap-1.5 text-xs text-muted-foreground">
        {props.icon}
        {props.detail}
      </p>
    </Card>
  )
}

function MonthCard({ month, items, endingCents }: { month: string; items: ScheduleItem[]; endingCents: number }) {
  const ending = items.filter((item) => item.last)
  const continuing = items.filter((item) => !item.last)
  return (
    <Card heading={`Parcelas de ${formatReferenceMonth(month).toLowerCase()}`}>
      {items.length === 0 ? (
        <p className="text-sm text-muted-foreground">Nenhuma parcela vence neste mês.</p>
      ) : (
        <div className="flex flex-col gap-4">
          {ending.length > 0 && (
            <ItemGroup
              title={`Acabam neste mês · ${purchaseCount(ending.length)}`}
              hint={`Libera ${formatBrl(endingCents)} por mês`}
              items={ending}
            />
          )}
          {continuing.length > 0 && <ItemGroup title={`Continuam · ${purchaseCount(continuing.length)}`} items={continuing} />}
        </div>
      )}
    </Card>
  )
}

function ItemGroup({ title, hint, items }: { title: string; hint?: string; items: ScheduleItem[] }) {
  return (
    <section aria-label={title}>
      <h3 className="text-sm font-semibold">{title}</h3>
      {hint && <p className="text-xs text-muted-foreground">{hint}</p>}
      <ul className="mt-1 divide-y divide-border/60">
        {items.map((item) => (
          <li key={`${item.expenseId}:${item.number}`} className="flex items-center justify-between gap-3 py-2 text-sm">
            <span>
              {item.description}{' '}
              <span className="text-muted-foreground">
                {item.number} de {item.installmentCount}
                {item.paid ? ' · paga' : ''}
              </span>
            </span>
            <span className="font-semibold tabular-nums">{formatBrl(item.amountCents)}</span>
          </li>
        ))}
      </ul>
    </section>
  )
}

function PurchasesTable({ purchases }: { purchases: SchedulePurchase[] }) {
  const [sort, setSort] = useState<Sort>({ key: 'end', direction: 'ascending' })
  const rows = [...purchases].sort((a, b) => comparators[sort.key](a, b) * (sort.direction === 'ascending' ? 1 : -1))

  function column(key: SortKey, header: string, render: TableColumn<SchedulePurchase>['render'], align?: 'end') {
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
    } satisfies TableColumn<SchedulePurchase>
  }

  return (
    <Table
      caption="Todas as compras parceladas"
      rows={rows}
      rowKey={(purchase) => purchase.expenseId}
      columns={[
        column('description', 'Compra', (purchase) => purchase.description),
        column('category', 'Categoria', (purchase) => purchase.category.name),
        column(
          'progress',
          'Andamento',
          (purchase) => (
            <span className="flex items-center gap-2">
              <span aria-hidden="true" className="h-1.5 w-20 overflow-hidden rounded-full bg-muted">
                <span className="block h-full rounded-full bg-primary" style={{ width: `${(purchase.paidCount / purchase.installmentCount) * 100}%` }} />
              </span>
              {purchase.paidCount} de {purchase.installmentCount} pagas
            </span>
          ),
        ),
        column('installment', 'Próxima parcela', (purchase) => formatBrl(purchase.installmentCents), 'end'),
        column('remaining', 'Falta pagar', (purchase) => formatBrl(purchase.remainingCents), 'end'),
        column('end', 'Acaba em', (purchase) => (
          <span className="rounded-full bg-secondary px-2.5 py-0.5 text-xs font-semibold text-secondary-foreground">
            {formatReferenceMonth(monthOf(purchase.lastDueDate))}
          </span>
        )),
      ]}
    />
  )
}
