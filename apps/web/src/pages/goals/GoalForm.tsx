import { useState } from 'react'
import { Alert, Button, MoneyInput, Select, Switch, TextInput } from '../../components/app'
import { fromIsoDate, toIsoDate } from '../../lib/dates'

export type GoalFormValues = {
  name: string
  targetCents: number | null
  deadline: Date | null
  emergencyReserve: boolean
  reserveTargetMonths: number | null
}

export const defaultReserveMonths = 6
const reserveMonthOptions = [3, 4, 5, 6, 9, 12].map((months) => ({ value: String(months), label: `${months} meses` }))

type GoalFormProps = {
  initial?: { name: string; targetCents: number; deadline?: Date | null; emergencyReserve?: boolean; reserveTargetMonths?: number | null }
  hasActiveReserve?: boolean
  busy: boolean
  error?: string
  onSave: (values: GoalFormValues) => void
  onCancel: () => void
}

export function GoalForm({ initial, hasActiveReserve = false, busy, error, onSave, onCancel }: GoalFormProps) {
  const editingReserve = initial?.emergencyReserve === true
  const [name, setName] = useState(initial?.name ?? '')
  const [cents, setCents] = useState<number | null>(initial?.targetCents ?? null)
  const [deadline, setDeadline] = useState(initial?.deadline ? toIsoDate(initial.deadline) : '')
  const [reserve, setReserve] = useState(editingReserve)
  const [months, setMonths] = useState(String(initial?.reserveTargetMonths ?? defaultReserveMonths))
  const parsedDeadline = deadline === '' ? null : fromIsoDate(deadline)
  const targetValid = reserve || (cents !== null && cents > 0)
  const valid = name.trim() !== '' && targetValid && (deadline === '' || parsedDeadline !== null)
  return (
    <form
      className="flex flex-col gap-4"
      aria-label={initial ? 'Editar meta' : 'Nova meta'}
      onSubmit={(event) => {
        event.preventDefault()
        if (!valid) return
        onSave({
          name: name.trim(),
          targetCents: cents,
          deadline: parsedDeadline,
          emergencyReserve: reserve,
          reserveTargetMonths: reserve ? Number(months) : null,
        })
      }}
    >
      {error && <Alert tone="error" role="alert">{error}</Alert>}
      <TextInput label="Nome da meta" value={name} maxLength={80} onChange={(event) => setName(event.target.value)} />
      {!initial && (
        <div className="flex flex-col gap-1">
          <Switch label="Esta é a reserva de emergência" checked={reserve} disabled={hasActiveReserve} onChange={setReserve} />
          <p className="text-sm text-muted-foreground">
            {hasActiveReserve
              ? 'Este perfil já tem uma reserva de emergência. Só pode haver uma por perfil.'
              : 'O valor da meta passa a ser meses dos seus gastos essenciais (Necessidades).'}
          </p>
        </div>
      )}
      {reserve && (
        <Select
          label="Meses de gastos essenciais"
          hint="Referência comum: de 3 a 6 meses."
          options={reserveMonthOptions}
          value={months}
          onChange={(event) => setMonths(event.target.value)}
        />
      )}
      {reserve ? (
        !initial && <MoneyInput label="Valor se ainda não houver gastos (opcional)" valueCents={cents} onChange={setCents} />
      ) : (
        <MoneyInput label="Valor da meta" valueCents={cents} onChange={setCents} />
      )}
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
