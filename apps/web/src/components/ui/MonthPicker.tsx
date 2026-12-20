import { ChevronLeft, ChevronRight } from 'lucide-react'
import { type ReferenceMonth, addMonths, formatReferenceMonth } from '../../lib/referenceMonth'

type MonthPickerProps = {
  value: ReferenceMonth
  onChange: (month: ReferenceMonth) => void
  min?: ReferenceMonth
  max?: ReferenceMonth
}

const arrowClass =
  'inline-flex size-11 cursor-pointer items-center justify-center rounded-full text-primary outline-none transition-all duration-200 hover:bg-secondary active:scale-95 focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background disabled:cursor-not-allowed disabled:text-border disabled:hover:bg-transparent'

/** Seletor de mês e ano (`YYYY-MM`) com botões para o mês anterior e o próximo. */
export function MonthPicker({ value, onChange, min, max }: MonthPickerProps) {
  const canGoBack = min === undefined || value > min
  const canGoForward = max === undefined || value < max
  return (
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
      <span className="min-w-38 overflow-hidden text-center text-sm font-semibold" aria-live="polite">
        <span key={value} className="block animate-in duration-300 fade-in slide-in-from-bottom-1">
          {formatReferenceMonth(value)}
        </span>
      </span>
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
  )
}
