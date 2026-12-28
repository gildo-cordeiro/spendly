import { useId } from 'react'
import { Bar, CartesianGrid, ComposedChart, Line, ReferenceArea, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts'
import { goalTransferLine } from '../../lib/goalTransfers'
import { formatBrl } from '../../lib/money'

export type MonthlyBarsPoint = {
  key: string
  label: string
  expensesCents: number
  incomeCents: number | null
  goalTransfersCents: number
  balanceCents: number | null
}

type BarShapeProps = { x?: number; y?: number; width?: number; height?: number; fill?: string }

const depth = 9

function prefersMotion() {
  return typeof matchMedia === 'function' && !matchMedia('(prefers-reduced-motion: reduce)').matches
}

function compactMoney(cents: number) {
  const reais = cents / 100
  const abs = Math.abs(reais)
  if (abs >= 1000) return `R$ ${(reais / 1000).toLocaleString('pt-BR', { maximumFractionDigits: 1 })}k`
  return `R$ ${reais.toLocaleString('pt-BR', { maximumFractionDigits: 0 })}`
}

function VolumeBar({ x = 0, y = 0, width = 0, height = 0, fill, shine }: BarShapeProps & { shine: string }) {
  if (height <= 0 || width <= 0) return null
  const top = depth * 0.55
  const side = Math.min(depth, width / 2)
  return (
    <g style={{ filter: 'drop-shadow(0 6px 6px rgb(var(--shadow-color) / 0.3))' }}>
      <rect x={x} y={y} width={width} height={height} fill={fill} />
      <rect x={x} y={y} width={width} height={height} fill={`url(#${shine})`} />
      <polygon
        points={`${x + width},${y} ${x + width + side},${y - top} ${x + width + side},${y + height - top} ${x + width},${y + height}`}
        fill="black"
        opacity={0.2}
      />
      <polygon
        points={`${x},${y} ${x + side},${y - top} ${x + width + side},${y - top} ${x + width},${y}`}
        fill="white"
        opacity={0.35}
      />
    </g>
  )
}

function ChartTooltip({ active, payload, hasIncome }: { active?: boolean; payload?: { payload: MonthlyBarsPoint }[]; hasIncome: boolean }) {
  const point = active ? payload?.[0]?.payload : undefined
  if (!point) return null
  const transfer = hasIncome ? goalTransferLine(point.goalTransfersCents) : null
  return (
    <div className="rounded-xl bg-foreground px-3 py-2 text-xs leading-relaxed text-background shadow-lg">
      <p className="font-semibold">{point.label}</p>
      {hasIncome && <p>Receitas {formatBrl(point.incomeCents ?? 0)}</p>}
      <p>Despesas {formatBrl(point.expensesCents)}</p>
      {transfer && <p>{transfer.label} {transfer.value}</p>}
      {hasIncome && point.balanceCents != null && <p>Saldo {formatBrl(point.balanceCents)}</p>}
    </div>
  )
}

export function MonthlyBarsChart({ points, selected, hasIncome }: { points: MonthlyBarsPoint[]; selected: string; hasIncome: boolean }) {
  const animate = prefersMotion()
  const shine = useId()
  const selectedLabel = points.find((point) => point.key === selected)?.label
  return (
    <div className="h-72 w-full">
      <ResponsiveContainer width="100%" height="100%" initialDimension={{ width: 800, height: 288 }}>
        <ComposedChart data={points} margin={{ top: 16, right: 12, bottom: 0, left: 0 }} barGap={4} accessibilityLayer={false}>
          <defs>
            <linearGradient id={shine} x1="0" x2="1" y1="0" y2="0">
              <stop offset="0" stopColor="white" stopOpacity={0.3} />
              <stop offset="0.45" stopColor="white" stopOpacity={0} />
            </linearGradient>
          </defs>
          <CartesianGrid vertical={false} stroke="var(--border)" strokeDasharray="3 5" />
          {selectedLabel && <ReferenceArea x1={selectedLabel} x2={selectedLabel} fill="var(--secondary)" fillOpacity={0.6} ifOverflow="visible" radius={12} />}
          <XAxis dataKey="label" axisLine={false} tickLine={false} tick={{ fill: 'var(--muted-foreground)', fontSize: 12 }} />
          <YAxis width={64} axisLine={false} tickLine={false} tickFormatter={compactMoney} tick={{ fill: 'var(--muted-foreground)', fontSize: 12 }} />
          <Tooltip cursor={{ fill: 'var(--secondary)', fillOpacity: 0.5, radius: 12 }} content={<ChartTooltip hasIncome={hasIncome} />} />
          {hasIncome && (
            <Bar dataKey="incomeCents" name="Receitas" fill="var(--success)" maxBarSize={38} shape={<VolumeBar shine={shine} />} isAnimationActive={animate} animationDuration={900} animationBegin={90} animationEasing="ease-out" />
          )}
          <Bar dataKey="expensesCents" name="Despesas" fill="var(--destructive)" maxBarSize={38} shape={<VolumeBar shine={shine} />} isAnimationActive={animate} animationDuration={900} animationEasing="ease-out" />
          {hasIncome && (
            <Line
              dataKey="balanceCents"
              name="Saldo do mês"
              type="monotone"
              stroke="var(--primary)"
              strokeWidth={3.5}
              dot={{ r: 5, fill: 'var(--card)', stroke: 'var(--primary)', strokeWidth: 3 }}
              activeDot={{ r: 7 }}
              isAnimationActive={animate}
              animationBegin={500}
              animationDuration={1300}
              style={{ filter: 'drop-shadow(0 4px 6px color-mix(in srgb, var(--primary) 50%, transparent))' }}
            />
          )}
        </ComposedChart>
      </ResponsiveContainer>
    </div>
  )
}
