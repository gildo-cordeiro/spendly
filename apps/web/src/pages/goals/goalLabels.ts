import type { Goal } from '@spendly/api-client'

export const statusLabels: Record<Goal['status'], string> = {
  IN_PROGRESS: 'Em andamento',
  ACHIEVED: 'Meta atingida',
  OVERDUE: 'Prazo vencido',
}

const coverageFormat = new Intl.NumberFormat('pt-BR', { minimumFractionDigits: 1, maximumFractionDigits: 1 })

/** 340 vira "3,4 meses"; só formata o valor calculado pela API. */
export function formatCoverage(hundredths: number): string {
  return `${coverageFormat.format(Math.floor(hundredths / 10) / 10)} meses`
}
