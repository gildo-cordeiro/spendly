import type { ExpenseRequest, MonthlyExpense } from '@spendly/api-client'
import { CircleCheck, Clock, Pencil, Plus, Trash2, TriangleAlert, Users, User, Wallet } from 'lucide-react'
import { type ReactNode, useEffect, useId, useRef, useState } from 'react'
import type { ApiFailure } from '../../api/apiFailure'
import { useReferenceMonth } from '../../app/useReferenceMonth'
import { Alert, Button, Card, Select, Table, type TableColumn, TextInput } from '../../components/ui'
import { cn } from '../../lib/cn'
import { formatDate, todayIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { formatReferenceMonth } from '../../lib/referenceMonth'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ExpenseForm } from './ExpenseForm'
import {
  isPaymentMethod,
  isScope,
  paymentMethodLabels,
  paymentMethodOptions,
  scopeLabels,
  scopeOptions,
} from './expenseLabels'
import { type Sort, type SortKey, type StatusFilter, filterExpenses, sortExpenses } from './expenseSorting'
import { type ExpenseFilters, useExpensesGateway } from './expensesGateway'
import { PageHeader } from '../PageHeader'
import { toFailure, useApiResource } from './useApiResource'

export const pageSize = 20

type Editing = { mode: 'create' } | { mode: 'edit'; row: MonthlyExpense }

const statusOptions = [
  { value: 'pending', label: 'Pendente' },
  { value: 'paid', label: 'Paga' },
]

const sortOptions: { value: SortKey; label: string }[] = [
  { value: 'date', label: 'Data' },
  { value: 'description', label: 'Descrição' },
  { value: 'category', label: 'Categoria' },
  { value: 'paymentMethod', label: 'Forma de pagamento' },
  { value: 'amount', label: 'Valor total' },
  { value: 'installment', label: 'Parcela' },
  { value: 'monthlyAmount', label: 'Valor do mês' },
  { value: 'status', label: 'Status' },
  { value: 'registeredBy', label: 'Responsável' },
  { value: 'scope', label: 'Pessoal ou compartilhada' },
]

