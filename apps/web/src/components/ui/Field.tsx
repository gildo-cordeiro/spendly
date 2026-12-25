import type { ReactNode } from 'react'
import { cn } from '../../lib/cn'

type FieldProps = {
  id: string
  label: string
  error?: string
  hint?: string
  prefix?: string
  suffix?: ReactNode
  multiline?: boolean
  children: ReactNode
}

/** Moldura comum dos campos: rótulo, contorno, prefixo, dica e erro ligados por id. */
export function Field({ id, label, error, hint, prefix, suffix, multiline, children }: FieldProps) {
  return (
    <div className="flex flex-col gap-1.5">
      <label className="text-sm font-medium text-foreground" htmlFor={id}>
        {label}
      </label>
      <div
        className={cn(
          'relative flex gap-2 rounded-xl border border-input bg-card px-3.5 shadow-xs',
          'transition-[border-color,box-shadow] duration-200 hover:border-accent',
          'focus-within:border-primary focus-within:ring-[3px] focus-within:ring-primary/20',
          multiline ? 'items-start' : 'h-11 items-center',
          error && 'border-destructive focus-within:border-destructive focus-within:ring-destructive/20',
        )}
      >
        {prefix && (
          <span className="text-sm font-medium text-muted-foreground" aria-hidden="true">
            {prefix}
          </span>
        )}
        {children}
        {suffix}
      </div>
      {hint && !error && (
        <span id={`${id}-hint`} className="text-xs text-muted-foreground">
          {hint}
        </span>
      )}
      {error && (
        <span id={`${id}-error`} className="text-xs font-medium text-destructive-text">
          {error}
        </span>
      )}
    </div>
  )
}
