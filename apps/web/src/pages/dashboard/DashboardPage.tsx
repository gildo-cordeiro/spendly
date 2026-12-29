import type { Category, CategoryShare, MonthlySummary, RegistrantShare } from '@spendly/api-client'
import { ChevronDown, PieChart, Receipt, TableProperties } from 'lucide-react'
import type { CSSProperties, ReactNode } from 'react'
import { useState } from 'react'
import { Link } from 'react-router'
import { monthParam, useReferenceMonth } from '../../app/useReferenceMonth'
import { DonutChart } from '../../components/charts/DonutChart'
import { Card } from '../../components/ui'
import { buttonVariants } from '../../components/ui/buttonVariants'
import { cn } from '../../lib/cn'
import { formatBrl } from '../../lib/money'
import { type ReferenceMonth, formatReferenceMonth } from '../../lib/referenceMonth'
import { formatShare, shareWidth } from '../../lib/share'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { type BudgetGroup, budgetGroupLabels, categoryBackground, hasCategoryColor } from '../categories/categoryAppearance'
import { ErrorMessage } from '../ErrorMessage'
import { useActiveProfile } from '../../profile/profileContext'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { MonthTotals, MonthTotalsSkeleton } from '../summary/MonthTotals'
import { CategoryComparisonCard } from './CategoryComparisonCard'
import { AttentionCard } from './CommitmentsCards'
import { PaymentMethodCard, PlanTargetsCard } from './DistributionCards'
import { ForecastCard } from './ForecastCard'
import { HistoryCard } from './HistoryCard'
import { MoodCard } from './MoodCard'
import { BudgetOverviewCard, IncomeExpenseCards } from './MonthOverview'

const budgetGroupTones: Record<BudgetGroup, string> = {
  NEEDS: 'bg-primary',
  WANTS: 'bg-accent',
  SAVINGS: 'bg-success',
  UNCLASSIFIED: 'bg-muted-foreground/40',
}

export function DashboardPage() {
  useDocumentTitle('Dashboard')
  const gateway = useExpensesGateway()
  const profile = useActiveProfile()
  const [month] = useReferenceMonth()
  const summary = useApiResource(`summary:${month}`, () => gateway.monthlySummary(month))
  const plan = useApiResource(`dashboard-plan:${month}`, () => gateway.monthlyPlan(month))
  const [lastData, setLastData] = useState<MonthlySummary>()
  if (summary.data && summary.data !== lastData) setLastData(summary.data)
  const data = summary.data ?? lastData

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Dashboard"
        eyebrow={formatReferenceMonth(month)}
        description="Como está o seu mês: quanto saiu, para onde foi e o que vem pela frente."
      />

      {summary.failure ? (
        <Card>
          <ErrorMessage failure={summary.failure} onRetry={summary.reload} />
        </Card>
      ) : !data ? (
        <DashboardSkeleton />
      ) : (
        <div
          className={cn('flex flex-col gap-6 transition-opacity duration-300', summary.loading && 'opacity-60')}
          aria-busy={summary.loading || undefined}
        >
          <BudgetOverviewCard summary={data} />
          <IncomeExpenseCards summary={data} />
          <ForecastCard summary={data} onChanged={summary.reload} />
          <AttentionCard plan={plan} />
          <MoodCard month={month} />
          <Card heading={profile === 'COUPLE' ? 'Resumo do casal' : 'Resumo do mês'}>
            <MonthTotals totals={data} showBalance={false} />
          </Card>
          <div className="grid gap-6 lg:grid-cols-[minmax(0,3fr)_minmax(0,2fr)]">
            <CategoriesCard summary={data} />
            <div className="flex flex-col gap-6">
              <BudgetGroupsCard summary={data} />
              {profile === 'COUPLE' && <RegistrantsCard registrants={data.byRegistrant} />}
              <PaymentMethodCard month={month} />
            </div>
          </div>
          <CategoryComparisonCard month={month} />
          <HistoryCard month={month} />
          <PlanTargetsCard plan={plan} />
        </div>
      )}
    </div>
  )
}

