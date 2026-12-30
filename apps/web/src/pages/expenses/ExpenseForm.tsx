import type { Card, Category, Expense, ExpenseRequest } from '@spendly/api-client'
import { type FormEvent, use, useEffect, useRef, useState } from 'react'
import { Link } from 'react-router'
import { ApiError, failureMessages } from '../../api/apiFailure'
import { Alert, Button, MoneyInput, Select, Switch, TextArea, TextInput } from '../../components/app'
import { useModalBusy } from '../../components/app/modalBusy'
import { fromIsoDate, toIsoDate, todayIsoDate } from '../../lib/dates'
import { ProfileContext } from '../../profile/profileContext'
import { type RecurringChoice, RecurringScopeDialog } from '../recurring/RecurringScopeDialog'
import { RecurringUntilInput } from '../recurring/RecurringUntilInput'
import { cardLabel } from '../cards/cardLabels'
import { isPaymentMethod, paymentMethodOptions } from './expenseLabels'

const maxDescription = 120
const maxNote = 500
const maxAmountCents = 100_000_000_000
const maxInstallments = 60

const amountTypeOptions = [
  { value: 'TOTAL', label: 'Total da compra' },
  { value: 'INSTALLMENT', label: 'Valor de cada parcela' },
]

type ExpenseFormProps = {
  categories: Category[]
  cards?: Card[]
  cardsFailed?: boolean
  expense?: Expense
  defaultDate: string
  onSubmit: (request: ExpenseRequest) => Promise<void>
  onCancel: () => void
}

const fieldNames = [
  'description',
  'amountCents',
  'categoryId',
  'paymentMethod',
  'date',
  'recurringUntil',
  'installmentCount',
  'firstInstallmentNumber',
  'cardId',
  'note',
] as const

type FieldName = (typeof fieldNames)[number]
type FieldErrors = Partial<Record<FieldName, string>>

