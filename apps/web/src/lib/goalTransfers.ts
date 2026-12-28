import { formatBrl } from './money'

export function goalTransferLine(transfersCents: number) {
  if (transfersCents === 0) return null
  const saved = transfersCents > 0
  const sign = saved ? '−' : '+'
  return { label: saved ? 'Guardado nas metas' : 'Retirado das metas', value: `${sign} ${formatBrl(Math.abs(transfersCents))}` }
}
