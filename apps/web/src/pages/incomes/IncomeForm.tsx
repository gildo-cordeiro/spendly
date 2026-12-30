import type { Category, Income, IncomeRequest } from '@spendly/api-client'
import { type FormEvent, useEffect, useRef, useState } from 'react'
import { type RecurringChoice, RecurringScopeDialog } from '../recurring/RecurringScopeDialog'
import { RecurringUntilInput } from '../recurring/RecurringUntilInput'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { Alert, Button, MoneyInput, Select, Switch, TextInput } from '../../components/app'
import { useModalBusy } from '../../components/app/modalBusy'
import { fromIsoDate, toIsoDate } from '../../lib/dates'

const maxDescription = 120
const maxAmountCents = 100_000_000_000

type IncomeFormProps = {
  categories: Category[]
  income?: Income
  defaultDate: string
  onSubmit: (request: IncomeRequest) => Promise<void>
  onCancel: () => void
}

const fieldNames = ['description', 'amountCents', 'categoryId', 'date', 'recurringUntil'] as const
type FieldName = (typeof fieldNames)[number]
type FieldErrors = Partial<Record<FieldName, string>>

export function IncomeForm({ categories, income, defaultDate, onSubmit, onCancel }: IncomeFormProps) {
  const [description, setDescription] = useState(income?.description ?? '')
  const [amountCents, setAmountCents] = useState<number | null>(income?.amountCents ?? null)
  const [categoryId, setCategoryId] = useState(income?.categoryId ?? '')
  const [date, setDate] = useState(income ? toIsoDate(income.date) : defaultDate)
  const [recurring, setRecurring] = useState(income?.recurring ?? false)
  const [recurringUntil, setRecurringUntil] = useState(income?.recurringUntil ?? '')
  const [errors, setErrors] = useState<FieldErrors>({})
  const [formError, setFormError] = useState<string>()
  const [submitting, setSubmitting] = useState(false)
  useModalBusy(submitting)
  const [pending, setPending] = useState<IncomeRequest>()
  const titleRef = useRef<HTMLHeadingElement>(null)

  useEffect(() => {
    titleRef.current?.focus()
    titleRef.current?.scrollIntoView?.({ block: 'center' })
  }, [])

  const categoryOptions = categories
    .filter((category) => !category.archived || category.id === income?.categoryId)
    .map((category) => ({ value: category.id, label: category.archived ? `${category.name} (arquivada)` : category.name, color: category.color }))

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const parsedDate = fromIsoDate(date)
    const found: FieldErrors = {}
    if (description.trim() === '') found.description = 'Informe a descrição.'
    else if (description.trim().length > maxDescription) found.description = `Use até ${maxDescription} caracteres.`
    if (amountCents === null || amountCents <= 0) found.amountCents = 'Informe um valor maior que zero.'
    else if (amountCents > maxAmountCents) found.amountCents = 'Valor acima do limite permitido.'
    if (categoryId === '') found.categoryId = 'Escolha a categoria.'
    if (parsedDate === null) found.date = 'Informe uma data válida.'
    if (recurring && recurringUntil !== '' && recurringUntil < date.slice(0, 7)) {
      found.recurringUntil = 'O limite não pode ser anterior ao mês da data.'
    }
    setErrors(found)
    setFormError(undefined)
    if (Object.keys(found).length > 0 || amountCents === null || parsedDate === null) return

    const request: IncomeRequest = { description: description.trim(), amountCents, categoryId, date: parsedDate, recurring, recurringUntil: recurring && recurringUntil !== '' ? recurringUntil : undefined }
    if (income?.recurring && recurring) {
      setPending(request)
      return
    }
    await send(request)
  }

  async function choose(request: IncomeRequest, choice: RecurringChoice) {
    await send({ ...request, recurringScope: choice })
  }

  async function send(request: IncomeRequest) {
    setSubmitting(true)
    try {
      await onSubmit(request)
    } catch (error) {
      setSubmitting(false)
      setPending(undefined)
      if (error instanceof ApiError && error.failure.kind === 'validation') {
        const fromApi: FieldErrors = {}
        for (const [field, messages] of Object.entries(error.failure.fieldErrors)) {
          if (isFieldName(field) && messages?.[0]) fromApi[field] = messages[0]
        }
        setErrors(fromApi)
        setFormError(error.failure.formErrors[0] ?? (Object.keys(fromApi).length === 0 ? error.message : undefined))
      } else {
        setFormError(error instanceof ApiError ? error.message : failureMessages.server)
      }
    }
  }

  const title = income ? 'Editar receita' : 'Nova receita'
  return (
    <>
    {pending && (
      <RecurringScopeDialog
        noun="receita"
        busy={submitting}
        onChoose={(choice) => void choose(pending, choice)}
        onCancel={() => setPending(undefined)}
      />
    )}
    <form className={pending ? 'hidden' : 'flex flex-col gap-5'} onSubmit={handleSubmit} aria-label={title} noValidate>
      <h2 ref={titleRef} className="sr-only" tabIndex={-1}>
        {title}
      </h2>
      {formError && (
        <Alert tone="error" role="alert">
          {formError}
        </Alert>
      )}
      <div className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,240px),1fr))] gap-4">
        <TextInput
          label="Descrição"
          placeholder="Ex.: Salário"
          value={description}
          maxLength={maxDescription}
          onChange={(event) => setDescription(event.target.value)}
          error={errors.description}
        />
        <MoneyInput label="Valor" valueCents={amountCents} onChange={setAmountCents} error={errors.amountCents} />
        <Select
          label="Categoria"
          placeholder="Selecione"
          options={categoryOptions}
          value={categoryId}
          onChange={(event) => setCategoryId(event.target.value)}
          error={errors.categoryId}
        />
        <TextInput
          label="Data da receita"
          type="date"
          value={date}
          onChange={(event) => setDate(event.target.value)}
          error={errors.date}
        />
      </div>
      <Switch
        bordered
        label="Receita fixa"
        description="Repete todo mês, no mesmo dia."
        checked={recurring}
        onChange={setRecurring}
      />
      {recurring && <RecurringUntilInput value={recurringUntil} onChange={setRecurringUntil} error={errors.recurringUntil} disabled={submitting} />}
      <div className="form-actions">
        <Button variant="secondary" onClick={onCancel} disabled={submitting}>
          Cancelar
        </Button>
        <Button type="submit" loading={submitting}>
          {submitting ? 'Salvando' : 'Salvar receita'}
        </Button>
      </div>
    </form>
    </>
  )
}

function isFieldName(field: string): field is FieldName {
  return fieldNames.some((name) => name === field)
}
