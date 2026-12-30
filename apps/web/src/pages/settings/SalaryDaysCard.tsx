import type { SalaryDays } from '@spendly/api-client'
import { X } from 'lucide-react'
import { useState } from 'react'
import { Alert, Button, Card, DetailsModal, TextInput } from '../../components/app'
import { formatBrl } from '../../lib/money'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { ErrorMessage } from '../ErrorMessage'

const MAX_DAYS = 4

function dayLabel(day: number) {
  return `Dia ${day}`
}

export function SalaryDaysCard() {
  const gateway = useExpensesGateway()
  const resource = useApiResource<SalaryDays>('settings:salary-days', () => gateway.salaryDays())
  const [editing, setEditing] = useState(false)
  const [error, setError] = useState<string>()
  const [saving, setSaving] = useState(false)

  async function save(days: number[]) {
    await gateway.setSalaryDays(days)
    resource.reload()
  }

  async function addSuggestedDay(day: number) {
    if (!resource.data) return
    setError(undefined)
    setSaving(true)
    try {
      await save([...resource.data.days, day].slice(0, MAX_DAYS).sort((a, b) => a - b))
    } catch (failure) {
      setError(toFailure(failure).message)
    } finally {
      setSaving(false)
    }
  }

  return (
    <Card heading="Dias de salário">
      {resource.failure ? (
        <ErrorMessage failure={resource.failure} onRetry={resource.reload} />
      ) : !resource.data ? (
        <p role="status" className="text-sm text-muted-foreground">Carregando dias de salário…</p>
      ) : (
        <div className="flex flex-col gap-4">
          <p className="text-sm text-muted-foreground">
            Usados no Saldo livre, que vale até o dia anterior ao próximo salário que ainda não caiu. Em meses curtos, o
            dia 30 vale o último dia do mês.
          </p>
          {error && <Alert tone="error" role="alert">{error}</Alert>}
          <div className="flex flex-wrap items-center justify-between gap-3">
            <ul className="flex flex-wrap gap-2" aria-label="Dias de salário">
              {resource.data.days.map((day) => (
                <li key={day} className="rounded-full bg-secondary px-3 py-1 text-sm font-semibold text-primary">
                  {dayLabel(day)}
                </li>
              ))}
            </ul>
            <Button variant="secondary" aria-haspopup="dialog" onClick={() => setEditing(true)}>
              Editar dias
            </Button>
          </div>
          {resource.data.suggestions.length > 0 && (
            <section className="flex flex-col gap-2 rounded-2xl bg-secondary/60 p-4">
              <h3 className="text-sm font-bold">Achamos nas suas receitas fixas</h3>
              <ul className="flex flex-col gap-2">
                {resource.data.suggestions.map((suggestion) => (
                  <li key={`${suggestion.description}-${suggestion.day}`} className="flex items-center justify-between gap-3 text-sm">
                    <span>
                      {suggestion.description} · {formatBrl(suggestion.amountCents)} · dia {suggestion.day}
                    </span>
                    {suggestion.used ? (
                      <span className="font-semibold text-success-text">Já usado</span>
                    ) : (
                      <Button
                        variant="secondary"
                        aria-label={`Usar o dia ${suggestion.day} de ${suggestion.description}`}
                        disabled={saving || resource.data!.days.length >= MAX_DAYS}
                        onClick={() => addSuggestedDay(suggestion.day)}
                      >
                        Usar também
                      </Button>
                    )}
                  </li>
                ))}
              </ul>
              <p className="text-xs text-muted-foreground">
                Só entra como dia de salário o que você marcar.
              </p>
            </section>
          )}
          {editing && <EditModal days={resource.data.days} save={save} onClose={() => setEditing(false)} />}
        </div>
      )}
    </Card>
  )
}

type EditModalProps = {
  days: number[]
  save: (days: number[]) => Promise<void>
  onClose: () => void
}

function EditModal({ days: initial, save, onClose }: EditModalProps) {
  const [days, setDays] = useState(initial)
  const [draft, setDraft] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string>()

  const draftDay = Number(draft)
  const draftValid = Number.isInteger(draftDay) && draftDay >= 1 && draftDay <= 31

  function add() {
    if (!draftValid || days.includes(draftDay) || days.length >= MAX_DAYS) return
    setDays([...days, draftDay].sort((a, b) => a - b))
    setDraft('')
  }

  async function submit() {
    setBusy(true)
    setError(undefined)
    try {
      await save(days)
      onClose()
    } catch (failure) {
      setError(toFailure(failure).message)
      setBusy(false)
    }
  }

  return (
    <DetailsModal title="Dias de salário" busy={busy} onClose={onClose}>
      <div className="flex flex-col gap-4">
        {error && <Alert tone="error" role="alert">{error}</Alert>}
        <ul className="flex flex-wrap gap-2" aria-label="Dias escolhidos">
          {days.map((day) => (
            <li key={day} className="flex items-center gap-1 rounded-full bg-secondary py-1 pr-1 pl-3 text-sm font-semibold text-primary">
              {dayLabel(day)}
              <button
                type="button"
                className="rounded-full p-1 hover:bg-primary/10 disabled:opacity-50"
                aria-label={`Remover o dia ${day}`}
                disabled={busy || days.length === 1}
                onClick={() => setDays(days.filter((item) => item !== day))}
              >
                <X className="size-4" aria-hidden="true" />
              </button>
            </li>
          ))}
        </ul>
        <form
          className="flex items-end gap-2"
          onSubmit={(event) => {
            event.preventDefault()
            add()
          }}
        >
          <TextInput
            label="Adicionar dia (1 a 31)"
            hint="Até 4 dias"
            type="number"
            inputMode="numeric"
            min={1}
            max={31}
            value={draft}
            disabled={busy || days.length >= MAX_DAYS}
            onChange={(event) => setDraft(event.target.value)}
          />
          <Button type="submit" variant="secondary" disabled={busy || !draftValid || days.includes(draftDay) || days.length >= MAX_DAYS}>
            Adicionar
          </Button>
        </form>
        <p className="text-sm text-muted-foreground">
          Ao salvar, o Saldo livre é recalculado na hora. Nada do histórico muda.
        </p>
        <div className="form-actions">
          <Button variant="secondary" disabled={busy} onClick={onClose}>
            Cancelar
          </Button>
          <Button disabled={busy} onClick={submit}>
            Salvar
          </Button>
        </div>
      </div>
    </DetailsModal>
  )
}
