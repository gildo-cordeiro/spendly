import type { Category, CategoryLimit, CategoryRequest, CategorySpending } from '@spendly/api-client'
import { Archive, ArchiveArrowUp, ChevronDown, Pencil, Plus, Trash2 } from 'lucide-react'
import { type MouseEvent, type ReactNode, useEffect, useRef, useState } from 'react'
import type { ApiFailure } from '../../api/apiFailure'
import { useReferenceMonth } from '../../app/useReferenceMonth'
import { Alert, Button, Card, DetailsModal, Table } from '../../components/app'
import { cn } from '../../lib/utils'
import { formatBrl } from '../../lib/money'
import { formatReferenceMonth } from '../../lib/referenceMonth'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { CategoryBadge } from './CategoryBadge'
import { CategoryForm } from './CategoryForm'
import { budgetGroupLabels, budgetGroups } from './categoryAppearance'
import { DeleteCategoryDialog } from './DeleteCategoryDialog'

type Editing = { mode: 'create' } | { mode: 'edit'; category: Category }

type Spending = { totals: Map<string, number>; limits: Map<string, CategoryLimit>; items: CategorySpending[] } | { failure: ApiFailure } | undefined

const collator = new Intl.Collator('pt-BR', { sensitivity: 'base' })

export function CategoriesPage() {
  useDocumentTitle('Categorias')
  const gateway = useExpensesGateway()
  const [month] = useReferenceMonth()
  const [editing, setEditing] = useState<Editing>()
  const [deleting, setDeleting] = useState<Category>()
  const [notice, setNotice] = useState<string>()
  const [actionError, setActionError] = useState<string>()
  const [busyCategory, setBusyCategory] = useState<string>()
  const [focusRequest, setFocusRequest] = useState(0)
  const returnFocus = useRef<HTMLElement | null>(null)
  const headingRef = useRef<HTMLHeadingElement>(null)

  useEffect(() => {
    if (focusRequest === 0) return
    const target = returnFocus.current
    if (target?.isConnected) target.focus()
    else headingRef.current?.focus()
  }, [focusRequest])

  const categories = useApiResource('categories:all', () => gateway.listCategories(true))
  const incomeCategories = useApiResource('categories:income', () => gateway.listCategories(true, 'INCOME'))
  const spendingResource = useApiResource(`category-spending:${month}`, () => gateway.categorySpending(month))
  const spending: Spending = spendingResource.data
    ? { totals: totalsById(spendingResource.data), limits: limitsById(spendingResource.data), items: spendingResource.data }
    : spendingResource.failure
      ? { failure: spendingResource.failure }
      : undefined

  const sorted = [...(categories.data ?? [])].sort((a, b) => collator.compare(a.name, b.name))
  const active = sorted.filter((category) => !category.archived)
  const loadFailure = categories.failure ?? incomeCategories.failure
  const sortedIncome = [...(incomeCategories.data ?? [])].sort((a, b) => collator.compare(a.name, b.name))
  const activeIncome = sortedIncome.filter((category) => !category.archived)
  const archived = [...sorted, ...sortedIncome]
    .filter((category) => category.archived)
    .sort((a, b) => collator.compare(a.name, b.name))

  function startAction(target: HTMLElement) {
    returnFocus.current = target
    setNotice(undefined)
    setActionError(undefined)
  }

  function restoreFocus() {
    setFocusRequest((current) => current + 1)
  }

  function refresh(message: string) {
    setNotice(message)
    setActionError(undefined)
    categories.reload()
    incomeCategories.reload()
    spendingResource.reload()
  }

  async function save(request: CategoryRequest) {
    if (editing?.mode === 'edit') {
      await gateway.updateCategory(editing.category.id, request)
      setEditing(undefined)
      restoreFocus()
      refresh(`Categoria ${request.name} atualizada.`)
    } else {
      await gateway.createCategory(request)
      setEditing(undefined)
      returnFocus.current = null
      restoreFocus()
      refresh(`Categoria ${request.name} criada.`)
    }
  }

  function closeEditingOf(category: Category) {
    if (editing?.mode === 'edit' && editing.category.id === category.id) setEditing(undefined)
  }

  async function setArchived(category: Category, archive: boolean) {
    setBusyCategory(category.id)
    try {
      if (archive) {
        await gateway.archiveCategory(category.id)
        closeEditingOf(category)
        refresh(`Categoria ${category.name} arquivada. ${historyText(category)}`)
      } else {
        await gateway.unarchiveCategory(category.id)
        refresh(`Categoria ${category.name} reativada.`)
      }
      returnFocus.current = null
      restoreFocus()
    } catch (error) {
      setActionError(toFailure(error).message)
      restoreFocus()
    } finally {
      setBusyCategory(undefined)
    }
  }

  function closeDeleting() {
    setDeleting(undefined)
    restoreFocus()
  }

  function rowActions(category: Category) {
    const busy = busyCategory === category.id
    return (
      <div className="flex shrink-0 justify-end gap-1">
        {!category.archived && (
          <IconButton
            label={`Editar ${category.name}`}
            title="Editar"
            onClick={(event) => {
              startAction(event.currentTarget)
              setEditing({ mode: 'edit', category })
            }}
          >
            <Pencil />
          </IconButton>
        )}
        <IconButton
          label={category.archived ? `Reativar ${category.name}` : `Arquivar ${category.name}`}
          title={category.archived ? 'Reativar' : 'Arquivar'}
          disabled={busy}
          onClick={(event) => {
            startAction(event.currentTarget)
            void setArchived(category, !category.archived)
          }}
        >
          {category.archived ? <ArchiveArrowUp /> : <Archive />}
        </IconButton>
        <IconButton
          label={`Excluir ${category.name}`}
          title="Excluir"
          destructive
          disabled={busy}
          onClick={(event) => {
            startAction(event.currentTarget)
            setDeleting(category)
          }}
        >
          <Trash2 />
        </IconButton>
      </div>
    )
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Categorias"
        titleRef={headingRef}
        eyebrow={formatReferenceMonth(month)}
        description="Organize suas categorias de despesa no 50/30/20 e crie as de receita."
        actions={
          <Button
            icon={<Plus aria-hidden="true" />}
            onClick={(event) => {
              startAction(event.currentTarget)
              setEditing({ mode: 'create' })
            }}
          >
            Nova categoria
          </Button>
        }
      />

      <div role="status" className="empty:sr-only">
        {notice && <Alert tone="success">{notice}</Alert>}
      </div>
      <div role="alert" className="empty:sr-only">
        {actionError && <Alert tone="error">{actionError}</Alert>}
      </div>

      {editing && (
        <DetailsModal
          title={editing.mode === 'edit' ? 'Editar categoria' : 'Nova categoria'}
          subtitle={editing.mode === 'edit' ? editing.category.name : 'Organize seus gastos e receitas'}
          wide
          onClose={() => setEditing(undefined)}
        >
          <CategoryForm
            key={editing.mode === 'edit' ? editing.category.id : 'new'}
            category={editing.mode === 'edit' ? editing.category : undefined}
            onSubmit={save}
            onCancel={() => {
              setEditing(undefined)
              restoreFocus()
            }}
          />
        </DetailsModal>
      )}

      {deleting && (
        <DeleteCategoryDialog
          key={deleting.id}
          category={deleting}
          destinations={active.filter((category) => category.id !== deleting.id)}
          onCancel={closeDeleting}
          onArchive={async () => {
            await gateway.archiveCategory(deleting.id)
            closeEditingOf(deleting)
            returnFocus.current = null
            closeDeleting()
            refresh(`Categoria ${deleting.name} arquivada. ${historyText(deleting)}`)
          }}
          onDelete={async (moveExpensesTo) => {
            await gateway.deleteCategory(deleting.id, moveExpensesTo)
            closeEditingOf(deleting)
            returnFocus.current = null
            closeDeleting()
            const target = active.find((category) => category.id === moveExpensesTo)
            refresh(
              target
                ? `Despesas movidas para ${target.name} e categoria ${deleting.name} excluída.`
                : `Categoria ${deleting.name} excluída.`,
            )
          }}
        />
      )}

      {spending && !('failure' in spending) && <LimitsOverview items={spending.items} />}

      {spending && 'failure' in spending && (
        <Card>
          <ErrorMessage failure={spending.failure} onRetry={spendingResource.reload} />
        </Card>
      )}

      {loadFailure ? (
        <Card>
          <ErrorMessage
            failure={loadFailure}
            onRetry={() => {
              categories.reload()
              incomeCategories.reload()
            }}
          />
        </Card>
      ) : categories.data === undefined || incomeCategories.data === undefined ? (
        <CategoriesSkeleton />
      ) : (
        <div
          className={cn('flex flex-col gap-6 transition-opacity duration-300', categories.loading && 'opacity-60')}
          aria-busy={categories.loading || undefined}
        >
          <div className="grid gap-6 lg:grid-cols-2">
            {budgetGroups.map((group) => {
              const items = active.filter((category) => category.budgetGroup === group)
              return (
                <Card key={group} heading={budgetGroupLabels[group]}>
                  {items.length === 0 ? (
                    <p className="text-sm text-muted-foreground">Nenhuma categoria neste grupo.</p>
                  ) : (
                    <CategoryList>
                      {items.map((category) => (
                        <CategoryRow
                          key={category.id}
                          category={category}
                          spending={spending}
                          actions={rowActions(category)}
                        />
                      ))}
                    </CategoryList>
                  )}
                </Card>
              )
            })}
          </div>

          <Card heading="Receitas">
            {activeIncome.length === 0 ? (
              <p className="text-sm text-muted-foreground">Nenhuma categoria de receita.</p>
            ) : (
              <CategoryList>
                {activeIncome.map((category) => (
                  <CategoryRow key={category.id} category={category} spending={spending} actions={rowActions(category)} />
                ))}
              </CategoryList>
            )}
          </Card>

          {archived.length > 0 && (
            <Card className="p-0">
              <details className="group">
                <summary className="flex cursor-pointer list-none items-center justify-between gap-3 rounded-2xl p-5 font-semibold tracking-tight outline-none focus-visible:ring-2 focus-visible:ring-ring [&::-webkit-details-marker]:hidden">
                  Arquivadas ({archived.length})
                  <ChevronDown
                    className="size-5 text-muted-foreground transition-transform duration-200 group-open:rotate-180"
                    aria-hidden="true"
                  />
                </summary>
                <div className="px-5 pb-5">
                  <p className="mb-3 text-sm text-muted-foreground">
                    Categorias arquivadas não aparecem no cadastro de despesas, mas o histórico continua nelas.
                  </p>
                  <CategoryList>
                    {archived.map((category) => (
                      <CategoryRow
                        key={category.id}
                        category={category}
                        spending={spending}
                        actions={rowActions(category)}
                      />
                    ))}
                  </CategoryList>
                </div>
              </details>
            </Card>
          )}
        </div>
      )}
    </div>
  )
}

