import type { ExpenseRequest, MonthlyExpense } from '@spendly/api-client'
import { useEffect, useId, useRef, useState } from 'react'
import type { ApiFailure } from '../../api/apiFailure'
import { useReferenceMonth } from '../../app/useReferenceMonth'
import { Button, Card, Select, Table, type TableColumn, TextInput } from '../../components/ui'
import { formatDate, todayIsoDate } from '../../lib/dates'
import { formatBrl } from '../../lib/money'
import { formatReferenceMonth } from '../../lib/referenceMonth'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ExpenseForm } from './ExpenseForm'
import { isPaymentMethod, isScope, paymentMethodLabels, paymentMethodOptions, scopeLabels, scopeOptions } from './expenseLabels'
import { type Sort, type SortKey, type StatusFilter, filterExpenses, sortExpenses } from './expenseSorting'
import { type ExpenseFilters, useExpensesGateway } from './expensesGateway'
import styles from './ExpensesPage.module.css'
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
    column('description', 'Descrição', (row) => row.expense.description),
    column('category', 'Categoria', (row) => row.expense.category.name),
    column('paymentMethod', 'Forma de pagamento', (row) => paymentMethodLabels[row.expense.paymentMethod]),
    column('amount', 'Valor total', (row) => formatBrl(row.expense.amountCents), 'end'),
    column('installment', 'Parcela', (row) =>
      row.expense.installmentCount === 1 ? 'À vista' : `${row.installment.number} de ${row.expense.installmentCount}`,
    ),
    column('monthlyAmount', 'Valor do mês', (row) => formatBrl(row.installment.amountCents), 'end'),
    column('status', 'Status', (row) => (
      <button
        type="button"
        className={[styles.linkButton, row.installment.paid ? styles.paid : styles.pending].join(' ')}
        aria-label={
          row.installment.paid
            ? `Paga. Marcar ${row.expense.description} como pendente`
            : `Pendente. Marcar ${row.expense.description} como paga`
        }
        title={row.installment.paid ? 'Marcar como pendente' : 'Marcar como paga'}
        disabled={busyRow === rowKey(row)}
        onClick={() => void togglePaid(row)}
      >
        {row.installment.paid ? 'Paga' : 'Pendente'}
      </button>
    )),
    column('registeredBy', 'Responsável', (row) => row.expense.registeredBy.name),
    column('scope', 'Pessoal ou compartilhada', (row) => scopeLabels[row.expense.scope]),
    {
      key: 'actions',
      header: 'Ações',
      render: (row) => (
        <div className={styles.rowActions}>
          <button
            type="button"
            className={styles.linkButton}
            aria-label={`Editar ${row.expense.description}`}
            onClick={(event) => {
              rememberFocus(event.currentTarget)
              setNotice(undefined)
              setEditing({ mode: 'edit', row })
            }}
          >
            Editar
          </button>
          <button
            type="button"
            className={[styles.linkButton, styles.danger].join(' ')}
            aria-label={`Excluir ${row.expense.description}`}
            onClick={(event) => {
              rememberFocus(event.currentTarget)
              setNotice(undefined)
              setActionError(undefined)
              setDeleting(row)
            }}
          >
            Excluir
          </button>
        </div>
      ),
    },
  ]

  return (
    <div className={styles.page}>
      <div className={styles.heading}>
        <h1 ref={headingRef} className={styles.title} tabIndex={-1}>
          Planilha
        </h1>
        <Button
          onClick={(event) => {
            rememberFocus(event.currentTarget)
            setNotice(undefined)
            setEditing({ mode: 'create' })
          }}
        >
          Nova despesa
        </Button>
      </div>

      <MonthSummary
        loading={summary.loading && !summary.data}
        failure={summary.failure}
        totals={summary.data}
        onRetry={summary.reload}
        partial={filtered}
      />

      <div role="status">{notice && <p className={styles.notice}>{notice}</p>}</div>
      <div role="alert">{actionError && <p className={styles.alert}>{actionError}</p>}</div>

      {editing && (
        <Card>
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
            <p className={styles.muted}>Carregando categorias…</p>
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

      <Card className={styles.filters} role="search" aria-label="Filtros da planilha">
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
        <div className={styles.narrowOnly}>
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
        <div className={styles.narrowOnly}>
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
          <p className={styles.muted} role="status">
            Carregando despesas…
          </p>
        </Card>
      ) : (
        <>
          <div className={styles.sheet} aria-busy={expenses.loading || undefined}>
            <Table
              caption={`Despesas de ${monthName}`}
              columns={columns}
              rows={pageRows}
              rowKey={rowKey}
              emptyMessage={filtered ? 'Nenhuma despesa com esses filtros.' : `Nenhuma despesa em ${monthName}.`}
            />
          </div>
          {pageCount > 1 && (
            <nav className={styles.pagination} aria-label="Paginação da planilha">
              <Button variant="secondary" disabled={currentPage === 1} onClick={() => setPage(currentPage - 1)}>
                Anterior
              </Button>
              <span aria-live="polite">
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
        <p className={styles.muted}>Carregando resumo…</p>
      ) : (
        <>
          <dl className={styles.totals}>
            <div>
              <dt>Total do mês</dt>
              <dd>{formatBrl(totals.totalCents)}</dd>
            </div>
            <div>
              <dt>Pago</dt>
              <dd>{formatBrl(totals.paidCents)}</dd>
            </div>
            <div>
              <dt>Pendente</dt>
              <dd>{formatBrl(totals.pendingCents)}</dd>
            </div>
          </dl>
          {partial && (
            <p className={styles.muted}>Os totais consideram o mês inteiro, sem a busca e os filtros de categoria, forma de pagamento e status.</p>
          )}
        </>
      )}
    </Card>
  )
}

function ErrorMessage({ failure, onRetry }: { failure: ApiFailure; onRetry: () => void }) {
  return (
    <div className={styles.errorBox} role="alert">
      <p>{failure.message}</p>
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
      className={styles.confirm}
      role="alertdialog"
      aria-labelledby={titleId}
      aria-describedby={textId}
      onKeyDown={(event) => {
        if (event.key === 'Escape' && !deleting) onCancel()
      }}
    >
      <h2 id={titleId} className={styles.sectionTitle}>
        Excluir {expense.description}?
      </h2>
      <p id={textId}>
        A despesa de {formatBrl(expense.amountCents)}
        {installments} será apagada. Essa ação não pode ser desfeita.
      </p>
      <div className={styles.actions}>
        <Button
          loading={deleting}
          className={styles.dangerButton}
          onClick={async () => {
            setDeleting(true)
            await onConfirm()
          }}
        >
          Excluir despesa
        </Button>
        <Button ref={cancelRef} variant="secondary" disabled={deleting} onClick={onCancel}>
          Cancelar
        </Button>
      </div>
    </Card>
  )
}
