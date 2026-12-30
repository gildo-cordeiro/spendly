import type { Category } from '@spendly/api-client'
import { Trash2 } from 'lucide-react'
import { useEffect, useId, useRef, useState } from 'react'
import { ApiError } from '../../api/apiFailure'
import { Alert, Button, Card, Select } from '../../components/app'
import { toFailure } from '../expenses/useApiResource'

type DeleteCategoryDialogProps = {
  category: Category
  destinations: Category[]
  onCancel: () => void
  onDelete: (moveExpensesTo?: string) => Promise<void>
  onArchive: () => Promise<void>
}

export function DeleteCategoryDialog({ category, destinations, onCancel, onDelete, onArchive }: DeleteCategoryDialogProps) {
  const [inUse, setInUse] = useState(false)
  const [destination, setDestination] = useState('')
  const [destinationError, setDestinationError] = useState<string>()
  const [error, setError] = useState<string>()
  const [busy, setBusy] = useState<'delete' | 'archive'>()
  const cancelRef = useRef<HTMLButtonElement>(null)
  const titleId = useId()
  const textId = useId()
  const income = category.kind === 'INCOME'

  useEffect(() => {
    cancelRef.current?.focus()
  }, [inUse])

  async function run(action: 'delete' | 'archive', task: () => Promise<void>) {
    setBusy(action)
    setError(undefined)
    try {
      await task()
    } catch (failure) {
      setBusy(undefined)
      if (failure instanceof ApiError && failure.failure.kind === 'request' && failure.failure.code === 'CATEGORY_IN_USE') {
        setInUse(true)
      } else {
        setError(toFailure(failure).message)
      }
    }
  }

  function moveAndDelete() {
    if (destination === '') {
      setDestinationError('Escolha para onde vão as despesas.')
      return
    }
    setDestinationError(undefined)
    void run('delete', () => onDelete(destination))
  }

  return (
    <Card
      className="flex animate-in flex-col gap-4 border-destructive/40 p-6 duration-300 fade-in zoom-in-95"
      role="alertdialog"
      aria-labelledby={titleId}
      aria-describedby={textId}
      onKeyDown={(event) => {
        if (event.key === 'Escape' && !busy) onCancel()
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
            Excluir {category.name}?
          </h2>
          <p id={textId} className="text-sm text-muted-foreground">
            {inUse
              ? income
                ? category.archived
                  ? 'Esta categoria tem receitas e já está arquivada, então não pode ser excluída.'
                  : 'Esta categoria tem receitas. Arquive para manter o histórico nela.'
                : category.archived
                ? 'Esta categoria tem despesas. Para excluir, mova as despesas para outra categoria ativa.'
                : 'Esta categoria tem despesas. Arquive para manter o histórico nela, ou mova as despesas para outra categoria ativa e exclua.'
              : 'A categoria será apagada. Essa ação não pode ser desfeita.'}
          </p>
        </div>
      </div>

      {error && (
        <Alert tone="error" role="alert">
          {error}
        </Alert>
      )}

      {inUse &&
        !income &&
        (destinations.length > 0 ? (
          <Select
            label="Mover despesas para"
            placeholder="Selecione"
            options={destinations.map((candidate) => ({ value: candidate.id, label: candidate.name, color: candidate.color }))}
            value={destination}
            onChange={(event) => setDestination(event.target.value)}
            error={destinationError}
          />
        ) : (
          <Alert>Não há outra categoria ativa para receber as despesas.</Alert>
        ))}

      <div className="flex flex-wrap justify-end gap-3">
        <Button ref={cancelRef} variant="secondary" disabled={busy !== undefined} onClick={onCancel}>
          Cancelar
        </Button>
        {inUse ? (
          <>
            {!category.archived && (
              <Button
                variant="secondary"
                loading={busy === 'archive'}
                disabled={busy === 'delete'}
                onClick={() => void run('archive', onArchive)}
              >
                Arquivar
              </Button>
            )}
            {!income && destinations.length > 0 && (
              <Button
                variant="destructive"
                loading={busy === 'delete'}
                disabled={busy === 'archive'}
                onClick={moveAndDelete}
              >
                Mover e excluir
              </Button>
            )}
          </>
        ) : (
          <Button variant="destructive" loading={busy === 'delete'} onClick={() => void run('delete', () => onDelete())}>
            Excluir categoria
          </Button>
        )}
      </div>
    </Card>
  )
}