function historyText(category: Category) {
  return `${category.kind === 'INCOME' ? 'As receitas' : 'As despesas'} dela continuam no histórico.`
}

function totalsById(items: CategorySpending[]): Map<string, number> {
  return new Map(items.map((item) => [item.category.id, item.totalCents]))
}

function limitsById(items: CategorySpending[]): Map<string, CategoryLimit> {
  return new Map(items.flatMap((item) => (item.limit ? [[item.category.id, item.limit] as const] : [])))
}

const limitStatusLabels: Record<CategoryLimit['status'], string> = {
  ON_TRACK: 'Dentro do limite',
  NEAR_LIMIT: 'Perto do limite',
  EXCEEDED: 'Estourou',
}

const limitStatusTone: Record<CategoryLimit['status'], string> = {
  ON_TRACK: 'bg-primary',
  NEAR_LIMIT: 'bg-warning',
  EXCEEDED: 'bg-destructive',
}

function limitPercent(limit: CategoryLimit) {
  return Math.floor(limit.usedBasisPoints / 100)
}

function LimitBar({ limit, name }: { limit: CategoryLimit; name: string }) {
  const percent = limitPercent(limit)
  return (
    <span
      role="progressbar"
      aria-label={`Uso do limite de ${name}`}
      aria-valuemin={0}
      aria-valuemax={100}
      aria-valuenow={Math.min(percent, 100)}
      aria-valuetext={`${percent}% do limite`}
      className="block h-1.5 w-full overflow-hidden rounded-full bg-muted"
    >
      <span
        className={cn('block h-full rounded-full transition-all duration-300', limitStatusTone[limit.status])}
        style={{ width: `${Math.min(percent, 100)}%` }}
      />
    </span>
  )
}

