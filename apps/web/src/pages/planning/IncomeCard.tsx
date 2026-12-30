import type { Category, Income, IncomeRequest } from '@spendly/api-client'
import { Pencil, Trash2 } from 'lucide-react'
import { useState } from 'react'
import { Button, Card, DetailsModal } from '../../components/app'
import { toIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { IncomeForm } from '../incomes/IncomeForm'
import type { PlanningActions } from './PlanningPage'

const dateFormat = new Intl.DateTimeFormat('pt-BR', { dateStyle: 'short' })

type IncomeCardProps = { month: string; incomes: Income[]; categories: Category[]; actions: PlanningActions }

export function IncomeCard({ month, incomes, categories, actions }: IncomeCardProps) {
  const gateway = useExpensesGateway()
  const [editing, setEditing] = useState<Income>()

  async function save(income: Income, request: IncomeRequest) {
    await gateway.updateIncome(income.id, { ...request, referenceMonth: month })
    setEditing(undefined)
    await actions.run(async () => undefined, 'Receita salva.')
  }

  return (
    <Card heading="Receitas" className="desk:col-span-2">
      <div className="flex flex-col gap-4">
        {incomes.length === 0 ? (
          <p className="text-sm text-muted-foreground">Nenhuma receita neste mês. Use o botão + para lançar uma.</p>
        ) : (
          <ul className="flex flex-col divide-y divide-border/70">
            {incomes.map((income) => (
              <li key={income.id} className="flex items-center justify-between gap-3 py-2 text-sm">
                <span className="flex flex-col">
                  <span className="font-medium">{income.description}</span>
                  <span className="text-muted-foreground">{dateFormat.format(income.date)}</span>
                </span>
                <span className="flex items-center gap-1">
                  <span className="mr-2 font-medium">{formatBrl(income.amountCents)}</span>
                  <Button
                    variant="ghost"
                    size="sm"
                    aria-label={`Editar ${income.description}`}
                    disabled={actions.busy}
                    onClick={() => setEditing(income)}
                  >
                    <Pencil aria-hidden="true" />
                  </Button>
                  <Button
                    variant="ghost"
                    size="sm"
                    aria-label={`Excluir ${income.description}`}
                    disabled={actions.busy}
                    onClick={() => actions.run(() => gateway.deleteIncome(income.id), 'Receita excluída.')}
                  >
                    <Trash2 aria-hidden="true" />
                  </Button>
                </span>
              </li>
            ))}
          </ul>
        )}
        {editing && (
          <DetailsModal title="Editar receita" subtitle={editing.description} wide onClose={() => setEditing(undefined)}>
            <IncomeForm
              key={editing.id}
              categories={categories}
              income={editing}
              defaultDate={toIsoDate(editing.date)}
              onSubmit={async (request) => {
                await save(editing, request)
              }}
              onCancel={() => setEditing(undefined)}
            />
          </DetailsModal>
        )}
      </div>
    </Card>
  )
}
