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
