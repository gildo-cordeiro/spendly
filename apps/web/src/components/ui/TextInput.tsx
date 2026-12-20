import { type InputHTMLAttributes, useId } from 'react'
import { cn } from '../../lib/cn'
import { Field } from './Field'
import { describedBy, fieldInputClass } from './fieldParts'

type TextInputProps = Omit<InputHTMLAttributes<HTMLInputElement>, 'id'> & {
  label: string
  error?: string
  hint?: string
}

export function TextInput({ label, error, hint, className, ...rest }: TextInputProps) {
  const id = useId()
  return (
    <Field id={id} label={label} error={error} hint={hint}>
      <input
        {...rest}
        id={id}
        className={cn(fieldInputClass, className)}
        aria-invalid={error ? true : undefined}
        aria-describedby={describedBy(id, error, hint)}
      />
    </Field>
  )
}
