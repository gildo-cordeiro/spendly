import type { Category, ExpenseRequest, IncomeRequest } from '@spendly/api-client'
import { ArrowDownLeft, ArrowUpRight, Plus } from 'lucide-react'
import { useEffect, useState } from 'react'
import { Button, Card } from '../components/ui'
import { cn } from '../lib/cn'
import { todayIsoDate } from '../lib/dates'
import { ErrorMessage } from '../pages/ErrorMessage'
import { ExpenseForm } from '../pages/expenses/ExpenseForm'
import { useExpensesGateway } from '../pages/expenses/expensesGateway'
import { useApiResource } from '../pages/expenses/useApiResource'
import { IncomeForm } from '../pages/incomes/IncomeForm'
import { useReferenceMonth } from './useReferenceMonth'

type Kind = 'expense' | 'income'

type QuickAddProps = { onSaved: () => void }

function defaultDateFor(month: string): string {
  const today = todayIsoDate()
  return today.startsWith(month) ? today : `${month}-01`
}

export function QuickAdd({ onSaved }: QuickAddProps) {
  const [open, setOpen] = useState(false)
  const [kind, setKind] = useState<Kind>()
  const [notice, setNotice] = useState<string>()

  useEffect(() => {
    if (!open) return
    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key === 'Escape') setOpen(false)
    }
    document.addEventListener('keydown', closeOnEscape)
    return () => document.removeEventListener('keydown', closeOnEscape)
  }, [open])

  function choose(next: Kind) {
    setOpen(false)
    setNotice(undefined)
    setKind(next)
  }

  function saved(message: string) {
    setKind(undefined)
    setNotice(message)
    onSaved()
  }

  return (
    <>
      <div className="fixed right-4 bottom-4 z-30 flex flex-col items-end gap-3 desk:right-8 desk:bottom-8">
        <div role="status" className="empty:hidden">
          {notice && (
            <p className="rounded-xl border border-border bg-card px-4 py-2 text-sm shadow-float">{notice}</p>
          )}
        </div>
        <div
          className={cn(
            'flex flex-col items-end gap-3 transition-all duration-200 motion-reduce:transition-none',
            open ? 'translate-y-0 opacity-100' : 'pointer-events-none invisible translate-y-2 opacity-0',
          )}
        >
          <Button icon={<ArrowDownLeft aria-hidden="true" />} onClick={() => choose('income')} tabIndex={open ? 0 : -1}>
            Receita
          </Button>
          <Button icon={<ArrowUpRight aria-hidden="true" />} onClick={() => choose('expense')} tabIndex={open ? 0 : -1}>
            Despesa
          </Button>
        </div>
        <button
          type="button"
          aria-label={open ? 'Fechar' : 'Adicionar'}
          aria-expanded={open}
          className="inline-flex size-14 cursor-pointer items-center justify-center rounded-full bg-primary text-primary-foreground shadow-float outline-none transition-transform duration-200 hover:scale-105 focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background motion-reduce:transition-none"
          onClick={() => setOpen((current) => !current)}
        >
          <Plus
            className={cn('size-6 transition-transform duration-200 motion-reduce:transition-none', open && 'rotate-45')}
            aria-hidden="true"
          />
        </button>
      </div>
      {kind && <QuickAddDialog kind={kind} onClose={() => setKind(undefined)} onSaved={saved} />}
    </>
  )
}

type QuickAddDialogProps = { kind: Kind; onClose: () => void; onSaved: (message: string) => void }

function QuickAddDialog({ kind, onClose, onSaved }: QuickAddDialogProps) {
  const gateway = useExpensesGateway()
  const [month] = useReferenceMonth()
  const categories = useApiResource<Category[]>(`quick-add:${kind}`, () =>
    gateway.listCategories(false, kind === 'income' ? 'INCOME' : 'EXPENSE'),
  )

  useEffect(() => {
    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key === 'Escape') onClose()
    }
    document.addEventListener('keydown', closeOnEscape)
    return () => document.removeEventListener('keydown', closeOnEscape)
  }, [onClose])

  async function saveExpense(request: ExpenseRequest) {
    await gateway.createExpense(request)
    onSaved('Despesa cadastrada.')
  }

  async function saveIncome(request: IncomeRequest) {
    await gateway.createIncome(request)
    onSaved('Receita cadastrada.')
  }

  let content
  if (categories.failure) {
    content = <ErrorMessage failure={categories.failure} onRetry={categories.reload} />
  } else if (!categories.data) {
    content = <p className="text-sm text-muted-foreground">Carregando categorias…</p>
  } else if (kind === 'income') {
    content = (
      <IncomeForm categories={categories.data} defaultDate={defaultDateFor(month)} onSubmit={saveIncome} onCancel={onClose} />
    )
  } else {
    content = (
      <ExpenseForm categories={categories.data} defaultDate={defaultDateFor(month)} onSubmit={saveExpense} onCancel={onClose} />
    )
  }

  return (
    <div className="fixed inset-0 z-50 flex items-start justify-center overflow-y-auto bg-overlay p-4 backdrop-blur-[2px] desk:items-center">
      <Card className="w-full max-w-2xl p-6" role="dialog" aria-modal="true" aria-label={kind === 'income' ? 'Nova receita' : 'Nova despesa'}>
        {content}
      </Card>
    </div>
  )
}
