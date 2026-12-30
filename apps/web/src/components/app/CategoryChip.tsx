import type { ReactNode } from 'react'
import { cn } from '../../lib/utils'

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
      className={cn(
        'inline-flex h-11 cursor-pointer items-center gap-2 rounded-full border border-border bg-card px-4 text-sm',
        'transition-all duration-200 outline-none hover:border-lilac focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background',
        selected && 'border-lilac bg-secondary font-semibold text-foreground shadow-xs',
      )}
      aria-pressed={selected}
      onClick={() => onToggle?.(!selected)}
    >
      {icon}
      {label}
    </button>
  )
}
