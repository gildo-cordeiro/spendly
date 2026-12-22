import { useState } from 'react'
import { Alert, Button, MoneyInput, TextInput } from '../../components/ui'
import { fromIsoDate, toIsoDate } from '../../lib/dates'

export type GoalFormValues = { name: string; targetCents: number; deadline: Date | null }

type GoalFormProps = {
  initial?: { name: string; targetCents: number; deadline?: Date | null }
  busy: boolean
  error?: string
  onSave: (values: GoalFormValues) => void
  onCancel: () => void
}

export function GoalForm({ initial, busy, error, onSave, onCancel }: GoalFormProps) {
  const [name, setName] = useState(initial?.name ?? '')
  const [cents, setCents] = useState<number | null>(initial?.targetCents ?? null)
  const [deadline, setDeadline] = useState(initial?.deadline ? toIsoDate(initial.deadline) : '')
  const parsedDeadline = deadline === '' ? null : fromIsoDate(deadline)
  const valid = name.trim() !== '' && cents !== null && cents > 0 && (deadline === '' || parsedDeadline !== null)
  return (
    <form
      className="flex flex-col gap-4"
      aria-label={initial ? 'Editar meta' : 'Nova meta'}
      onSubmit={(event) => {
        event.preventDefault()
        if (valid && cents !== null) onSave({ name: name.trim(), targetCents: cents, deadline: parsedDeadline })
      }}
    >
      {error && <Alert tone="error" role="alert">{error}</Alert>}
      <TextInput label="Nome da meta" value={name} maxLength={80} onChange={(event) => setName(event.target.value)} />
      <MoneyInput label="Valor da meta" valueCents={cents} onChange={setCents} />
      <TextInput label="Prazo (opcional)" type="date" value={deadline} onChange={(event) => setDeadline(event.target.value)} />
      <div className="form-actions">
        <Button variant="secondary" onClick={onCancel}>
          Cancelar
        </Button>
        <Button type="submit" disabled={!valid || busy}>
          Salvar meta
        </Button>
      </div>
    </form>
  )
}
