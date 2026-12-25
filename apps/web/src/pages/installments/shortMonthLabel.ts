const shortMonth = new Intl.DateTimeFormat('pt-BR', { month: 'short', timeZone: 'UTC' })

export function shortMonthLabel(month: string) {
  const [year, value] = month.split('-').map(Number)
  return shortMonth.format(new Date(Date.UTC(year, value - 1, 1))).replace('.', '')
}
