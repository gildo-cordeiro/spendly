import type { Category } from '@spendly/api-client'
import { ArrowDownLeft, ArrowUpRight, Plus } from 'lucide-react'
import { useEffect, useId, useRef, useState } from 'react'
import { Button } from '../components/ui'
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
  const toggleRef = useRef<HTMLButtonElement>(null)

  useEffect(() => {
    if (!notice) return
    const timer = setTimeout(() => setNotice(undefined), 5000)
    return () => clearTimeout(timer)
  }, [notice])

  useEffect(() => {
    if (!open) return
    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        setOpen(false)
        toggleRef.current?.focus()
      }
    }
    document.addEventListener('keydown', closeOnEscape)
    return () => document.removeEventListener('keydown', closeOnEscape)
  }, [open])

  function choose(next: Kind) {
    setOpen(false)
    setNotice(undefined)
    setKind(next)
  }

  function closeDialog() {
    setKind(undefined)
    toggleRef.current?.focus()
  }

  function saved(message: string) {
    closeDialog()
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
          ref={toggleRef}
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
      {kind && <QuickAddDialog kind={kind} onClose={closeDialog} onSaved={saved} />}
    </>
  )
}

type QuickAddDialogProps = { kind: Kind; onClose: () => void; onSaved: (message: string) => void }

function QuickAddDialog({ kind, onClose, onSaved }: QuickAddDialogProps) {
  const gateway = useExpensesGateway()
  const [month] = useReferenceMonth()
  const openedId = useId()
  const dialogRef = useRef<HTMLDialogElement>(null)
  const saving = useRef(false)
  const categories = useApiResource<Category[]>(`quick-add:${kind}:${openedId}`, () =>
    gateway.listCategories(false, kind === 'income' ? 'INCOME' : 'EXPENSE'),
  )

  const cards = useApiResource(`quick-add-cards:${openedId}`, () => gateway.listCards())

  useEffect(() => {
    const dialog = dialogRef.current
    if (!dialog || dialog.open) return
    if (typeof dialog.showModal === 'function') dialog.showModal()
    else dialog.setAttribute('open', '')
  }, [])

  async function submit(save: () => Promise<void>, message: string) {
    saving.current = true
    try {
      await save()
    } finally {
      saving.current = false
    }
    onSaved(message)
  }

  let content
  if (categories.failure) {
    content = <ErrorMessage failure={categories.failure} onRetry={categories.reload} />
  } else if (!categories.data) {
    content = <p className="text-sm text-muted-foreground">Carregando categorias…</p>
  } else if (kind === 'income') {
    content = (
      <IncomeForm
        categories={categories.data}
        defaultDate={defaultDateFor(month)}
        onSubmit={(request) => submit(async () => void (await gateway.createIncome(request)), 'Receita cadastrada.')}
        onCancel={onClose}
      />
    )
  } else {
    content = (
      <ExpenseForm
        categories={categories.data}
        cards={cards.data}
        cardsFailed={cards.failure !== undefined}
        defaultDate={defaultDateFor(month)}
        onSubmit={(request) => submit(async () => void (await gateway.createExpense(request)), 'Despesa cadastrada.')}
        onCancel={onClose}
      />
    )
  }

  return (
    <dialog
      ref={dialogRef}
      aria-label={kind === 'income' ? 'Nova receita' : 'Nova despesa'}
      className="m-auto w-full max-w-2xl rounded-2xl border border-border/70 bg-card p-6 text-card-foreground shadow-card backdrop:bg-overlay backdrop:backdrop-blur-[2px]"
      onCancel={(event) => {
        event.preventDefault()
        if (!saving.current) onClose()
      }}
    >
      {content}
    </dialog>
  )
}
