import type { ReactNode } from 'react'
import { cn } from '../../lib/cn'

type SwitchProps = {
  label: ReactNode
  description?: ReactNode
  checked: boolean
  onChange: (checked: boolean) => void
  disabled?: boolean
  bordered?: boolean
  className?: string
}

export function Switch({ label, description, checked, onChange, disabled, bordered, className }: SwitchProps) {
  return (
    <label
      className={cn(
        'flex items-start gap-3 text-sm',
        disabled ? 'cursor-not-allowed opacity-60' : 'cursor-pointer',
        bordered && 'rounded-xl border border-border/70 p-3',
        className,
      )}
    >
      <input
        type="checkbox"
        role="switch"
        className="peer sr-only"
        checked={checked}
        disabled={disabled}
        onChange={(event) => onChange(event.target.checked)}
      />
      <span
        aria-hidden="true"
        className={cn(
          'relative mt-px h-6 w-10 shrink-0 rounded-full bg-muted-foreground/40 transition-colors',
          'after:absolute after:left-[3px] after:top-[3px] after:size-[18px] after:rounded-full after:bg-white after:shadow-sm after:transition-transform',
          'peer-checked:bg-primary peer-checked:after:translate-x-4',
          'peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-ring',
          'motion-reduce:transition-none motion-reduce:after:transition-none',
        )}
      />
      <span className="flex flex-col pt-0.5">
        <span className={description ? 'font-medium' : undefined}>{label}</span>
        {description && <span className="text-xs text-muted-foreground">{description}</span>}
      </span>
    </label>
  )
}
