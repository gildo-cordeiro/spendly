const fullShare = 10000

function isValidShare(basisPoints: number): boolean {
  return Number.isSafeInteger(basisPoints) && basisPoints >= 0 && basisPoints <= fullShare
}

/** Participação em pontos-base como percentual em texto: 1250 vira "12,5%", 3333 vira "33,33%"; inválida vira "—". */
export function formatShare(basisPoints: number): string {
  if (!isValidShare(basisPoints)) return '—'

  const whole = Math.trunc(basisPoints / 100)
  const fraction = (basisPoints % 100).toString().padStart(2, '0').replace(/0+$/, '')
  return fraction === '' ? `${whole}%` : `${whole},${fraction}%`
}

/** Largura de uma barra proporcional à participação, em CSS. */
export function shareWidth(basisPoints: number): string {
  return isValidShare(basisPoints) ? `${basisPoints / 100}%` : '0%'
}

/** Parte usada de um limite em pontos-base; passa de 100% quando estoura: 11000 vira "110%". */
export function formatUsage(basisPoints: number): string {
  if (!Number.isSafeInteger(basisPoints) || basisPoints < 0) return '—'
  const whole = Math.trunc(basisPoints / 100)
  const fraction = (basisPoints % 100).toString().padStart(2, '0').replace(/0+$/, '')
  return fraction === '' ? `${whole}%` : `${whole},${fraction}%`
}

/** Largura da barra de uso, limitada a 100% da trilha. */
export function usageWidth(basisPoints: number): string {
  if (!Number.isSafeInteger(basisPoints) || basisPoints < 0) return '0%'
  return `${Math.min(basisPoints, fullShare) / 100}%`
}