export function ExpenseForm({ categories, cards, cardsFailed = false, expense, defaultDate, onSubmit, onCancel }: ExpenseFormProps) {
  const [description, setDescription] = useState(expense?.description ?? '')
  const [amountCents, setAmountCents] = useState<number | null>(expense?.amountCents ?? null)
  const [categoryId, setCategoryId] = useState(expense?.category.id ?? '')
  const [paymentMethod, setPaymentMethod] = useState<string>(expense?.paymentMethod ?? '')
  const [date, setDate] = useState(expense ? toIsoDate(expense.date) : defaultDate)
  const [installmentCount, setInstallmentCount] = useState(String(expense?.installmentCount ?? 1))
  const [firstInstallmentNumber, setFirstInstallmentNumber] = useState(String(expense?.firstInstallmentNumber ?? 1))
  const [amountType, setAmountType] = useState<'TOTAL' | 'INSTALLMENT'>('TOTAL')
  const [cardId, setCardId] = useState(expense?.card?.id ?? '')
  const [paidBy, setPaidBy] = useState(expense?.paidBy.id ?? '')
  const [recurring, setRecurring] = useState(expense?.recurring ?? false)
  const [recurringUntil, setRecurringUntil] = useState(expense?.recurringUntil ?? '')
  const [note, setNote] = useState(expense?.note ?? '')
  const [paidChoice, setPaidChoice] = useState<boolean>()
  const [errors, setErrors] = useState<FieldErrors>({})
  const [formError, setFormError] = useState<string>()
  const [submitting, setSubmitting] = useState(false)
  useModalBusy(submitting)
  const [pending, setPending] = useState<ExpenseRequest>()
  const titleRef = useRef<HTMLHeadingElement>(null)
  const profileState = use(ProfileContext)

  useEffect(() => {
    titleRef.current?.focus()
    titleRef.current?.scrollIntoView?.({ block: 'center' })
  }, [])

  const hasPaidInstallments = expense?.installments.some((installment) => installment.paid) ?? false
  const categoryOptions = categories
    .filter((category) => !category.archived)
    .map((category) => ({ value: category.id, label: category.name, color: category.color }))
  if (expense && !categoryOptions.some((option) => option.value === expense.category.id)) {
    categoryOptions.push({ value: expense.category.id, label: `${expense.category.name} (arquivada)`, color: expense.category.color })
  }

  const installmentsCount = Number(installmentCount)
  const isInstallmentPurchase = Number.isInteger(installmentsCount) && installmentsCount > 1 && !recurring
  const inProgress = isInstallmentPurchase && Number(firstInstallmentNumber) > 1
  const usesCard = paymentMethod === 'CREDIT'
  const showsPaid = !expense && !usesCard && isPaymentMethod(paymentMethod)
  const paidByDefault = !recurring && installmentsCount === 1 && date !== '' && date <= todayIsoDate()
  const paid = paidChoice ?? paidByDefault
  const payerOptions =
    profileState?.profile === 'COUPLE' && profileState.account && profileState.account.members.length === 2
      ? profileState.account.members.map((member) => ({ value: member.userId, label: member.name }))
      : undefined
  const cardOptions = (cards ?? [])
    .filter((card) => !card.archived)
    .map((card) => ({ value: card.id, label: cardLabel(card) }))
  if (expense?.card && !cardOptions.some((option) => option.value === expense.card?.id)) {
    cardOptions.push({ value: expense.card.id, label: `${cardLabel(expense.card)} (arquivado)` })
  }

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const parsedDate = fromIsoDate(date)
    const count = Number(installmentCount)
    const found: FieldErrors = {}
    if (description.trim() === '') found.description = 'Informe a descrição.'
    else if (description.trim().length > maxDescription) found.description = `Use até ${maxDescription} caracteres.`
    if (note.trim().length > maxNote) found.note = `Use até ${maxNote} caracteres.`
    if (amountCents === null || amountCents <= 0) found.amountCents = 'Informe um valor maior que zero.'
    else if (amountCents > maxAmountCents) found.amountCents = 'Valor acima do limite permitido.'
    if (categoryId === '') found.categoryId = 'Escolha a categoria.'
    if (!isPaymentMethod(paymentMethod)) found.paymentMethod = 'Escolha a forma de pagamento.'
    if (parsedDate === null) found.date = 'Informe uma data válida.'
    if (recurring && recurringUntil !== '' && recurringUntil < date.slice(0, 7)) {
      found.recurringUntil = 'O limite não pode ser anterior ao mês da data.'
    }
    if (!Number.isInteger(count) || count < 1 || count > maxInstallments) {
      found.installmentCount = `Use um número de 1 a ${maxInstallments}.`
    }
    if (recurring && count !== 1) found.installmentCount = 'Despesa fixa é à vista: use 1 parcela.'
    const current = isInstallmentPurchase ? Number(firstInstallmentNumber) : 1
    if (!found.installmentCount && (!Number.isInteger(current) || current < 1 || current > count)) {
      found.firstInstallmentNumber = `Use um número de 1 a ${count}.`
    }
    setErrors(found)
    setFormError(undefined)
    if (
      Object.keys(found).length > 0 ||
      amountCents === null ||
      parsedDate === null ||
      !isPaymentMethod(paymentMethod)
    ) {
      return
    }

    const request: ExpenseRequest = {
      description: description.trim(),
      amountCents,
      categoryId,
      paymentMethod,
      date: parsedDate,
      installmentCount: count,
      firstInstallmentNumber: current > 1 ? current : undefined,
      amountType: isInstallmentPurchase ? amountType : undefined,
      recurring,
      recurringUntil: recurring && recurringUntil !== '' ? recurringUntil : undefined,
      cardId: usesCard && cardId !== '' ? cardId : undefined,
      paidBy: payerOptions && paidBy !== '' ? paidBy : undefined,
      note: note.trim(),
      paid: showsPaid ? paid : undefined,
    }
    if (expense?.recurring && recurring) {
      setPending(request)
      return
    }
    await send(request)
  }

  async function choose(request: ExpenseRequest, choice: RecurringChoice) {
    await send({ ...request, recurringScope: choice })
  }

  async function send(request: ExpenseRequest) {
    setSubmitting(true)
    try {
      await onSubmit(request)
    } catch (error) {
      setPending(undefined)
      setSubmitting(false)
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

  const title = expense ? 'Editar despesa' : 'Nova despesa'
  return (
    <>
    {pending && (
      <RecurringScopeDialog
        noun="despesa"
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
      {profileState?.account && (
        <p className="text-sm text-muted-foreground">
          {expense ? 'Perfil: ' : 'Será salva no perfil '}
          <strong className="font-semibold text-foreground">{profileState.profile === 'COUPLE' ? 'Casal' : 'Pessoal'}</strong>
        </p>
      )}
      {hasPaidInstallments && (
        <Alert>Esta despesa tem parcelas pagas: valor, data e número de parcelas não podem mudar.</Alert>
      )}
      <div className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,240px),1fr))] gap-4">
        <TextInput
          label="Descrição"
          placeholder="Ex.: Mercado"
          value={description}
          maxLength={maxDescription}
          onChange={(event) => setDescription(event.target.value)}
          error={errors.description}
        />
        <MoneyInput
          label={isInstallmentPurchase && amountType === 'INSTALLMENT' ? 'Valor da parcela' : 'Valor total'}
          valueCents={amountCents}
          onChange={setAmountCents}
          error={errors.amountCents}
          disabled={hasPaidInstallments}
        />
        <Select
          label="Categoria"
          placeholder="Selecione"
          options={categoryOptions}
          value={categoryId}
          onChange={(event) => setCategoryId(event.target.value)}
          error={errors.categoryId}
        />
        <Select
          label="Forma de pagamento"
          placeholder="Selecione"
          options={paymentMethodOptions}
          value={paymentMethod}
          onChange={(event) => setPaymentMethod(event.target.value)}
          error={errors.paymentMethod}
        />
        {usesCard && cardOptions.length > 0 && (
          <Select
            label="Cartão"
            placeholder="Sem cartão"
            options={cardOptions}
            value={cardId}
            onChange={(event) => setCardId(event.target.value)}
            error={errors.cardId}
            hint="Com cartão, as parcelas vencem nas datas da fatura."
          />
        )}
        {usesCard && cardOptions.length === 0 && (
          <div className="flex flex-col gap-1 text-sm" role="status">
            <span className="font-medium">Cartão</span>
            {cardsFailed ? (
              <span className="text-muted-foreground">Não foi possível carregar seus cartões. Recarregue a página.</span>
            ) : cards === undefined ? (
              <span className="text-muted-foreground">Carregando cartões…</span>
            ) : (
              <span className="text-muted-foreground">
                Você ainda não tem cartão cadastrado.{' '}
                <Link to="/cartoes" onClick={onCancel} className="font-medium text-primary underline underline-offset-2">
                  Cadastrar cartão
                </Link>
              </span>
            )}
          </div>
        )}
        {payerOptions && (
          <Select
            label="Quem pagou"
            placeholder="Quem está registrando"
            options={payerOptions}
            value={paidBy}
            onChange={(event) => setPaidBy(event.target.value)}
            hint="Usado no acerto de contas do casal."
          />
        )}
        <TextInput
          label={inProgress ? 'Data da parcela atual' : 'Data da compra'}
          type="date"
          value={date}
          onChange={(event) => setDate(event.target.value)}
          error={errors.date}
          disabled={hasPaidInstallments}
        />
        <TextInput
          label="Parcelas"
          type="number"
          inputMode="numeric"
          min={1}
          max={maxInstallments}
          value={installmentCount}
          onChange={(event) => setInstallmentCount(event.target.value)}
          error={errors.installmentCount}
          hint="1 para compra à vista. A 1ª parcela vence na data da compra."
          disabled={hasPaidInstallments}
        />
        {isInstallmentPurchase && (
          <>
            <Select
              label="O valor informado é"
              options={amountTypeOptions}
              value={amountType}
              onChange={(event) => setAmountType(event.target.value === 'INSTALLMENT' ? 'INSTALLMENT' : 'TOTAL')}
              disabled={hasPaidInstallments}
              hint="Se for o da parcela, o total é calculado pelo número de parcelas."
            />
            <TextInput
              label="Parcela atual"
              type="number"
              inputMode="numeric"
              min={1}
              max={installmentsCount}
              value={firstInstallmentNumber}
              onChange={(event) => setFirstInstallmentNumber(event.target.value)}
              error={errors.firstInstallmentNumber}
              hint="Em qual parcela você está. Só da atual em diante é lançado; a data é a dessa parcela."
              disabled={hasPaidInstallments}
            />
          </>
        )}
      </div>
      <TextArea
        label="Observação (opcional)"
        placeholder="Ex.: Plano anual do Thor, renovar em dezembro"
        value={note}
        maxLength={maxNote}
        onChange={(event) => setNote(event.target.value)}
        error={errors.note}
        hint={`${note.length} / ${maxNote}`}
      />
      <Switch
        bordered
        label="Despesa fixa"
        description="Repete todo mês, no mesmo dia, e entra na previsão de compromissos do Resumo. Só à vista."
        checked={recurring}
        onChange={setRecurring}
      />
      {recurring && <RecurringUntilInput value={recurringUntil} onChange={setRecurringUntil} error={errors.recurringUntil} disabled={submitting} />}
      {showsPaid && (
        <Switch
          bordered
          label="Já paguei"
          description={paid ? 'Desconta do Saldo livre agora.' : 'Fica como a pagar até você marcar o pagamento.'}
          checked={paid}
          onChange={setPaidChoice}
        />
      )}
      <div className="form-actions">
        <Button variant="secondary" onClick={onCancel} disabled={submitting}>
          Cancelar
        </Button>
        <Button type="submit" loading={submitting}>
          {submitting ? 'Salvando' : 'Salvar despesa'}
        </Button>
      </div>
    </form>
    </>
  )
}

function isFieldName(field: string): field is FieldName {
  return fieldNames.some((name) => name === field)
}