function RegistrantsCard({ registrants }: { registrants: RegistrantShare[] }) {
  return (
    <Card heading="Quem registrou">
      {registrants.length === 0 ? (
        <p className="text-sm text-muted-foreground">Nenhuma despesa do casal neste mês.</p>
      ) : (
        <ul className="flex flex-col gap-4">
          {registrants.map((registrant, index) => (
            <li key={registrant.userId} className="flex flex-col gap-2" style={{ '--i': index } as CSSProperties}>
              <div className="flex items-baseline justify-between gap-3">
                <span className="truncate font-medium">{registrant.name}</span>
                <span className="flex shrink-0 items-baseline gap-2">
                  <span className="font-semibold tabular-nums">{formatBrl(registrant.totalCents)}</span>
                  <span className="text-xs text-muted-foreground tabular-nums">{formatShare(registrant.shareBasisPoints)}</span>
                </span>
              </div>
              <div className="h-2 overflow-hidden rounded-full bg-muted" aria-hidden="true">
                <div
                  className="chart-grow-x h-full rounded-full bg-linear-to-r from-primary to-accent"
                  style={{ width: shareWidth(registrant.shareBasisPoints) }}
                />
              </div>
            </li>
          ))}
        </ul>
      )}
    </Card>
  )
}

// A API devolve byCategory do maior para o menor valor.
const visibleCategories = 6

function CategoriesCard({ summary }: { summary: MonthlySummary }) {
  const [activeKey, setActiveKey] = useState<string | null>(null)
  const [expanded, setExpanded] = useState(false)
  const hidden = summary.byCategory.slice(visibleCategories)
  const hiddenCents = hidden.reduce((sum, share) => sum + share.totalCents, 0)
  const hiddenBasisPoints = hidden.reduce((sum, share) => sum + share.shareBasisPoints, 0)
  const shown = expanded ? summary.byCategory : summary.byCategory.slice(0, visibleCategories)
  const monthName = formatReferenceMonth(summary.month).toLocaleLowerCase('pt-BR')
  return (
    <Card heading="Despesas por categoria" className="flex flex-col">
      {summary.byCategory.length === 0 ? (
        <EmptyState
          icon={<Receipt className="size-5" />}
          message={`Nenhuma despesa em ${monthName}.`}
          action={<SheetLink month={summary.month}>Registrar na planilha</SheetLink>}
        />
      ) : (
        <>
          <div className="mb-5 flex flex-wrap items-center gap-x-6 gap-y-3">
            <DonutChart
              centerLabel="gastos no mês"
              centerDetail={formatBrl(summary.totalCents)}
              activeKey={activeKey}
              onActiveChange={setActiveKey}
              slices={summary.byCategory.map((share) => ({
                key: share.category.id,
                label: share.category.name,
                basisPoints: share.shareBasisPoints,
                detail: formatBrl(share.totalCents),
                color: hasCategoryColor(share.category.color) ? share.category.color : 'var(--primary)',
              }))}
            />
            <p className="text-sm text-muted-foreground">Participação de cada categoria nas despesas do mês.</p>
          </div>
          <ul className={cn('grid gap-x-8 gap-y-2', expanded && 'sm:grid-cols-2')}>
            {shown.map((share, index) => (
              <CategoryRow key={share.category.id} share={share} index={index} active={activeKey === share.category.id} onActive={setActiveKey} />
            ))}
          </ul>
          {hidden.length > 0 && (
            <button
              type="button"
              aria-expanded={expanded}
              onClick={() => setExpanded((value) => !value)}
              className="mt-3 flex w-full items-center justify-between gap-3 rounded-xl border border-dashed border-border px-3 py-2.5 text-sm transition-colors hover:bg-secondary"
            >
              <span className="flex items-center gap-2 font-medium">
                <ChevronDown className={cn('size-4 transition-transform duration-200', expanded && 'rotate-180')} aria-hidden="true" />
                {expanded ? 'Mostrar só as maiores' : `Ver mais ${hidden.length} ${hidden.length === 1 ? 'categoria' : 'categorias'}`}
              </span>
              {!expanded && (
                <span className="flex items-baseline gap-2 tabular-nums">
                  <span className="font-semibold">{formatBrl(hiddenCents)}</span>
                  <span className="text-xs text-muted-foreground">{formatShare(hiddenBasisPoints)} do mês</span>
                </span>
              )}
            </button>
          )}
          <div className="mt-5 flex justify-end">
            <SheetLink month={summary.month}>Ver despesas na planilha</SheetLink>
          </div>
        </>
      )}
    </Card>
  )
}

