/** Converte "50", "12,5" ou "12.5" (até 2 casas) em pontos-base; `null` se o texto não for um percentual. */
export function parsePercentBasisPoints(text: string): number | null {
  const match = /^(\d{1,3})(?:[,.](\d{1,2}))?$/.exec(text.trim())
  if (!match) return null
  const whole = Number(match[1])
  const fraction = Number((match[2] ?? '').padEnd(2, '0'))
  return whole * 100 + fraction
}

/** Texto de um percentual para o campo: 5000 vira "50" e 1250 vira "12,5". */
export function percentFieldText(basisPoints: number): string {
  const whole = Math.trunc(basisPoints / 100)
  const fraction = (basisPoints % 100).toString().padStart(2, '0').replace(/0+$/, '')
  return fraction === '' ? `${whole}` : `${whole},${fraction}`
}
