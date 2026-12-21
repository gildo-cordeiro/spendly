import type { Category, Income, IncomeRequest } from '@spendly/api-client'
import { Pencil, Trash2 } from 'lucide-react'
import { useState } from 'react'
import { Button, Card } from '../../components/ui'
import { formatBrl } from '../../lib/money'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { IncomeForm } from '../incomes/IncomeForm'
import type { PlanningActions } from './PlanningPage'

const dateFormat = new Intl.DateTimeFormat('pt-BR', { dateStyle: 'short' })

type IncomeCardProps = { month: string; incomes: Income[]; categories: Category[]; actions: PlanningActions }

function isoDate(date: Date): string {
  const pad = (value: number) => String(value).padStart(2, '0')
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`
}

export function IncomeCard({ month, incomes, categories, actions }: IncomeCardProps) {
  const gateway = useExpensesGateway()
  const [editing, setEditing] = useState<Income>()

  async function save(income: Income, request: IncomeRequest) {
    const saved = await actions.run(() => gateway.updateIncome(income.id, { ...request, referenceMonth: month }), 'Receita salva.')
    if (saved) setEditing(undefined)
  }

  return (
    <Card heading="Receitas">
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
          <div className="rounded-xl border border-border/70 p-4">
            <IncomeForm
              key={editing.id}
              categories={categories}
              income={editing}
              defaultDate={isoDate(editing.date)}
              onSubmit={async (request) => {
                await save(editing, request)
              }}
              onCancel={() => setEditing(undefined)}
            />
          </div>
        )}
      </div>
    </Card>
  )
}