function CategoryRow({ share, index, active, onActive }: { share: CategoryShare; index: number; active: boolean; onActive: (key: string | null) => void }) {
  const { category } = share
  return (
    <li
      className={cn('-mx-2 flex flex-col gap-2 rounded-xl px-2 py-1 transition-colors duration-200', active && 'bg-secondary')}
      style={{ '--i': index } as CSSProperties}
      onMouseEnter={() => onActive(category.id)}
      onMouseLeave={() => onActive(null)}
    >
      <div className="flex items-baseline justify-between gap-3">
        <span className="flex min-w-0 items-center gap-2.5">
          <CategoryDot category={category} />
          <span className="flex min-w-0 flex-col">
            <span className="truncate font-medium">
              {category.name}
              {category.archived && <span className="font-normal text-muted-foreground"> (arquivada)</span>}
            </span>
            <span className="text-xs text-muted-foreground">{budgetGroupLabels[category.budgetGroup]}</span>
          </span>
        </span>
        <span className="flex shrink-0 flex-col items-end">
          <span className="font-semibold tabular-nums">{formatBrl(share.totalCents)}</span>
          <span className="text-xs text-muted-foreground tabular-nums">{formatShare(share.shareBasisPoints)} do mês</span>
        </span>
      </div>
      <div className="h-2 overflow-hidden rounded-full bg-muted" aria-hidden="true">
        <div
          className={cn(
            'chart-grow-x h-full rounded-full',
            !hasCategoryColor(category.color) && 'bg-linear-to-r from-primary to-accent',
          )}
          style={{ width: shareWidth(share.shareBasisPoints), ...categoryBackground(category.color) }}
        />
      </div>
    </li>
  )
}

function CategoryDot({ category }: { category: Category }) {
  return (
    <span
      className={cn(
        'size-3 shrink-0 rounded-full ring-2 ring-card',
        !hasCategoryColor(category.color) && 'bg-linear-to-br from-primary to-accent',
      )}
      style={categoryBackground(category.color)}
      aria-hidden="true"
    />
  )
}

function BudgetGroupsCard({ summary }: { summary: MonthlySummary }) {
  const groups = summary.byBudgetGroup
  const hasSpending = summary.totalCents > 0
  return (
    <Card heading="Distribuição no 50/30/20">
      {hasSpending ? (
        <div className="flex flex-col gap-4">
          <div className="flex h-3 gap-0.5 overflow-hidden rounded-full bg-muted" aria-hidden="true">
            {groups
              .filter((group) => group.shareBasisPoints > 0)
              .map((group, index) => (
                <div
                  key={group.budgetGroup}
                  className={cn('chart-grow-x h-full', budgetGroupTones[group.budgetGroup])}
                  style={{ width: shareWidth(group.shareBasisPoints), '--i': index } as CSSProperties}
                />
              ))}
          </div>
          <dl className="flex flex-col gap-2.5 text-sm">
            {groups.map((group) => (
              <div key={group.budgetGroup} className="flex items-center justify-between gap-3">
                <dt className="flex items-center gap-2">
                  <span className={cn('size-2.5 rounded-full', budgetGroupTones[group.budgetGroup])} aria-hidden="true" />
                  {budgetGroupLabels[group.budgetGroup]}
                </dt>
                <dd className="flex items-baseline gap-2 tabular-nums">
                  <span className="font-semibold">{formatBrl(group.totalCents)}</span>
                  <span className="w-14 text-right text-xs text-muted-foreground">{formatShare(group.shareBasisPoints)}</span>
                </dd>
              </div>
            ))}
          </dl>
          <p className="text-xs text-muted-foreground">
            Quanto do mês foi para cada grupo. As metas de cada grupo chegam com o planejamento.
          </p>
        </div>
      ) : (
        <EmptyState icon={<PieChart className="size-5" />} message="Sem despesas para distribuir neste mês." />
      )}
    </Card>
  )
}

function SheetLink({ month, children }: { month: ReferenceMonth; children: ReactNode }) {
  return (
    <Link
      to={{ pathname: '/planilha', search: `?${new URLSearchParams({ [monthParam]: month })}` }}
      className={buttonVariants({ variant: 'secondary', size: 'sm' })}
    >
      <TableProperties aria-hidden="true" />
      {children}
    </Link>
  )
}

function EmptyState({ icon, message, action }: { icon: ReactNode; message: string; action?: ReactNode }) {
  return (
    <div className="flex flex-col items-center gap-3 py-6 text-center">
      <span
        className="grid size-11 place-items-center rounded-xl bg-linear-to-br from-primary/15 to-accent/25 text-primary"
        aria-hidden="true"
      >
        {icon}
      </span>
      <p className="text-sm text-muted-foreground">{message}</p>
      {action}
    </div>
  )
}

function DashboardSkeleton() {
  return (
    <div className="flex flex-col gap-6" role="status">
      <Card>
        <MonthTotalsSkeleton />
      </Card>
      <div className="grid gap-6 lg:grid-cols-[minmax(0,3fr)_minmax(0,2fr)]" aria-hidden="true">
        <div className="h-72 animate-pulse rounded-2xl bg-muted" />
        <div className="h-72 animate-pulse rounded-2xl bg-muted" />
      </div>
    </div>
  )
}