export function ExpensesPage() {
  useDocumentTitle('Planilha')
  const gateway = useExpensesGateway()
  const [month] = useReferenceMonth()
  const [filters, setFilters] = useState<ExpenseFilters>({})
  const [search, setSearch] = useState('')
  const [status, setStatus] = useState<StatusFilter>('')
  const [sort, setSort] = useState<Sort>({ key: 'date', direction: 'ascending' })
  const [page, setPage] = useState(1)
  const [editing, setEditing] = useState<Editing>()
  const [deleting, setDeleting] = useState<MonthlyExpense>()
  const [notice, setNotice] = useState<string>()
  const [actionError, setActionError] = useState<string>()
  const [busyRow, setBusyRow] = useState<string>()
  const [focusRequest, setFocusRequest] = useState(0)
  const returnFocus = useRef<HTMLElement | null>(null)
  const headingRef = useRef<HTMLHeadingElement>(null)

  useEffect(() => {
    if (focusRequest === 0) return
    const target = returnFocus.current
    if (target?.isConnected) target.focus()
    else headingRef.current?.focus()
  }, [focusRequest])

  const expenses = useApiResource(
    `expenses:${month}:${filters.categoryId ?? ''}:${filters.paymentMethod ?? ''}:${filters.scope ?? ''}`,
    () => gateway.listExpenses(month, filters),
  )
  const summary = useApiResource(`summary:${month}:${filters.scope ?? ''}`, () =>
    gateway.monthlySummary(month, filters.scope),
  )
  const categories = useApiResource('categories', () => gateway.listCategories())

  const monthName = formatReferenceMonth(month).toLocaleLowerCase('pt-BR')
  const visible = sortExpenses(filterExpenses(expenses.data ?? [], search, status), sort)
  const pageCount = Math.max(1, Math.ceil(visible.length / pageSize))
  const currentPage = Math.min(page, pageCount)
  const pageRows = visible.slice((currentPage - 1) * pageSize, currentPage * pageSize)
  const filtered =
    search.trim() !== '' || status !== '' || filters.categoryId !== undefined || filters.paymentMethod !== undefined

  function updateFilters(next: ExpenseFilters) {
    setFilters(next)
    setPage(1)
  }

  function toggleSort(key: SortKey) {
    setSort((current) =>
      current.key === key
        ? { key, direction: current.direction === 'ascending' ? 'descending' : 'ascending' }
        : { key, direction: 'ascending' },
    )
  }

  function rememberFocus(target: HTMLElement | null) {
    returnFocus.current = target
  }

  function closeEditing() {
    setEditing(undefined)
    setFocusRequest((current) => current + 1)
  }

  function refresh(message: string) {
    setNotice(message)
    setActionError(undefined)
    expenses.reload()
    summary.reload()
  }

  async function save(request: ExpenseRequest) {
    if (editing?.mode === 'edit') {
      await gateway.updateExpense(editing.row.expense.id, request)
      closeEditing()
      refresh('Despesa atualizada.')
    } else {
      await gateway.createExpense(request)
      closeEditing()
      refresh('Despesa cadastrada.')
    }
  }

  async function togglePaid(row: MonthlyExpense) {
    const key = rowKey(row)
    setBusyRow(key)
    setNotice(undefined)
    setActionError(undefined)
    try {
      if (row.installment.paid) {
        await gateway.unpayInstallment(row.expense.id, row.installment.number)
        refresh(`Parcela de ${row.expense.description} marcada como pendente.`)
      } else {
        await gateway.payInstallment(row.expense.id, row.installment.number)
        refresh(`Parcela de ${row.expense.description} marcada como paga.`)
      }
    } catch (error) {
      setActionError(toFailure(error).message)
    } finally {
      setBusyRow(undefined)
    }
  }

  function column(key: SortKey, header: string, render: TableColumn<MonthlyExpense>['render'], align?: 'end') {
    return {
      key,
      header,
      render,
      align,
      sort: { direction: sort.key === key ? sort.direction : 'none', onToggle: () => toggleSort(key) },
    } satisfies TableColumn<MonthlyExpense>
  }

  const columns: TableColumn<MonthlyExpense>[] = [
    column('date', 'Data', (row) => formatDate(row.expense.date)),
    column('description', 'Descrição', (row) => <span className="font-medium">{row.expense.description}</span>),
    column('category', 'Categoria', (row) => (
      <span className="inline-flex items-center gap-2">
        <span className="size-2 rounded-full bg-linear-to-br from-primary to-accent" aria-hidden="true" />
        {row.expense.category.name}
      </span>
    )),
    column('paymentMethod', 'Forma de pagamento', (row) => paymentMethodLabels[row.expense.paymentMethod]),
    column('amount', 'Valor total', (row) => formatBrl(row.expense.amountCents), 'end'),
    column('installment', 'Parcela', (row) =>
      row.expense.installmentCount === 1 ? 'À vista' : `${row.installment.number} de ${row.expense.installmentCount}`,
    ),
    column('monthlyAmount', 'Valor do mês', (row) => formatBrl(row.installment.amountCents), 'end'),
    column('status', 'Status', (row) => (
      <button
        type="button"
        className={cn(
          'inline-flex h-8 max-sm:h-11 cursor-pointer items-center gap-1.5 rounded-full px-3 text-xs font-semibold outline-none transition-all duration-200',
          'hover:shadow-sm active:scale-95 focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background disabled:cursor-wait disabled:opacity-60',
          row.installment.paid
            ? 'bg-success-soft text-success-text hover:bg-success/15'
            : 'bg-warning-soft text-warning-text hover:bg-warning/20',
        )}
        aria-label={
          row.installment.paid
            ? `Paga. Marcar ${row.expense.description} como pendente`
            : `Pendente. Marcar ${row.expense.description} como paga`
        }
        title={row.installment.paid ? 'Marcar como pendente' : 'Marcar como paga'}
        disabled={busyRow === rowKey(row)}
        onClick={() => void togglePaid(row)}
      >
        {row.installment.paid ? (
          <CircleCheck className="size-3.5" aria-hidden="true" />
        ) : (
          <Clock className="size-3.5" aria-hidden="true" />
        )}
        {row.installment.paid ? 'Paga' : 'Pendente'}
      </button>
    )),
    column('registeredBy', 'Responsável', (row) => row.expense.registeredBy.name),
    column('scope', 'Pessoal ou compartilhada', (row) => {
      const ScopeIcon = row.expense.scope === 'SHARED' ? Users : User
      return (
        <span
          className={cn(
            'inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-medium',
            row.expense.scope === 'SHARED' ? 'bg-secondary text-foreground' : 'bg-muted text-muted-foreground',
          )}
        >
          <ScopeIcon className="size-3.5" aria-hidden="true" />
          {scopeLabels[row.expense.scope]}
        </span>
      )
    }),
    {
      key: 'actions',
      header: 'Ações',
      render: (row) => (
        <div className="flex justify-end gap-1">
          <button
            type="button"
            className={iconButtonClass}
            aria-label={`Editar ${row.expense.description}`}
            title="Editar"
            onClick={(event) => {
              rememberFocus(event.currentTarget)
              setNotice(undefined)
              setEditing({ mode: 'edit', row })
            }}
          >
            <Pencil className="size-4" aria-hidden="true" />
          </button>
          <button
            type="button"
            className={cn(iconButtonClass, 'hover:bg-destructive-soft hover:text-destructive-text')}
            aria-label={`Excluir ${row.expense.description}`}
            title="Excluir"
            onClick={(event) => {
              rememberFocus(event.currentTarget)
              setNotice(undefined)
              setActionError(undefined)
              setDeleting(row)
            }}
          >
            <Trash2 className="size-4" aria-hidden="true" />
          </button>
        </div>
      ),
    },
  ]

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Planilha"
        titleRef={headingRef}
        eyebrow={formatReferenceMonth(month)}
        description="Todas as despesas do mês, com parcelas, responsáveis e status."
        actions={
          <Button
            icon={<Plus aria-hidden="true" />}
            onClick={(event) => {
              rememberFocus(event.currentTarget)
              setNotice(undefined)
              setEditing({ mode: 'create' })
            }}
          >
            Nova despesa
          </Button>
        }
      />

      <MonthSummary
        loading={summary.loading && !summary.data}
        failure={summary.failure}
        totals={summary.data}
        onRetry={summary.reload}
        partial={filtered}
      />

      <div role="status" className="empty:sr-only">
        {notice && <Alert tone="success">{notice}</Alert>}
      </div>
      <div role="alert" className="empty:sr-only">
        {actionError && <Alert tone="error">{actionError}</Alert>}
      </div>

      {editing && (
        <Card className="animate-in border-accent/40 p-6 duration-300 fade-in slide-in-from-top-2">
          {categories.failure ? (
            <ErrorMessage failure={categories.failure} onRetry={categories.reload} />
          ) : categories.data ? (
            <ExpenseForm
              key={editing.mode === 'edit' ? editing.row.expense.id : 'new'}
              categories={categories.data}
              expense={editing.mode === 'edit' ? editing.row.expense : undefined}
              defaultDate={defaultDateFor(month)}
              onSubmit={save}
              onCancel={closeEditing}
            />
          ) : (
            <p className="text-sm text-muted-foreground">Carregando categorias…</p>
          )}
        </Card>
      )}

      {deleting && (
        <DeleteConfirmation
          row={deleting}
          onCancel={() => {
            setDeleting(undefined)
            setFocusRequest((current) => current + 1)
          }}
          onConfirm={async () => {
            try {
              await gateway.deleteExpense(deleting.expense.id)
              if (editing?.mode === 'edit' && editing.row.expense.id === deleting.expense.id) setEditing(undefined)
              returnFocus.current = null
              refresh('Despesa excluída.')
            } catch (error) {
              setActionError(toFailure(error).message)
            }
            setDeleting(undefined)
            setFocusRequest((current) => current + 1)
          }}
        />
      )}

      <Card
        className="grid grid-cols-[repeat(auto-fit,minmax(min(100%,180px),1fr))] gap-4"
        role="search"
        aria-label="Filtros da planilha"
      >
        <TextInput
          label="Buscar"
          type="search"
          placeholder="Descrição, categoria ou responsável"
          value={search}
          onChange={(event) => {
            setSearch(event.target.value)
            setPage(1)
          }}
        />
        <Select
          label="Categoria"
          placeholder="Todas"
          options={(categories.data ?? []).map((category) => ({
            value: category.id,
            label: category.archived ? `${category.name} (arquivada)` : category.name,
          }))}
          value={filters.categoryId ?? ''}
          onChange={(event) => updateFilters({ ...filters, categoryId: event.target.value || undefined })}
        />
        <Select
          label="Forma de pagamento"
          placeholder="Todas"
          options={paymentMethodOptions}
          value={filters.paymentMethod ?? ''}
          onChange={(event) => {
            const value = event.target.value
            updateFilters({ ...filters, paymentMethod: isPaymentMethod(value) ? value : undefined })
          }}
        />
        <Select
          label="Pessoal ou compartilhada"
          placeholder="Todas"
          options={scopeOptions}
          value={filters.scope ?? ''}
          onChange={(event) => {
            const value = event.target.value
            updateFilters({ ...filters, scope: isScope(value) ? value : undefined })
          }}
        />
        <Select
          label="Status"
          placeholder="Todos"
          options={statusOptions}
          value={status}
          onChange={(event) => {
            const value = event.target.value
            setStatus(value === 'paid' || value === 'pending' ? value : '')
            setPage(1)
          }}
        />
        <div className="sm:hidden">
          <Select
            label="Ordenar por"
            options={sortOptions}
            value={sort.key}
            onChange={(event) => {
              const key = sortOptions.find((option) => option.value === event.target.value)?.value
              if (key) setSort({ key, direction: sort.direction })
            }}
          />
        </div>
        <div className="sm:hidden">
          <Select
            label="Ordem"
            options={[
              { value: 'ascending', label: 'Crescente' },
              { value: 'descending', label: 'Decrescente' },
            ]}
            value={sort.direction}
            onChange={(event) =>
              setSort({ key: sort.key, direction: event.target.value === 'descending' ? 'descending' : 'ascending' })
            }
          />
        </div>
      </Card>

      {expenses.failure ? (
        <Card>
          <ErrorMessage failure={expenses.failure} onRetry={expenses.reload} />
        </Card>
      ) : expenses.data === undefined ? (
        <Card>
          <div className="flex flex-col gap-3" role="status">
            <span className="sr-only">Carregando despesas…</span>
            {[0, 1, 2].map((item) => (
              <div key={item} className="h-12 animate-pulse rounded-lg bg-muted" aria-hidden="true" />
            ))}
          </div>
        </Card>
      ) : (
        <>
          <div
            className={cn('transition-opacity duration-300', expenses.loading && 'opacity-60')}
            aria-busy={expenses.loading || undefined}
          >
            <Table
              className="[&_td]:sm:whitespace-nowrap"
              caption={`Despesas de ${monthName}`}
              columns={columns}
              rows={pageRows}
              rowKey={rowKey}
              emptyMessage={filtered ? 'Nenhuma despesa com esses filtros.' : `Nenhuma despesa em ${monthName}.`}
            />
          </div>
          {pageCount > 1 && (
            <nav className="flex items-center justify-center gap-4 text-sm" aria-label="Paginação da planilha">
              <Button variant="secondary" disabled={currentPage === 1} onClick={() => setPage(currentPage - 1)}>
                Anterior
              </Button>
              <span className="text-muted-foreground" aria-live="polite">
                Página {currentPage} de {pageCount}
              </span>
              <Button variant="secondary" disabled={currentPage === pageCount} onClick={() => setPage(currentPage + 1)}>
                Próxima
              </Button>
            </nav>
          )}
        </>
      )}
    </div>
  )
}

