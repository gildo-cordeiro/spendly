import type { ReactNode } from 'react'
import styles from './CategoryChip.module.css'

type CategoryChipProps = {
  label: string
  selected?: boolean
  onToggle?: (selected: boolean) => void
  icon?: ReactNode
}

/** Chip de categoria para filtros e formulários; a seleção é anunciada por `aria-pressed`. */
export function CategoryChip({ label, selected = false, onToggle, icon }: CategoryChipProps) {
  return (
    <button
      type="button"
      className={[styles.chip, selected && styles.selected].filter(Boolean).join(' ')}
      aria-pressed={selected}
      onClick={() => onToggle?.(!selected)}
    >
      {icon}
      {label}
    </button>
  )
}
