import { CalendarDays, ChevronLeft, ChevronRight } from 'lucide-react'
import { useEffect, useId, useRef, useState } from 'react'
import { cn } from '../../lib/utils'
import {
  type ReferenceMonth,
  addMonths,
  currentReferenceMonth,
  formatReferenceMonth,
  referenceMonthOf,
  referenceMonthParts,
} from '../../lib/referenceMonth'

type MonthPickerProps = {
  value: ReferenceMonth
  onChange: (month: ReferenceMonth) => void
  min?: ReferenceMonth
  max?: ReferenceMonth
}

const focusRing =
  'outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background'

const arrowClass = cn(
  'inline-flex size-11 cursor-pointer items-center justify-center rounded-full text-primary transition-all duration-200 hover:bg-secondary active:scale-95 disabled:cursor-not-allowed disabled:text-border disabled:hover:bg-transparent',
  focusRing,
)

const shortMonth = new Intl.DateTimeFormat('pt-BR', { month: 'short', timeZone: 'UTC' })
const monthNumbers = Array.from({ length: 12 }, (_, index) => index + 1)

function shortMonthName(month: number): string {
  const name = shortMonth.format(new Date(Date.UTC(2000, month - 1, 1))).replace('.', '')
  return `${name.charAt(0).toUpperCase()}${name.slice(1)}`
}

/**
 * Seletor de mês e ano (`YYYY-MM`): setas para o mês anterior e o próximo, e o nome do mês abre
 * uma grade para pular direto para qualquer mês e ano.
 */
export function MonthPicker({ value, onChange, min, max }: MonthPickerProps) {
  const [open, setOpen] = useState(false)
  const [viewYear, setViewYear] = useState(() => referenceMonthParts(value)[0])
  const containerRef = useRef<HTMLDivElement>(null)
  const triggerRef = useRef<HTMLButtonElement>(null)
  const selectedRef = useRef<HTMLButtonElement>(null)
  const dialogId = useId()

  const inRange = (month: ReferenceMonth) => (min === undefined || month >= min) && (max === undefined || month <= max)
  const canGoBack = min === undefined || value > min
  const canGoForward = max === undefined || value < max
  const today = currentReferenceMonth()

  useEffect(() => {
    if (!open) return
    selectedRef.current?.focus()
    const closeOnOutsidePointer = (event: PointerEvent) => {
      if (event.target instanceof Node && !containerRef.current?.contains(event.target)) setOpen(false)
    }
    document.addEventListener('pointerdown', closeOnOutsidePointer)
    return () => document.removeEventListener('pointerdown', closeOnOutsidePointer)
  }, [open])

  function toggle() {
    if (!open) setViewYear(referenceMonthParts(value)[0])
    setOpen(!open)
  }

  function choose(month: ReferenceMonth) {
    onChange(month)
    setOpen(false)
    triggerRef.current?.focus()
  }

  return (
    <div ref={containerRef} className="relative">
      <span className="sr-only" aria-live="polite">
        {formatReferenceMonth(value)}
      </span>
      <div
        className="inline-flex items-center rounded-full border border-border/80 bg-card/80 shadow-xs backdrop-blur"
        role="group"
        aria-label="Mês de referência"
      >
        <button
          type="button"
          className={arrowClass}
          aria-label="Mês anterior"
          disabled={!canGoBack}
          onClick={() => onChange(addMonths(value, -1))}
        >
          <ChevronLeft className="size-5" aria-hidden="true" />
        </button>
        <button
          ref={triggerRef}
          type="button"
          className={cn(
            'inline-flex h-9 min-w-38 cursor-pointer items-center justify-center gap-2 overflow-hidden rounded-full px-3 text-sm font-semibold transition-colors duration-200 hover:bg-secondary',
            open && 'bg-secondary',
            focusRing,
          )}
          aria-haspopup="dialog"
          aria-expanded={open}
          aria-controls={open ? dialogId : undefined}
          onClick={toggle}
        >
          <CalendarDays className="size-4 shrink-0 text-primary" aria-hidden="true" />
          <span className="sr-only">Escolher mês. Mês selecionado: </span>
          <span key={value} className="block animate-in duration-300 fade-in slide-in-from-bottom-1">
            {formatReferenceMonth(value)}
          </span>
        </button>
        <button
          type="button"
          className={arrowClass}
          aria-label="Próximo mês"
          disabled={!canGoForward}
          onClick={() => onChange(addMonths(value, 1))}
        >
          <ChevronRight className="size-5" aria-hidden="true" />
        </button>
      </div>

      {open && (
        <div
          id={dialogId}
          role="dialog"
          aria-label="Escolher mês e ano"
          tabIndex={-1}
          className="absolute top-full left-1/2 z-50 mt-2 w-72 -translate-x-1/2 animate-in rounded-2xl border border-border/70 bg-card p-3 text-card-foreground shadow-float outline-none duration-200 fade-in zoom-in-95"
          onKeyDown={(event) => {
            if (event.key === 'Escape') {
              event.stopPropagation()
              setOpen(false)
              triggerRef.current?.focus()
            }
          }}
          onBlur={(event) => {
            if (!(event.relatedTarget instanceof Node) || !event.currentTarget.contains(event.relatedTarget)) setOpen(false)
          }}
        >
          <div className="flex items-center justify-between">
            <button
              type="button"
              className={arrowClass}
              aria-label="Ano anterior"
              disabled={min !== undefined && referenceMonthOf(viewYear - 1, 12) < min}
              onClick={() => setViewYear(viewYear - 1)}
            >
              <ChevronLeft className="size-5" aria-hidden="true" />
            </button>
            <span className="text-base font-semibold tabular-nums" aria-live="polite">
              {viewYear}
            </span>
            <button
              type="button"
              className={arrowClass}
              aria-label="Próximo ano"
              disabled={max !== undefined && referenceMonthOf(viewYear + 1, 1) > max}
              onClick={() => setViewYear(viewYear + 1)}
            >
              <ChevronRight className="size-5" aria-hidden="true" />
            </button>
          </div>
          <div className="mt-2 grid grid-cols-3 gap-1.5">
            {monthNumbers.map((number) => {
              const candidate = referenceMonthOf(viewYear, number)
              const selected = candidate === value
              return (
                <button
                  key={candidate}
                  ref={selected ? selectedRef : undefined}
                  type="button"
                  className={cn(
                    'h-11 cursor-pointer rounded-xl text-sm font-medium transition-all duration-200 hover:bg-secondary active:scale-95 disabled:cursor-not-allowed disabled:opacity-40 disabled:hover:bg-transparent',
                    selected && 'bg-primary font-semibold text-primary-foreground shadow-md shadow-primary/25 hover:bg-primary-strong',
                    !selected && candidate === today && 'ring-1 ring-lilac ring-inset',
                    focusRing,
                  )}
                  aria-label={formatReferenceMonth(candidate)}
                  aria-pressed={selected}
                  disabled={!inRange(candidate)}
                  onClick={() => choose(candidate)}
                >
                  {shortMonthName(number)}
                </button>
              )
            })}
          </div>
          {value !== today && inRange(today) && (
            <button
              type="button"
              className={cn(
                'mt-2 h-10 w-full cursor-pointer rounded-xl text-sm font-semibold text-primary-strong transition-colors duration-200 hover:bg-secondary',
                focusRing,
              )}
              onClick={() => choose(today)}
            >
              Ir para o mês atual
            </button>
          )}
        </div>
      )}
    </div>
  )
}