const iconButtonClass =
  'inline-flex size-9 max-sm:size-11 cursor-pointer items-center justify-center rounded-lg text-muted-foreground outline-none transition-all duration-200 hover:bg-secondary hover:text-primary active:scale-95 focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background'

function rowKey(row: MonthlyExpense): string {
  return `${row.expense.id}:${row.installment.number}`
}

function defaultDateFor(month: string): string {
  const today = todayIsoDate()
  return today.startsWith(month) ? today : `${month}-01`
}

type MonthSummaryProps = {
  loading: boolean
  failure: ApiFailure | undefined
  totals: { totalCents: number; paidCents: number; pendingCents: number } | undefined
  onRetry: () => void
  partial: boolean
}

function MonthSummary({ loading, failure, totals, onRetry, partial }: MonthSummaryProps) {
  return (
    <Card heading="Resumo do mês">
      {failure ? (
        <ErrorMessage failure={failure} onRetry={onRetry} />
      ) : loading || !totals ? (
        <div className="grid gap-4 sm:grid-cols-3">
          <p className="sr-only">Carregando resumo…</p>
          {[0, 1, 2].map((item) => (
            <div key={item} className="h-24 animate-pulse rounded-xl bg-muted" aria-hidden="true" />
          ))}
        </div>
      ) : (
        <>
          <dl className="grid gap-4 sm:grid-cols-3">
            <div className="relative overflow-hidden rounded-xl bg-linear-to-br from-primary-strong to-primary p-4 text-primary-foreground shadow-lg shadow-primary/25">
              <div
                className="pointer-events-none absolute -top-10 -right-8 size-32 rounded-full bg-accent/50 blur-2xl"
                aria-hidden="true"
              />
              <dt className="relative flex items-center gap-2 text-sm font-medium opacity-90">
                <Wallet className="size-4" aria-hidden="true" />
                Total do mês
              </dt>
              <dd className="relative mt-3 text-2xl font-bold tracking-tight tabular-nums">
                {formatBrl(totals.totalCents)}
              </dd>
            </div>
            <SummaryTile
              label="Pago"
              value={totals.paidCents}
              icon={<CircleCheck className="size-4" />}
              tone="bg-success-soft text-success-text"
            />
            <SummaryTile
              label="Pendente"
              value={totals.pendingCents}
              icon={<Clock className="size-4" />}
              tone="bg-warning-soft text-warning-text"
            />
          </dl>
          {partial && (
            <p className="mt-4 text-xs text-muted-foreground">
              Os totais consideram o mês inteiro, sem a busca e os filtros de categoria, forma de pagamento e status.
            </p>
          )}
        </>
      )}
    </Card>
  )
}

