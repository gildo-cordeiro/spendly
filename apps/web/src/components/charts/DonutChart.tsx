import { useState } from 'react'
import { cn } from '../../lib/cn'

export type DonutSlice = { key: string; label: string; basisPoints: number; color: string }

const radius = 60
const circumference = 2 * Math.PI * radius

export function DonutChart({ slices, centerLabel, className }: { slices: DonutSlice[]; centerLabel?: string; className?: string }) {
  const [active, setActive] = useState<string | null>(null)
  const visible = slices.filter((slice) => slice.basisPoints > 0)
  const total = visible.reduce((sum, slice) => sum + slice.basisPoints, 0)
  const starts = visible.map((_, index) =>
    visible.slice(0, index).reduce((sum, slice) => sum + (circumference * slice.basisPoints) / total, 0),
  )
  const shown = visible.find((slice) => slice.key === active)

  return (
    <div className={cn('relative size-44 shrink-0', className)}>
      <svg viewBox="0 0 170 170" className="size-full -rotate-90" onMouseLeave={() => setActive(null)}>
        {visible.map((slice, index) => {
          const length = (circumference * slice.basisPoints) / total
          const start = starts[index]
          return (
            <circle
              key={slice.key}
              cx="85"
              cy="85"
              r={radius}
              fill="none"
              stroke={slice.color}
              strokeWidth={active === slice.key ? 24 : 18}
              strokeDasharray={`${Math.max(length - 2, 0)} 999`}
              strokeDashoffset={-start}
              opacity={active && active !== slice.key ? 0.4 : 1}
              className="chart-ring transition-[stroke-width,opacity] duration-200"
              style={{ '--i': index } as React.CSSProperties}
              tabIndex={0}
              aria-label={`${slice.label}: ${(slice.basisPoints / 100).toLocaleString('pt-BR')}%`}
              onMouseEnter={() => setActive(slice.key)}
              onFocus={() => setActive(slice.key)}
              onBlur={() => setActive(null)}
            />
          )
        })}
      </svg>
      <div aria-hidden="true" className="pointer-events-none absolute inset-0 grid place-items-center text-center">
        <span className="flex max-w-24 flex-col text-xs leading-tight text-muted-foreground">
          <span className="truncate font-semibold text-foreground">{shown?.label ?? centerLabel}</span>
          {shown && <span className="tabular-nums">{(shown.basisPoints / 100).toLocaleString('pt-BR')}%</span>}
        </span>
      </div>
    </div>
  )
}
