import { type ComponentProps, useId } from 'react'
import { Input } from '@/components/ui/input'
import { Field } from './Field'
import { describedBy } from './fieldParts'

type TextInputProps = Omit<ComponentProps<'input'>, 'id'> & {
  label: string
  error?: string
  hint?: string
}

export function TextInput({ label, error, hint, ...rest }: TextInputProps) {
  const id = useId()
  return (
    <Field id={id} label={label} error={error} hint={hint}>
      <Input {...rest} id={id} aria-invalid={error ? true : undefined} aria-describedby={describedBy(id, error, hint)} />
    </Field>
  )
}
