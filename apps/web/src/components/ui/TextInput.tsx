import { type InputHTMLAttributes, useId } from 'react'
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
        className={[fieldInputClass, className].filter(Boolean).join(' ')}
        aria-invalid={error ? true : undefined}
        aria-describedby={describedBy(id, error, hint)}
      />
    </Field>
  )
}
