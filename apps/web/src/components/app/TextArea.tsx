import { type ComponentProps, useId } from 'react'
import { cn } from '@/lib/utils'
import { Textarea } from '@/components/ui/textarea'
import { Field } from './Field'
import { describedBy } from './fieldParts'

type TextAreaProps = Omit<ComponentProps<'textarea'>, 'id'> & {
  label: string
  error?: string
  hint?: string
}

export function TextArea({ label, error, hint, ...rest }: TextAreaProps) {
  const id = useId()
  return (
    <Field id={id} label={label} error={error} hint={hint}>
      <Textarea {...rest} className={cn('min-h-20 rounded-xl px-3.5', rest.className)} id={id} aria-invalid={error ? true : undefined} aria-describedby={describedBy(id, error, hint)} />
    </Field>
  )
}
