import type { Settlement, SettlementPaymentRequest } from '@spendly/api-client'
import { type FormEvent, useState } from 'react'
import { Alert, Button, MoneyInput, Select, TextInput } from '../../components/app'
import { useModalBusy } from '../../components/app/modalBusy'
import { fromIsoDate, todayIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'

const maxAmountCents = 100_000_000_000

type Props = {
  settlement: Settlement
  month: string
  busy: boolean
  error?: string
  onSave: (request: SettlementPaymentRequest) => Promise<void>
  onCancel: () => void
}

export function SettlementPaymentForm({ settlement, month, busy, error, onSave, onCancel }: Props) {
  useModalBusy(busy)
  const [payerId, setPayerId] = useState(settlement.debtor?.id ?? settlement.people[0]?.id ?? '')
  const [amountCents, setAmountCents] = useState<number | null>(settlement.owedCents > 0 ? settlement.owedCents : null)
  const [settledOn, setSettledOn] = useState(todayIsoDate())
  const [note, setNote] = useState('')
  const [errors, setErrors] = useState<{ amountCents?: string; settledOn?: string }>({})

  const receiver = settlement.people.find((person) => person.id !== payerId)
  const options = settlement.people.map((person) => ({ value: person.id, label: person.name }))

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const date = fromIsoDate(settledOn)
    const found: typeof errors = {}
    if (amountCents === null || amountCents <= 0) found.amountCents = 'Informe um valor maior que zero.'
    else if (amountCents > maxAmountCents) found.amountCents = 'Valor acima do limite permitido.'
    if (date === null) found.settledOn = 'Informe uma data válida.'
    setErrors(found)
    if (Object.keys(found).length > 0 || amountCents === null || date === null) return
    await onSave({ payerId, amountCents, month, settledOn: date, note: note.trim() === '' ? undefined : note.trim() })
  }

  return (
    <form className="flex flex-col gap-4" onSubmit={submit} aria-label="Registrar acerto" noValidate>
      {error && (
        <Alert tone="error" role="alert">
          {error}
        </Alert>
      )}
      {settlement.owedCents > 0 && settlement.debtor && settlement.creditor && (
        <Alert>
          Sugerimos o saldo atual: {settlement.debtor.name} deve {formatBrl(settlement.owedCents)} a {settlement.creditor.name}.
        </Alert>
      )}
      <Select label="Quem pagou" options={options} value={payerId} onChange={(event) => setPayerId(event.target.value)} />
      <Select label="Quem recebeu" options={receiver ? [{ value: receiver.id, label: receiver.name }] : []} value={receiver?.id} disabled />
      <MoneyInput label="Valor" valueCents={amountCents} onChange={setAmountCents} error={errors.amountCents} />
      <TextInput
        label="Data"
        type="date"
        value={settledOn}
        onChange={(event) => setSettledOn(event.target.value)}
        error={errors.settledOn}
      />
      <TextInput label="Observação (opcional)" value={note} maxLength={200} onChange={(event) => setNote(event.target.value)} />
      <div className="form-actions">
        <Button variant="secondary" onClick={onCancel} disabled={busy}>
          Cancelar
        </Button>
        <Button type="submit" loading={busy}>
          {busy ? 'Salvando' : 'Salvar acerto'}
        </Button>
      </div>
    </form>
  )
}
