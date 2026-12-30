import { Repeat } from 'lucide-react'
import { useEffect, useId, useRef } from 'react'
import { Button, Card } from '../../components/app'

export type RecurringChoice = 'THIS' | 'THIS_AND_FOLLOWING'

type RecurringScopeDialogProps = {
  noun: 'despesa' | 'receita'
  busy?: boolean
  onChoose: (choice: RecurringChoice) => void
  onCancel: () => void
}

export function RecurringScopeDialog({ noun, busy = false, onChoose, onCancel }: RecurringScopeDialogProps) {
  const titleId = useId()
  const textId = useId()
  const firstRef = useRef<HTMLButtonElement>(null)

  useEffect(() => {
    firstRef.current?.focus()
  }, [])

  return (
    <Card
      className="flex animate-in flex-col gap-4 p-6 duration-300 fade-in zoom-in-95"
      role="alertdialog"
      aria-labelledby={titleId}
      aria-describedby={textId}
      onKeyDown={(event) => {
        if (event.key === 'Escape' && !busy) onCancel()
      }}
    >
      <div className="flex items-start gap-3">
        <span className="grid size-10 shrink-0 place-items-center rounded-xl bg-secondary text-primary" aria-hidden="true">
          <Repeat className="size-5" />
        </span>
        <div className="flex flex-col gap-1">
          <h2 id={titleId} className="text-lg font-semibold tracking-tight">
            Editar {noun} fixa
          </h2>
          <p id={textId} className="text-sm text-muted-foreground">
            A alteração vale só para este mês ou também para os meses seguintes? Os meses anteriores não mudam.
          </p>
        </div>
      </div>
      <div className="flex flex-wrap justify-end gap-3">
        <Button variant="secondary" disabled={busy} onClick={onCancel}>
          Cancelar
        </Button>
        <Button ref={firstRef} variant="secondary" disabled={busy} onClick={() => onChoose('THIS')}>
          Só esta
        </Button>
        <Button loading={busy} onClick={() => onChoose('THIS_AND_FOLLOWING')}>
          Esta e as seguintes
        </Button>
      </div>
    </Card>
  )
}
