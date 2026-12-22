import { useId, useState } from 'react'

export type TrendPoint = { key: string; label: string; value: number | null; display: string }

const width = 700
const height = 160
const margin = 20

export function TrendLine({ points }: { points: TrendPoint[] }) {
  const gradient = useId()
  const [active, setActive] = useState<number | null>(null)
  if (points.length < 2) return null
  const values = points.flatMap((point) => (point.value === null ? [] : [point.value]))
  if (values.length === 0) return null
  const highest = Math.max(...values, 0)
  const lowest = Math.min(...values, 0)
  const span = highest - lowest || 1
  const coordinates = points.map((point, index) => ({
    x: margin + (index * (width - 2 * margin)) / (points.length - 1),
    y: height - margin - (((point.value ?? lowest) - lowest) / span) * (height - 2 * margin),
  }))
  const known = coordinates.filter((_, index) => points[index].value !== null)
  const line = known.map((c, index) => `${index ? 'L' : 'M'}${c.x.toFixed(1)} ${c.y.toFixed(1)}`).join(' ')
  const last = known[known.length - 1]
  const hovered = active === null ? null : coordinates[active]

  return (
    <div>
      <div className="relative">
      <svg viewBox={`0 0 ${width} ${height}`} className="w-full" onMouseLeave={() => setActive(null)}>
        <defs>
          <linearGradient id={gradient} x1="0" y1="0" x2="0" y2="1">
            <stop offset="0" stopColor="var(--primary)" stopOpacity="0.25" />
            <stop offset="1" stopColor="var(--primary)" stopOpacity="0" />
          </linearGradient>
        </defs>
        <path
          d={`${line} L${last.x} ${height} L${known[0].x} ${height}Z`}
          fill={`url(#${gradient})`}
          className="chart-fade"
          style={{ '--d': '700ms' } as React.CSSProperties}
        />
        <path d={line} pathLength={1} fill="none" stroke="var(--primary)" strokeWidth="3" strokeLinecap="round" className="chart-draw" />
        {coordinates.map((c, index) =>
          points[index].value === null ? null : (
          <circle
            key={points[index].key}
            cx={c.x}
            cy={c.y}
            r={active === index ? 7 : 5}
            fill="var(--card)"
            stroke="var(--primary)"
            strokeWidth="2.5"
            className="chart-fade transition-[r] duration-200"
            style={{ '--i': index, '--d': '500ms' } as React.CSSProperties}
            tabIndex={0}
            aria-label={`${points[index].label}: ${points[index].display}`}
            onMouseEnter={() => setActive(index)}
            onFocus={() => setActive(index)}
            onBlur={() => setActive(null)}
          />
          ),
        )}
      </svg>
      {hovered && active !== null && (
        <span
          className="pointer-events-none absolute -translate-x-1/2 -translate-y-full rounded-lg bg-foreground px-2 py-1 text-xs whitespace-nowrap text-background"
          style={{ left: `${(hovered.x / width) * 100}%`, top: `${(hovered.y / height) * 100}%` }}
        >
          {points[active].label}: {points[active].display}
        </span>
      )}
      </div>
      <div className="relative mt-1 h-4 text-xs text-muted-foreground" aria-hidden="true">
        {points.map((point, index) => (
          <span key={point.key} className="absolute -translate-x-1/2" style={{ left: `${(coordinates[index].x / width) * 100}%` }}>
            {point.label}
          </span>
        ))}
      </div>
    </div>
  )
}