type SummaryTileProps = { label: string; value: number; icon: ReactNode; tone: string }

function SummaryTile({ label, value, icon, tone }: SummaryTileProps) {
  return (
    <div className="rounded-xl border border-border/70 bg-card p-4 transition-shadow duration-200 hover:shadow-card">
      <dt className="flex items-center gap-2 text-sm font-medium text-muted-foreground">
        <span className={cn('grid size-7 place-items-center rounded-lg', tone)} aria-hidden="true">
          {icon}
        </span>
        {label}
      </dt>
      <dd className="mt-3 text-2xl font-bold tracking-tight tabular-nums">{formatBrl(value)}</dd>
    </div>
  )
}

function ErrorMessage({ failure, onRetry }: { failure: ApiFailure; onRetry: () => void }) {
  return (
    <div className="flex flex-wrap items-center justify-between gap-4 text-sm text-destructive-text" role="alert">
      <p className="flex items-center gap-2">
        <TriangleAlert className="size-4 shrink-0" aria-hidden="true" />
        {failure.message}
      </p>
      <Button variant="secondary" onClick={onRetry}>
        Tentar de novo
      </Button>
    </div>
  )
}

type DeleteConfirmationProps = {
  row: MonthlyExpense
  onCancel: () => void
  onConfirm: () => Promise<void>
}

