import { type ReferenceMonth, addMonths, formatReferenceMonth } from '../../lib/referenceMonth'
import styles from './MonthPicker.module.css'

type MonthPickerProps = {
  value: ReferenceMonth
  onChange: (month: ReferenceMonth) => void
  min?: ReferenceMonth
  max?: ReferenceMonth
}

/** Seletor de mês e ano (`YYYY-MM`) com botões para o mês anterior e o próximo. */
export function MonthPicker({ value, onChange, min, max }: MonthPickerProps) {
  const canGoBack = min === undefined || value > min
  const canGoForward = max === undefined || value < max
  return (
    <div className={styles.picker} role="group" aria-label="Mês de referência">
      <button
        type="button"
        className={styles.arrow}
        aria-label="Mês anterior"
        disabled={!canGoBack}
        onClick={() => onChange(addMonths(value, -1))}
      >
        ‹
      </button>
      <span className={styles.label} aria-live="polite">
        {formatReferenceMonth(value)}
      </span>
      <button
        type="button"
        className={styles.arrow}
        aria-label="Próximo mês"
        disabled={!canGoForward}
        onClick={() => onChange(addMonths(value, 1))}
      >
        ›
      </button>
    </div>
  )
}
