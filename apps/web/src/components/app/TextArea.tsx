import { type ComponentProps, useId } from 'react'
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
      <Textarea {...rest} id={id} aria-invalid={error ? true : undefined} aria-describedby={describedBy(id, error, hint)} />
    </Field>
  )
}
