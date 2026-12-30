import type { ReactNode } from 'react'
import { Label } from '@/components/ui/label'
import { cn } from '@/lib/utils'

type FieldProps = {
  id: string
  label: string
  error?: string
  hint?: string
  prefix?: string
  children: ReactNode
}

/** Moldura comum dos campos: rótulo do shadcn, controle, dica e erro ligados por id. */
export function Field({ id, label, error, hint, prefix, children }: FieldProps) {
  return (
    <div className="flex flex-col gap-1.5">
      <Label htmlFor={id}>{label}</Label>
      <div className="relative">
        {prefix && (
          <span
            className="pointer-events-none absolute inset-y-0 left-3 flex items-center text-sm font-medium text-muted-foreground"
            aria-hidden="true"
          >
            {prefix}
          </span>
        )}
        {children}
      </div>
      {hint && !error && (
        <span id={`${id}-hint`} className="text-xs text-muted-foreground">
          {hint}
        </span>
      )}
      {error && (
        <span id={`${id}-error`} className={cn('text-xs font-medium text-destructive-text')}>
          {error}
        </span>
      )}
    </div>
  )
}