function LimitsOverview({ items }: { items: CategorySpending[] }) {
  const limited = items
    .filter((item): item is CategorySpending & { limit: CategoryLimit } => item.limit !== undefined && !item.category.archived)
    .sort((a, b) => b.limit.usedBasisPoints - a.limit.usedBasisPoints)
  if (limited.length === 0) return null
  const alerts = limited.filter((item) => item.limit.status !== 'ON_TRACK').length
  return (
    <Card heading="Limites do mês">
      <p className="mb-3 text-sm text-muted-foreground">
        {alerts === 0
          ? 'Todas as categorias com limite estão dentro do combinado.'
          : alerts === 1
            ? '1 categoria perto do limite ou acima dele.'
            : `${alerts} categorias perto do limite ou acima dele.`}
      </p>
      <Table
        caption="Uso do limite mensal por categoria"
        rows={limited}
        rowKey={(item) => item.category.id}
        columns={[
          { key: 'category', header: 'Categoria', render: (item) => item.category.name },
          { key: 'spent', header: 'Gasto', align: 'end', render: (item) => formatBrl(item.totalCents) },
          { key: 'limit', header: 'Limite', align: 'end', render: (item) => formatBrl(item.limit.limitCents) },
          {
            key: 'remaining',
            header: 'Restante',
            align: 'end',
            render: (item) =>
              item.limit.remainingCents < 0
                ? `${formatBrl(-item.limit.remainingCents)} acima`
                : formatBrl(item.limit.remainingCents),
          },
          {
            key: 'used',
            header: 'Uso',
            render: (item) => (
              <span className="flex min-w-32 flex-col gap-1">
                <span className="text-xs tabular-nums">
                  {limitPercent(item.limit)}% · {limitStatusLabels[item.limit.status]}
                </span>
                <LimitBar limit={item.limit} name={item.category.name} />
              </span>
            ),
          },
        ]}
      />
    </Card>
  )
}

