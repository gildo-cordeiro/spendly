import type { Category, CategoryRequest } from '@spendly/api-client'
import { Check } from 'lucide-react'
import { type FormEvent, type ReactNode, useEffect, useId, useRef, useState } from 'react'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { Alert, Button, MoneyInput, TextInput } from '../../components/app'
import { useModalBusy } from '../../components/app/modalBusy'
import { cn } from '../../lib/utils'
import { CategoryBadge } from './CategoryBadge'
import {
  type BudgetGroup,
  budgetGroupLabels,
  budgetGroups,
  categoryColorOptions,
  categoryIcon,
  categoryIconNames,
  defaultCategoryIcon,
} from './categoryAppearance'

const maxName = 50

const fieldNames = ['name', 'color', 'icon', 'budgetGroup', 'kind', 'monthlyLimitCents'] as const
type FieldName = (typeof fieldNames)[number]
type FieldErrors = Partial<Record<FieldName, string>>

type CategoryKind = Category['kind']

const kindLabels: Record<CategoryKind, string> = { EXPENSE: 'Despesa', INCOME: 'Receita' }

type CategoryFormProps = {
  category?: Category
  onSubmit: (request: CategoryRequest) => Promise<void>
  onCancel: () => void
}

const focusRing = 'peer-focus-visible:ring-2 peer-focus-visible:ring-ring peer-focus-visible:ring-offset-2 peer-focus-visible:ring-offset-background'

