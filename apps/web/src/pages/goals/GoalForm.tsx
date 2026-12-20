import { useState } from 'react'
import { Button, MoneyInput, TextInput } from '../../components/ui'
import { fromIsoDate, toIsoDate } from '../../lib/dates'

export type GoalFormValues = { name: string; targetCents: number; deadline: Date | null }

type GoalFormProps = {
  initial?: { name: string; targetCents: number; deadline?: Date | null }
  busy: boolean
  onSave: (values: GoalFormValues) => void
  onCancel: () => void
}

export function GoalForm({ initial, busy, onSave, onCancel }: GoalFormProps) {
  const [name, setName] = useState(initial?.name ?? '')
  const [cents, setCents] = useState<number | null>(initial?.targetCents ?? null)
  const [deadline, setDeadline] = useState(initial?.deadline ? toIsoDate(initial.deadline) : '')
  const parsedDeadline = deadline === '' ? null : fromIsoDate(deadline)
  const valid = name.trim() !== '' && cents !== null && cents > 0 && (deadline === '' || parsedDeadline !== null)
  return (
    <form
      className="flex flex-col gap-4 rounded-xl border border-border/70 p-4"
      aria-label={initial ? 'Editar meta' : 'Nova meta'}
      onSubmit={(event) => {
        event.preventDefault()
        if (valid && cents !== null) onSave({ name: name.trim(), targetCents: cents, deadline: parsedDeadline })
      }}
    >
      <TextInput label="Nome da meta" value={name} maxLength={80} onChange={(event) => setName(event.target.value)} />
      <MoneyInput label="Valor da meta" valueCents={cents} onChange={setCents} />
      <TextInput label="Prazo (opcional)" type="date" value={deadline} onChange={(event) => setDeadline(event.target.value)} />
      <div className="flex gap-3">
        <Button type="submit" disabled={!valid || busy}>
          Salvar meta
        </Button>
        <Button variant="secondary" onClick={onCancel}>
          Cancelar
        </Button>
      </div>
    </form>
  )
}
