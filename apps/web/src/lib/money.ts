const brl = new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' })
const plain = new Intl.NumberFormat('pt-BR', { minimumFractionDigits: 2, maximumFractionDigits: 2 })

/** Centavos como decimal exato em texto ("123456" vira "1234.56"), sem passar por ponto flutuante. */
function centsToDecimalString(cents: number): `${number}` {
  if (!Number.isSafeInteger(cents)) {
    throw new RangeError(`Valor em centavos inválido: ${cents}`)
  }
  const negative = cents < 0
  const digits = Math.abs(cents).toString().padStart(3, '0')
  const decimal = `${digits.slice(0, -2)}.${digits.slice(-2)}`
  return `${negative ? '-' : ''}${decimal}` as `${number}`
}

/** 123456 vira "R$ 1.234,56". */
export function formatBrl(cents: number): string {
  return brl.format(centsToDecimalString(cents))
}

/** 123456 vira "1.234,56". */
export function formatCents(cents: number): string {
  return plain.format(centsToDecimalString(cents))
}

/** Até R$ 999.999.999,99, dentro do limite seguro de inteiros do JavaScript. */
const maxDigits = 11

/** Lê só os dígitos digitados como centavos ("12,34" vira 1234); vazio vira `null`. */
export function parseCents(text: string): number | null {
  const digits = text.replace(/\D/g, '').replace(/^0+/, '').slice(0, maxDigits)
  return digits === '' ? null : Number(digits)
}
