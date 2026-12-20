import type { Category, RecurringExpenseRequest } from '@spendly/api-client'
import { useState } from 'react'
import { Button, MoneyInput, Select, TextInput } from '../../components/ui'

type RecurringFormProps = {
  initial?: RecurringExpenseRequest
  categories: Category[]
  busy: boolean
  onSave: (values: RecurringExpenseRequest) => void
  onCancel: () => void
}

export function RecurringForm({ initial, categories, busy, onSave, onCancel }: RecurringFormProps) {
  const [description, setDescription] = useState(initial?.description ?? '')
  const [cents, setCents] = useState<number | null>(initial?.amountCents ?? null)
  const [categoryId, setCategoryId] = useState(initial?.categoryId ?? '')
  const [day, setDay] = useState(initial ? String(initial.dayOfMonth) : '')
  const dayOfMonth = Number(day)
  const valid =
    description.trim() !== '' &&
    cents !== null &&
    cents > 0 &&
    categoryId !== '' &&
    Number.isInteger(dayOfMonth) &&
    dayOfMonth >= 1 &&
    dayOfMonth <= 31
  return (
    <form
      className="flex flex-col gap-4 rounded-xl border border-border/70 p-4"
      aria-label={initial ? 'Editar despesa fixa' : 'Nova despesa fixa'}
      onSubmit={(event) => {
        event.preventDefault()
        if (valid && cents !== null) onSave({ description: description.trim(), amountCents: cents, categoryId, dayOfMonth })
      }}
    >
      <TextInput label="Descrição" value={description} maxLength={120} onChange={(event) => setDescription(event.target.value)} />
      <MoneyInput label="Valor mensal" valueCents={cents} onChange={setCents} />
      <Select
        label="Categoria"
        placeholder="Selecione"
        options={categories.map((category) => ({ value: category.id, label: category.name }))}
        value={categoryId}
        onChange={(event) => setCategoryId(event.target.value)}
      />
      <TextInput
        label="Dia do vencimento"
        type="number"
        min={1}
        max={31}
        hint="Em meses mais curtos vale o último dia."
        value={day}
        onChange={(event) => setDay(event.target.value)}
      />
      <div className="flex gap-3">
        <Button type="submit" disabled={!valid || busy}>
          Salvar despesa fixa
        </Button>
        <Button variant="secondary" onClick={onCancel}>
          Cancelar
        </Button>
      </div>
    </form>
  )
}
