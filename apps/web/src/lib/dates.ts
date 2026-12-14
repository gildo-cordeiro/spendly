const display = new Intl.DateTimeFormat('pt-BR')

export const productTimeZone = 'America/Fortaleza'

const todayInZone = new Intl.DateTimeFormat('en-CA', {
  timeZone: productTimeZone,
  year: 'numeric',
  month: '2-digit',
  day: '2-digit',
})

const isoDate = /^(\d{4})-(\d{2})-(\d{2})$/

export function formatDate(date: Date): string {
  return display.format(date)
}

export function toIsoDate(date: Date): string {
  const year = String(date.getFullYear()).padStart(4, '0')
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${year}-${month}-${day}`
}

export function fromIsoDate(text: string): Date | null {
  const match = isoDate.exec(text)
  if (!match) return null
  const date = new Date(Number(match[1]), Number(match[2]) - 1, Number(match[3]))
  return toIsoDate(date) === text ? date : null
}

export function todayIsoDate(now: Date = new Date()): string {
  return todayInZone.format(now)
}
