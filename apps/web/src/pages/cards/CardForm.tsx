import type { Card, CardRequest } from '@spendly/api-client'
import { type FormEvent, useEffect, useRef, useState } from 'react'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { Alert, Button, Select, TextInput } from '../../components/ui'
import { categoryColorOptions } from '../categories/categoryAppearance'
import { cardBrandOptions, isCardBrand } from './cardLabels'

const maxName = 50

const fieldNames = ['name', 'brand', 'lastDigits', 'color', 'closingDay', 'dueDay'] as const
type FieldName = (typeof fieldNames)[number]
type FieldErrors = Partial<Record<FieldName, string>>

type CardFormProps = {
  card?: Card
  onSubmit: (request: CardRequest) => Promise<void>
  onCancel: () => void
}

function validDay(value: string) {
  const day = Number(value)
  return Number.isInteger(day) && day >= 1 && day <= 31
}

export function CardForm({ card, onSubmit, onCancel }: CardFormProps) {
  const [name, setName] = useState(card?.name ?? '')
  const [brand, setBrand] = useState<string>(card?.brand ?? '')
  const [lastDigits, setLastDigits] = useState(card?.lastDigits ?? '')
  const [color, setColor] = useState(card?.color ?? categoryColorOptions[0].value)
  const [closingDay, setClosingDay] = useState(card ? String(card.closingDay) : '')
  const [dueDay, setDueDay] = useState(card ? String(card.dueDay) : '')
  const [errors, setErrors] = useState<FieldErrors>({})
  const [formError, setFormError] = useState<string>()
  const [submitting, setSubmitting] = useState(false)
  const titleRef = useRef<HTMLHeadingElement>(null)

  useEffect(() => {
    titleRef.current?.focus()
    titleRef.current?.scrollIntoView?.({ block: 'center' })
  }, [])

  const colorOptions = categoryColorOptions.some((option) => option.value === color.toUpperCase())
    ? [...categoryColorOptions]
    : [...categoryColorOptions, { value: color, label: 'Cor atual' }]

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const trimmed = name.trim()
    const found: FieldErrors = {}
    if (trimmed === '') found.name = 'Informe o apelido.'
    else if (trimmed.length > maxName) found.name = `Use até ${maxName} caracteres.`
    if (!isCardBrand(brand)) found.brand = 'Escolha a bandeira.'
    if (lastDigits !== '' && !/^\d{4}$/.test(lastDigits)) found.lastDigits = 'Use os 4 últimos dígitos.'
    if (!validDay(closingDay)) found.closingDay = 'Use um dia de 1 a 31.'
    if (!validDay(dueDay)) found.dueDay = 'Use um dia de 1 a 31.'
    setErrors(found)
    setFormError(undefined)
    if (Object.keys(found).length > 0 || !isCardBrand(brand)) return

    setSubmitting(true)
    try {
      await onSubmit({
        name: trimmed,
        brand,
        lastDigits: lastDigits === '' ? undefined : lastDigits,
        color,
        closingDay: Number(closingDay),
        dueDay: Number(dueDay),
      })
    } catch (error) {
      setSubmitting(false)
      if (error instanceof ApiError && error.failure.kind === 'request' && error.failure.code === 'CARD_NAME_TAKEN') {
        setErrors({ name: error.message })
      } else if (error instanceof ApiError && error.failure.kind === 'validation') {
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

  const title = card ? 'Editar cartão' : 'Novo cartão'
  return (
    <form className="flex flex-col gap-5" onSubmit={handleSubmit} aria-label={title} noValidate>
      <h2 ref={titleRef} className="text-lg font-semibold tracking-tight outline-none" tabIndex={-1}>
        {title}
      </h2>
      {formError && (
        <Alert tone="error" role="alert">
          {formError}
        </Alert>
      )}
      {card && (
        <Alert>Mudar fechamento ou vencimento vale para as próximas compras; as parcelas já geradas não mudam.</Alert>
      )}
      <div className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,240px),1fr))] gap-4">
        <TextInput
          label="Apelido"
          placeholder="Ex.: Nubank"
          value={name}
          maxLength={maxName}
          onChange={(event) => setName(event.target.value)}
          error={errors.name}
        />
        <Select
          label="Bandeira"
          placeholder="Selecione"
          options={cardBrandOptions}
          value={brand}
          onChange={(event) => setBrand(event.target.value)}
          error={errors.brand}
        />
        <TextInput
          label="Final do cartão (opcional)"
          inputMode="numeric"
          maxLength={4}
          placeholder="1234"
          value={lastDigits}
          onChange={(event) => setLastDigits(event.target.value)}
          error={errors.lastDigits}
          hint="Só os 4 últimos dígitos, nunca o número completo."
        />
        <Select
          label="Cor"
          options={colorOptions}
          value={color}
          onChange={(event) => setColor(event.target.value)}
          error={errors.color}
        />
        <TextInput
          label="Dia de fechamento"
          type="number"
          inputMode="numeric"
          min={1}
          max={31}
          value={closingDay}
          onChange={(event) => setClosingDay(event.target.value)}
          error={errors.closingDay}
          hint="Compras a partir desse dia entram na fatura seguinte."
        />
        <TextInput
          label="Dia de vencimento"
          type="number"
          inputMode="numeric"
          min={1}
          max={31}
          value={dueDay}
          onChange={(event) => setDueDay(event.target.value)}
          error={errors.dueDay}
        />
      </div>
      <div className="flex flex-wrap justify-end gap-3 border-t border-border/70 pt-5">
        <Button variant="secondary" onClick={onCancel} disabled={submitting}>
          Cancelar
        </Button>
        <Button type="submit" loading={submitting}>
          {submitting ? 'Salvando' : 'Salvar cartão'}
        </Button>
      </div>
    </form>
  )
}

function isFieldName(field: string): field is FieldName {
  return fieldNames.some((name) => name === field)
}
