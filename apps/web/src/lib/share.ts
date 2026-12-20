const fullShare = 10000

/** Participação em pontos-base como percentual em texto: 1250 vira "12,5%", 3333 vira "33,33%". */
export function formatShare(basisPoints: number): string {
  if (!Number.isSafeInteger(basisPoints) || basisPoints < 0 || basisPoints > fullShare) {
    throw new RangeError(`Participação inválida: ${basisPoints}`)
  }
  const whole = Math.trunc(basisPoints / 100)
  const fraction = (basisPoints % 100).toString().padStart(2, '0').replace(/0+$/, '')
  return fraction === '' ? `${whole}%` : `${whole},${fraction}%`
}

/** Largura de uma barra proporcional à participação, em CSS. */
export function shareWidth(basisPoints: number): string {
  return `${basisPoints / 100}%`
}
