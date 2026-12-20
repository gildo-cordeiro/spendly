import type { RecurringExpense, RecurringExpenseRequest } from '@spendly/api-client'
import { Plus } from 'lucide-react'
import { type ReactNode, useState } from 'react'
import { Alert, Button, Card } from '../../components/ui'
import { formatBrl } from '../../lib/money'
import { cn } from '../../lib/cn'
import { useDocumentTitle } from '../auth/useDocumentTitle'
import { ErrorMessage } from '../ErrorMessage'
import { useExpensesGateway } from '../expenses/expensesGateway'
import { toFailure, useApiResource } from '../expenses/useApiResource'
import { PageHeader } from '../PageHeader'
import { RecurringForm } from './RecurringForm'
import { useRecurringGateway } from './recurringGateway'

export function RecurringPage() {
  useDocumentTitle('Despesas fixas')
  const gateway = useRecurringGateway()
  const expenses = useExpensesGateway()
  const [includeInactive, setIncludeInactive] = useState(false)
  const [creating, setCreating] = useState(false)
  const [editing, setEditing] = useState<string>()
  const [notice, setNotice] = useState<{ tone: 'success' | 'error'; text: string }>()
  const [busy, setBusy] = useState(false)
  const resource = useApiResource(`recurring:${includeInactive}`, () => gateway.list(includeInactive))
  const categories = useApiResource('recurring-categories', () => expenses.listCategories(false))

  async function run(action: () => Promise<unknown>, successMessage: string): Promise<boolean> {
    setBusy(true)
    setNotice(undefined)
    try {
      await action()
      setNotice({ tone: 'success', text: successMessage })
      resource.reload()
      return true
    } catch (error) {
      setNotice({ tone: 'error', text: toFailure(error).message })
      return false
    } finally {
      setBusy(false)
    }
  }

  async function create(values: RecurringExpenseRequest) {
    if (await run(() => gateway.create(values), 'Despesa fixa criada.')) setCreating(false)
  }

  async function update(item: RecurringExpense, values: RecurringExpenseRequest) {
    if (await run(() => gateway.update(item.id, values), 'Despesa fixa atualizada.')) setEditing(undefined)
  }

  const items = resource.data
  const categoryList = categories.data ?? []
  let content: ReactNode
  if (resource.failure) {
    content = (
      <Card>
        <ErrorMessage failure={resource.failure} onRetry={resource.reload} />
      </Card>
    )
  } else if (!items) {
    content = <p className="text-sm text-muted-foreground">Carregando despesas fixas…</p>
  } else if (items.length === 0) {
    content = (
      <Card className="py-8 text-center text-sm text-muted-foreground">
        Nenhuma despesa fixa por aqui. Cadastre o aluguel, a internet e o que se repete todo mês.
      </Card>
    )
  } else {
    content = (
      <ul className="flex flex-col gap-4" aria-busy={resource.loading || undefined}>
        {items.map((item) => (
          <li key={item.id}>
            {editing === item.id ? (
              <RecurringForm
                initial={{
                  description: item.description,
                  amountCents: item.amountCents,
                  categoryId: item.category.id,
                  dayOfMonth: item.dayOfMonth,
                }}
                categories={categoryList}
                busy={busy}
                onSave={(values) => update(item, values)}
                onCancel={() => setEditing(undefined)}
              />
            ) : (
              <Card className={cn('flex flex-wrap items-center justify-between gap-3', !item.active && 'opacity-60')}>
                <span className="flex min-w-0 flex-col">
                  <span className="truncate font-medium">
                    {item.description}
                    {!item.active && <span className="font-normal text-muted-foreground"> (desativada)</span>}
                  </span>
                  <span className="text-xs text-muted-foreground">
                    {item.category.name} · todo dia {item.dayOfMonth}
                  </span>
                </span>
                <span className="flex items-center gap-3">
                  <span className="font-semibold tabular-nums">{formatBrl(item.amountCents)}</span>
                  <Button variant="secondary" size="sm" disabled={busy} onClick={() => setEditing(item.id)}>
                    Editar
                  </Button>
                  <Button
                    variant="secondary"
                    size="sm"
                    disabled={busy}
                    onClick={() =>
                      run(
                        () => (item.active ? gateway.deactivate(item.id) : gateway.activate(item.id)),
                        item.active ? 'Despesa fixa desativada.' : 'Despesa fixa reativada.',
                      )
                    }
                  >
                    {item.active ? 'Desativar' : 'Reativar'}
                  </Button>
                </span>
              </Card>
            )}
          </li>
        ))}
      </ul>
    )
  }

  return (
    <div className="flex flex-col gap-6">
      <PageHeader
        title="Despesas fixas"
        description="O que se repete todo mês. Entram na previsão de compromissos do mês seguinte, pelo valor integral."
        actions={
          <Button icon={<Plus aria-hidden="true" />} onClick={() => setCreating(true)} disabled={creating}>
            Nova despesa fixa
          </Button>
        }
      />
      {notice && (
        <Alert tone={notice.tone} role={notice.tone === 'error' ? 'alert' : 'status'}>
          {notice.text}
        </Alert>
      )}
      {creating && (
        <RecurringForm categories={categoryList} busy={busy} onSave={create} onCancel={() => setCreating(false)} />
      )}
      <label className="flex cursor-pointer items-center gap-3 text-sm">
        <input
          type="checkbox"
          className="size-4 accent-primary"
          checked={includeInactive}
          onChange={(event) => setIncludeInactive(event.target.checked)}
        />
        Mostrar desativadas
      </label>
      {content}
    </div>
  )
}