export function CategoryForm({ category, onSubmit, onCancel }: CategoryFormProps) {
  const [name, setName] = useState(category?.name ?? '')
  const [kind, setKind] = useState<CategoryKind>(category?.kind ?? 'EXPENSE')
  const [budgetGroup, setBudgetGroup] = useState<BudgetGroup>(category?.budgetGroup ?? 'NEEDS')
  const [limitCents, setLimitCents] = useState<number | null>(category?.monthlyLimitCents ?? null)
  const [color, setColor] = useState<string>(category?.color ?? categoryColorOptions[0].value)
  const [icon, setIcon] = useState(category?.icon ?? defaultCategoryIcon)
  const [errors, setErrors] = useState<FieldErrors>({})
  const [formError, setFormError] = useState<string>()
  const [submitting, setSubmitting] = useState(false)
  useModalBusy(submitting)
  const titleRef = useRef<HTMLHeadingElement>(null)

  useEffect(() => {
    titleRef.current?.focus()
    titleRef.current?.scrollIntoView?.({ block: 'center' })
  }, [])

  const colorOptions = categoryColorOptions.some((option) => option.value === color.toUpperCase())
    ? categoryColorOptions
    : [...categoryColorOptions, { value: color, label: 'Cor atual' }]
  const iconNames = categoryIconNames.includes(icon) ? categoryIconNames : [...categoryIconNames, icon]

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const trimmed = name.trim()
    const found: FieldErrors = {}
    if (trimmed === '') found.name = 'Informe o nome.'
    else if (trimmed.length > maxName) found.name = `Use até ${maxName} caracteres.`
    setErrors(found)
    setFormError(undefined)
    if (Object.keys(found).length > 0) return

    setSubmitting(true)
    try {
      await onSubmit(
        kind === 'INCOME'
          ? { name: trimmed, color, icon, kind }
          : {
              name: trimmed,
              color,
              icon,
              kind,
              budgetGroup,
              ...limitField(limitCents, category?.monthlyLimitCents),
            },
      )
    } catch (error) {
      setSubmitting(false)
      if (error instanceof ApiError && error.failure.kind === 'request' && error.failure.code === 'CATEGORY_NAME_TAKEN') {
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

  const title = category ? 'Editar categoria' : 'Nova categoria'
  return (
    <form className="flex flex-col gap-6" onSubmit={handleSubmit} aria-label={title} noValidate>
      <h2 ref={titleRef} className="sr-only" tabIndex={-1}>
        {title}
      </h2>
      {formError && (
        <Alert tone="error" role="alert">
          {formError}
        </Alert>
      )}

      <div className="flex items-center gap-4 rounded-2xl bg-secondary/60 p-4" aria-hidden="true">
        <CategoryBadge icon={icon} color={color} size="lg" />
        <div className="flex min-w-0 flex-col">
          <span className="truncate text-base font-semibold">{name.trim() || 'Nome da categoria'}</span>
          <span className="text-sm text-muted-foreground">{kind === 'INCOME' ? 'Receita' : budgetGroupLabels[budgetGroup]}</span>
        </div>
      </div>

      <TextInput
        label="Nome"
        placeholder="Ex.: Mercado"
        value={name}
        maxLength={maxName}
        onChange={(event) => setName(event.target.value)}
        error={errors.name}
      />

      {!category && (
        <ChoiceFieldset legend="Tipo" error={errors.kind}>
          <div className="flex flex-wrap gap-2">
            {(['EXPENSE', 'INCOME'] as const).map((option) => (
              <label key={option} className="relative">
                <input
                  type="radio"
                  name="kind"
                  className="peer sr-only"
                  value={option}
                  checked={kind === option}
                  onChange={() => setKind(option)}
                />
                <span
                  className={cn(
                    'inline-flex h-11 cursor-pointer items-center gap-2 rounded-full border border-border bg-card px-4 text-sm transition-all duration-200',
                    'hover:border-lilac peer-checked:border-primary peer-checked:bg-primary peer-checked:font-semibold peer-checked:text-primary-foreground',
                    focusRing,
                  )}
                >
                  {kind === option && <Check className="size-4" aria-hidden="true" />}
                  {kindLabels[option]}
                </span>
              </label>
            ))}
          </div>
        </ChoiceFieldset>
      )}

      {kind === 'EXPENSE' && (
        <ChoiceFieldset legend="Grupo no 50/30/20" error={errors.budgetGroup}>
          <div className="flex flex-wrap gap-2">
            {budgetGroups.map((group) => (
              <label key={group} className="relative">
                <input
                  type="radio"
                  name="budgetGroup"
                  className="peer sr-only"
                  value={group}
                  checked={budgetGroup === group}
                  onChange={() => setBudgetGroup(group)}
                />
                <span
                  className={cn(
                    'inline-flex h-11 cursor-pointer items-center gap-2 rounded-full border border-border bg-card px-4 text-sm transition-all duration-200',
                    'hover:border-lilac peer-checked:border-primary peer-checked:bg-primary peer-checked:font-semibold peer-checked:text-primary-foreground',
                    focusRing,
                  )}
                >
                  {budgetGroup === group && <Check className="size-4" aria-hidden="true" />}
                  {budgetGroupLabels[group]}
                </span>
              </label>
            ))}
          </div>
        </ChoiceFieldset>
      )}

      {kind === 'EXPENSE' && (
        <MoneyInput
          label="Limite mensal (opcional)"
          valueCents={limitCents}
          onChange={setLimitCents}
          error={errors.monthlyLimitCents}
          hint="Avisamos no celular quando o gasto chegar a 80% e ao estourar."
        />
      )}

      <ChoiceFieldset legend="Cor" error={errors.color}>
        <div className="flex flex-wrap gap-2.5">
          {colorOptions.map((option) => (
            <label key={option.value} className="relative" title={option.label}>
              <input
                type="radio"
                name="color"
                className="peer sr-only"
                value={option.value}
                checked={color.toUpperCase() === option.value.toUpperCase()}
                onChange={() => setColor(option.value)}
              />
              <span className="sr-only">{option.label}</span>
              <span
                className={cn(
                  'grid size-10 cursor-pointer place-items-center rounded-full text-primary-foreground ring-offset-2 ring-offset-card transition-all duration-200',
                  'hover:scale-105 peer-checked:ring-2 peer-checked:ring-foreground',
                  focusRing,
                )}
                style={{ backgroundColor: option.value }}
                aria-hidden="true"
              >
                {color.toUpperCase() === option.value.toUpperCase() && <Check className="size-4" />}
              </span>
            </label>
          ))}
        </div>
      </ChoiceFieldset>

      <ChoiceFieldset legend="Ícone" error={errors.icon}>
        <div className="grid grid-cols-[repeat(auto-fill,minmax(2.75rem,1fr))] gap-2">
          {iconNames.map((iconName) => {
            const { icon: Icon, label } = categoryIcon(iconName)
            return (
              <label key={iconName} className="relative" title={label}>
                <input
                  type="radio"
                  name="icon"
                  className="peer sr-only"
                  value={iconName}
                  checked={icon === iconName}
                  onChange={() => setIcon(iconName)}
                />
                <span className="sr-only">{label}</span>
                <span
                  className={cn(
                    'grid size-11 cursor-pointer place-items-center rounded-xl border border-border bg-card text-muted-foreground transition-all duration-200',
                    'hover:border-lilac hover:text-foreground peer-checked:border-primary peer-checked:bg-secondary peer-checked:text-primary',
                    focusRing,
                  )}
                  aria-hidden="true"
                >
                  <Icon className="size-5" />
                </span>
              </label>
            )
          })}
        </div>
      </ChoiceFieldset>

      <div className="form-actions">
        <Button variant="secondary" onClick={onCancel} disabled={submitting}>
          Cancelar
        </Button>
        <Button type="submit" loading={submitting}>
          {submitting ? 'Salvando' : 'Salvar categoria'}
        </Button>
      </div>
    </form>
  )
}

function ChoiceFieldset({ legend, error, children }: { legend: string; error?: string; children: ReactNode }) {
  const errorId = useId()
  return (
    <fieldset className="flex flex-col gap-2.5" aria-describedby={error ? errorId : undefined}>
      <legend className="mb-2.5 text-sm font-medium text-foreground">{legend}</legend>
      {children}
      {error && (
        <span id={errorId} className="text-xs font-medium text-destructive-text">
          {error}
        </span>
      )}
    </fieldset>
  )
}

function isFieldName(field: string): field is FieldName {
  return fieldNames.some((candidate) => candidate === field)
}

/** Na edição, ausente mantém o limite atual; 0 é o que a API pede para removê-lo. */
function limitField(limitCents: number | null, current: number | undefined) {
  if (limitCents !== null && limitCents > 0) return { monthlyLimitCents: limitCents }
  return current === undefined ? {} : { monthlyLimitCents: 0 }
}
