import { ChevronDown } from 'lucide-react'
import { type SelectHTMLAttributes, useId } from 'react'
import { cn } from '../../lib/cn'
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
    <Field
      id={id}
      label={label}
      error={error}
      hint={hint}
      suffix={
        <ChevronDown
          className="pointer-events-none absolute right-3.5 size-4 text-muted-foreground"
          aria-hidden="true"
        />
      }
    >
      <select
        {...rest}
        id={id}
        className={cn(fieldInputClass, '-mr-3.5 cursor-pointer appearance-none pr-10', className)}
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