function CategoryList({ children }: { children: ReactNode }) {
  return <ul className="-mx-2 flex flex-col">{children}</ul>
}

type CategoryRowProps = {
  category: Category
  spending: Spending
  actions: ReactNode
}

function CategoryRow({ category, spending, actions }: CategoryRowProps) {
  const limit =
    category.kind !== 'INCOME' && spending && !('failure' in spending) ? spending.limits.get(category.id) : undefined
  return (
    <li className="flex items-center gap-3 rounded-xl px-2 py-2.5 transition-colors duration-200 hover:bg-secondary/50 max-[340px]:flex-wrap">
      <CategoryBadge icon={category.icon} color={category.color} className={cn(category.archived && 'opacity-60')} />
      <span className="flex min-w-0 flex-1 flex-col max-[340px]:basis-[calc(100%-3.25rem)]">
        <span className="truncate font-medium">{category.name}</span>
        {category.kind === 'INCOME' ? (
          <span className="text-xs text-muted-foreground">Receita</span>
        ) : (
          <SpendingText categoryId={category.id} spending={spending} />
        )}
        {limit && (
          <span className="mt-1.5 flex flex-col gap-1">
            <LimitBar limit={limit} name={category.name} />
            <span className="text-xs tabular-nums text-muted-foreground">{limitText(limit)}</span>
          </span>
        )}
      </span>
      {actions}
    </li>
  )
}

function limitText(limit: CategoryLimit) {
  return limit.status === 'EXCEEDED'
    ? `Estourou o limite de ${formatBrl(limit.limitCents)}`
    : `${limitPercent(limit)}% de ${formatBrl(limit.limitCents)}`
}

function SpendingText({ categoryId, spending }: { categoryId: string; spending: Spending }) {
  if (spending === undefined) {
    return <span className="mt-1 h-3.5 w-28 animate-pulse rounded bg-muted" aria-hidden="true" />
  }
  if ('failure' in spending) {
    return <span className="text-xs text-muted-foreground">Gasto indisponível</span>
  }
  const total = spending.totals.get(categoryId)
  return (
    <span className="text-xs text-muted-foreground tabular-nums">
      {total === undefined || total === 0 ? 'Sem gastos no mês' : `${formatBrl(total)} no mês`}
    </span>
  )
}

type IconButtonProps = {
  label: string
  title: string
  destructive?: boolean
  disabled?: boolean
  onClick: (event: MouseEvent<HTMLButtonElement>) => void
  children: ReactNode
}

function IconButton({ label, title, destructive = false, disabled, onClick, children }: IconButtonProps) {
  return (
    <button
      type="button"
      className={cn(
        'inline-flex size-9 cursor-pointer items-center justify-center rounded-lg text-muted-foreground outline-none transition-all duration-200 max-sm:size-11 [&_svg]:size-4',
        'hover:bg-secondary hover:text-primary active:scale-95 focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background disabled:cursor-wait disabled:opacity-60',
        destructive && 'hover:bg-destructive-soft hover:text-destructive-text',
      )}
      aria-label={label}
      title={title}
      disabled={disabled}
      onClick={onClick}
    >
      {children}
    </button>
  )
}

function CategoriesSkeleton() {
  return (
    <div className="grid gap-6 lg:grid-cols-2" role="status">
      <span className="sr-only">Carregando categorias…</span>
      {budgetGroups.map((group) => (
        <div key={group} className="h-48 animate-pulse rounded-2xl bg-muted" aria-hidden="true" />
      ))}
    </div>
  )
}
