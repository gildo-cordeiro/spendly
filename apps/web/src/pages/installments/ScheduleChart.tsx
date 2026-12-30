import { cn } from '../../lib/utils'
import { formatBrl, formatCents } from '../../lib/money'
import { formatReferenceMonth } from '../../lib/referenceMonth'
import { shortMonthLabel } from './shortMonthLabel'

export type ChartPoint = { month: string; totalCents: number }

type ScheduleChartProps = {
  months: ChartPoint[]
  selected: string
  onSelect: (month: string) => void
}

export function ScheduleChart({ months, selected, onSelect }: ScheduleChartProps) {
  const highest = Math.max(...months.map((month) => month.totalCents), 1)
  return (
    <div className="overflow-x-auto pb-1">
      <ul className="flex h-60 min-w-max items-end gap-3" aria-label="Parcelas que vencem em cada mês">
        {months.map((month, index) => {
          const active = month.month === selected
          const showYear = index === 0 || month.month.endsWith('-01')
          return (
            <li key={month.month} className="flex h-full min-w-14 flex-1 flex-col justify-end">
              <button
                type="button"
                aria-pressed={active}
                onClick={() => onSelect(month.month)}
                className="group flex h-full cursor-pointer flex-col items-center justify-end gap-1.5 rounded-lg outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background"
              >
                <span className="sr-only">{`${formatReferenceMonth(month.month)}: ${formatBrl(month.totalCents)}`}</span>
                <span
                  aria-hidden="true"
                  className={cn('text-xs font-semibold', active ? 'text-primary-strong' : 'text-foreground')}
                >
                  {formatCents(month.totalCents).split(',')[0]}
                </span>
                <span
                  aria-hidden="true"
                  className={cn(
                    'chart-grow-y w-full rounded-t-lg transition-colors',
                    active ? 'bg-primary' : 'bg-lilac group-hover:bg-primary/70',
                  )}
                  style={{ height: `${Math.max((month.totalCents / highest) * 160, 4)}px`, ['--i' as string]: index }}
                />
                <span
                  aria-hidden="true"
                  className={cn('text-xs', active ? 'font-bold text-primary-strong' : 'text-muted-foreground')}
                >
                  {shortMonthLabel(month.month)}
                  {showYear && <span className="block text-[10px] font-normal">{month.month.slice(0, 4)}</span>}
                </span>
              </button>
            </li>
          )
        })}
      </ul>
    </div>
  )
}
