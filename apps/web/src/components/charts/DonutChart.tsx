import { useState } from 'react'
import { cn } from '../../lib/utils'

export type DonutSlice = { key: string; label: string; basisPoints: number; color: string; detail?: string }

const radius = 60
const circumference = 2 * Math.PI * radius

type DonutChartProps = {
  slices: DonutSlice[]
  centerLabel?: string
  centerDetail?: string
  activeKey?: string | null
  onActiveChange?: (key: string | null) => void
  className?: string
}

export function DonutChart({ slices, centerLabel, centerDetail, activeKey, onActiveChange, className }: DonutChartProps) {
  const [inner, setInner] = useState<string | null>(null)
  const active = activeKey === undefined ? inner : activeKey
  const setActive = (key: string | null) => {
    setInner(key)
    onActiveChange?.(key)
  }
  const visible = slices.filter((slice) => slice.basisPoints > 0)
  const total = visible.reduce((sum, slice) => sum + slice.basisPoints, 0)
  const starts = visible.map((_, index) =>
    visible.slice(0, index).reduce((sum, slice) => sum + (circumference * slice.basisPoints) / total, 0),
  )
  const shown = visible.find((slice) => slice.key === active)

  return (
    <div className={cn('relative size-52 shrink-0', className)}>
      <svg viewBox="0 0 170 170" className="size-full overflow-visible drop-shadow-[0_12px_12px_rgb(var(--shadow-color)/0.35)]" onMouseLeave={() => setActive(null)}>
        <g transform="rotate(-90 85 85)">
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
              strokeWidth={active === slice.key ? 28 : 20}
              strokeDasharray={`${Math.max(length - 3, 0)} 999`}
              strokeDashoffset={-start}
              opacity={active && active !== slice.key ? 0.3 : 1}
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
        </g>
      </svg>
      <div aria-hidden="true" className="pointer-events-none absolute inset-0 grid place-items-center text-center">
        <span className="flex max-w-28 flex-col text-xs leading-tight text-muted-foreground">
          {shown ? (
            <>
              <span className="text-xl font-bold text-foreground tabular-nums">{(shown.basisPoints / 100).toLocaleString('pt-BR')}%</span>
              <span className="truncate font-semibold text-foreground">{shown.label}</span>
              {shown.detail && <span className="tabular-nums">{shown.detail}</span>}
            </>
          ) : (
            <>
              {centerDetail && <span className="text-base font-bold text-foreground tabular-nums">{centerDetail}</span>}
              <span className="truncate">{centerLabel}</span>
            </>
          )}
        </span>
      </div>
    </div>
  )
}
