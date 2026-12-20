import type { Income } from '@spendly/api-client'
import { Pencil, Plus, Trash2 } from 'lucide-react'
import { useState } from 'react'
import { Button, Card, MoneyInput, TextInput } from '../../components/ui'
import { formatBrl } from '../../lib/money'
import { useExpensesGateway } from '../expenses/expensesGateway'
import type { PlanningActions } from './PlanningPage'

const dateFormat = new Intl.DateTimeFormat('pt-BR', { dateStyle: 'short' })

type IncomeCardProps = { month: string; tracking: boolean; incomes: Income[]; actions: PlanningActions }

type Editing = { id?: string; description: string; cents: number | null; date: Date }

function defaultDate(month: string): Date {
  const [year, monthNumber] = month.split('-').map(Number)
  const today = new Date()
  return today.getFullYear() === year && today.getMonth() + 1 === monthNumber ? today : new Date(year, monthNumber - 1, 1)
}

export function IncomeCard({ month, tracking, incomes, actions }: IncomeCardProps) {
  const gateway = useExpensesGateway()
  const [editing, setEditing] = useState<Editing>()

  async function save(form: Editing) {
    if (form.cents === null) return
    const request = { description: form.description.trim(), amountCents: form.cents, date: form.date, referenceMonth: month }
    const saved = await actions.run(
      () => (form.id ? gateway.updateIncome(form.id, request) : gateway.createIncome(request)),
      'Receita salva.',
    )
    if (saved) setEditing(undefined)
  }

  return (
    <Card heading="Receitas">
      <div className="flex flex-col gap-4">
        <label className="flex cursor-pointer items-start gap-3 text-sm">
          <input
            type="checkbox"
            className="mt-0.5 size-4 accent-primary"
            checked={tracking}
            disabled={actions.busy}
            onChange={(event) =>
              actions.run(
                () => gateway.setIncomeTracking(event.target.checked),
                event.target.checked ? 'Controle de receitas ligado.' : 'Controle de receitas desligado.',
              )
            }
          />
          <span>
            <span className="font-medium">Controlar receitas</span>
            <span className="block text-muted-foreground">Mostra as receitas do mês no dashboard.</span>
          </span>
        </label>
        {tracking && (
          <>
            {incomes.length === 0 ? (
              <p className="text-sm text-muted-foreground">Nenhuma receita neste mês.</p>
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
                        onClick={() => setEditing({ id: income.id, description: income.description, cents: income.amountCents, date: income.date })}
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
            {editing ? (
              <IncomeForm key={editing.id ?? 'new'} initial={editing} busy={actions.busy} onSave={save} onCancel={() => setEditing(undefined)} />
            ) : (
              <div>
                <Button variant="secondary" icon={<Plus aria-hidden="true" />} onClick={() => setEditing({ description: '', cents: null, date: defaultDate(month) })}>
                  Nova receita
                </Button>
              </div>
            )}
          </>
        )}
      </div>
    </Card>
  )
}

type IncomeFormProps = { initial: Editing; busy: boolean; onSave: (form: Editing) => void; onCancel: () => void }

function IncomeForm({ initial, busy, onSave, onCancel }: IncomeFormProps) {
  const [description, setDescription] = useState(initial.description)
  const [cents, setCents] = useState(initial.cents)
  const valid = description.trim() !== '' && cents !== null && cents > 0
  return (
    <form
      className="flex flex-col gap-4 rounded-xl border border-border/70 p-4"
      aria-label={initial.id ? 'Editar receita' : 'Nova receita'}
      onSubmit={(event) => {
        event.preventDefault()
        if (valid) onSave({ ...initial, description, cents })
      }}
    >
      <TextInput label="Descrição" value={description} maxLength={120} onChange={(event) => setDescription(event.target.value)} />
      <MoneyInput label="Valor" valueCents={cents} onChange={setCents} />
      <p className="text-xs text-muted-foreground">Entrou em {dateFormat.format(initial.date)}.</p>
      <div className="flex gap-3">
        <Button type="submit" disabled={!valid || busy}>
          Salvar receita
        </Button>
        <Button variant="secondary" onClick={onCancel}>
          Cancelar
        </Button>
      </div>
    </form>
  )
}
