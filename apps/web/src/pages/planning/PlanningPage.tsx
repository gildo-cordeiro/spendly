import type { Budget, Category, Income, MonthlyPlan } from '@spendly/api-client'
import { type ReactNode, useState } from 'react'
import { useReferenceMonth } from '../../app/useReferenceMonth'
import { Alert, Card } from '../../components/ui'
import { formatReferenceMonth } from '../../lib/referenceMonth'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { BudgetCard } from './BudgetCard'
import { CategoryGroupsCard } from './CategoryGroupsCard'
import { IncomeCard } from './IncomeCard'
import { PlanCard } from './PlanCard'

export type PlanningData = {
  plan: MonthlyPlan | null
  budget: Budget | null
  incomeTracking: boolean
  incomes: Income[]
  categories: Category[]
}

export type PlanningActions = {
  /** Executa a ação, recarrega os dados e mostra o aviso de sucesso ou o erro da API. */
  run: (action: () => Promise<unknown>, done: string) => Promise<boolean>
  busy: boolean
}

export function PlanningPage() {
  useDocumentTitle('Planejamento')
  const gateway = useExpensesGateway()
  const [month] = useReferenceMonth()
  const [notice, setNotice] = useState<{ tone: 'success' | 'error'; text: string }>()
  const [busy, setBusy] = useState(false)

  const resource = useApiResource<PlanningData>(`planning:${month}`, async () => {
    const [plan, budget, incomeTracking, categories] = await Promise.all([
      gateway.monthlyPlan(month),
      gateway.budget(month),
      gateway.incomeTrackingEnabled(),
      gateway.listCategories(),
    ])
    const incomes = incomeTracking ? await gateway.listIncomes(month) : []
    return { plan, budget, incomeTracking, incomes, categories }
  })

  const actions: PlanningActions = {
    busy,
    run: async (action, done) => {
      setBusy(true)
      setNotice(undefined)
      try {
        await action()
        setNotice({ tone: 'success', text: done })
        resource.reload()
        return true
      } catch (error) {
        setNotice({ tone: 'error', text: toFailure(error).message })
        return false
      } finally {
        setBusy(false)
      }
    },
  }

  const data = resource.data
  let content: ReactNode
  if (resource.failure) {
    content = (
      <Card>
        <ErrorMessage failure={resource.failure} onRetry={resource.reload} />
      </Card>
    )
  } else if (!data) {
    content = <p className="text-sm text-muted-foreground">Carregando planejamento…</p>
  } else {
    content = (
      <div className="grid gap-6 desk:grid-cols-2" aria-busy={resource.loading || undefined}>
        <BudgetCard key={`budget:${month}:${data.budget?.amountCents ?? ''}`} month={month} budget={data.budget} actions={actions} />
        <PlanCard key={`plan:${month}:${JSON.stringify(data.plan)}`} month={month} plan={data.plan} actions={actions} />
        <IncomeCard month={month} tracking={data.incomeTracking} incomes={data.incomes} actions={actions} />
        <CategoryGroupsCard categories={data.categories} actions={actions} />
      </div>
    )
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Planejamento"
        eyebrow={formatReferenceMonth(month)}
        description="Orçamento, renda, método 50/30/20 e receitas do mês. Os valores calculados vêm da API."
      />
      {notice && (
        <Alert tone={notice.tone} role={notice.tone === 'error' ? 'alert' : 'status'}>
          {notice.text}
        </Alert>
      )}
      {content}
    </div>
  )
}