function DeleteConfirmation({ row, onCancel, onConfirm }: DeleteConfirmationProps) {
  const [deleting, setDeleting] = useState(false)
  const cancelRef = useRef<HTMLButtonElement>(null)
  const titleId = useId()
  const textId = useId()

  useEffect(() => {
    cancelRef.current?.focus()
  }, [])

  const { expense } = row
  const installments = expense.installmentCount > 1 ? `, com ${expense.installmentCount} parcelas,` : ''
  return (
    <Card
      className="flex animate-in flex-col gap-4 border-destructive/40 p-6 duration-300 fade-in zoom-in-95"
      role="alertdialog"
      aria-labelledby={titleId}
      aria-describedby={textId}
      onKeyDown={(event) => {
        if (event.key === 'Escape' && !deleting) onCancel()
      }}
    >
      <div className="flex items-start gap-3">
        <span
          className="grid size-10 shrink-0 place-items-center rounded-xl bg-destructive-soft text-destructive-text"
          aria-hidden="true"
        >
          <Trash2 className="size-5" />
        </span>
        <div className="flex flex-col gap-1">
          <h2 id={titleId} className="text-lg font-semibold tracking-tight">
            Excluir {expense.description}?
          </h2>
          <p id={textId} className="text-sm text-muted-foreground">
            A despesa de {formatBrl(expense.amountCents)}
            {installments} será apagada. Essa ação não pode ser desfeita.
          </p>
        </div>
      </div>
      <div className="flex flex-wrap justify-end gap-3">
        <Button ref={cancelRef} variant="secondary" disabled={deleting} onClick={onCancel}>
          Cancelar
        </Button>
        <Button
          loading={deleting}
          variant="destructive"
          onClick={async () => {
            setDeleting(true)
            await onConfirm()
          }}
        >
          Excluir despesa
        </Button>
      </div>
    </Card>
  )
}
