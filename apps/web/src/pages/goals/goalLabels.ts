import type { Goal } from '@spendly/api-client'

export const statusLabels: Record<Goal['status'], string> = {
  IN_PROGRESS: 'Em andamento',
  ACHIEVED: 'Meta atingida',
  OVERDUE: 'Prazo vencido',
}
