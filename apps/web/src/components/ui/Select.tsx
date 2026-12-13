import { type SelectHTMLAttributes, useId } from 'react'
import { Field } from './Field'
import { describedBy, fieldInputClass } from './fieldParts'

export type SelectOption = { value: string; label: string }

type SelectProps = Omit<SelectHTMLAttributes<HTMLSelectElement>, 'id'> & {
  label: string
  options: SelectOption[]
  placeholder?: string
  error?: string
  hint?: string
}

export function Select({ label, options, placeholder, error, hint, className, ...rest }: SelectProps) {
  const id = useId()
  return (
    <Field id={id} label={label} error={error} hint={hint}>
      <select
        {...rest}
        id={id}
        className={[fieldInputClass, className].filter(Boolean).join(' ')}
        aria-invalid={error ? true : undefined}
        aria-describedby={describedBy(id, error, hint)}
      >
        {placeholder && <option value="">{placeholder}</option>}
        {options.map((option) => (
          <option key={option.value} value={option.value}>
            {option.label}
          </option>
        ))}
      </select>
    </Field>
  )
}
