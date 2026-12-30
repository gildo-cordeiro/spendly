import { useId } from 'react'
import { Select as ShadcnSelect, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { cn } from '@/lib/utils'
import { Field } from './Field'
import { describedBy } from './fieldParts'

export type SelectOption = { value: string; label: string; color?: string }

export type SelectChange = { target: { value: string } }

type SelectProps = {
  label: string
  options: SelectOption[]
  placeholder?: string
  error?: string
  hint?: string
  value?: string
  onChange?: (event: SelectChange) => void
  disabled?: boolean
  name?: string
  className?: string
}

const EMPTY = '__empty__'

function OptionLabel({ option }: { option: SelectOption }) {
  return (
    <>
      {option.color && (
        <span className="size-2.5 shrink-0 rounded-full" style={{ backgroundColor: option.color }} aria-hidden="true" />
      )}
      <span className="truncate">{option.label}</span>
    </>
  )
}

export function Select({ label, options, placeholder, error, hint, value, onChange, disabled, name, className }: SelectProps) {
  const id = useId()
  const selected = options.find((option) => option.value === value)

  return (
    <Field id={id} label={label} error={error} hint={hint}>
      <ShadcnSelect
        value={value}
        onValueChange={(next) => onChange?.({ target: { value: next === EMPTY ? '' : next } })}
        disabled={disabled}
        name={name}
      >
        <SelectTrigger
          id={id}
          className={cn('h-11 w-full rounded-xl px-3.5 data-[size=default]:h-11', className)}
          aria-invalid={error ? true : undefined}
          aria-describedby={describedBy(id, error, hint)}
        >
          {selected ? (
            <span className="flex min-w-0 flex-1 items-center gap-2">
              <OptionLabel option={selected} />
            </span>
          ) : (
            <SelectValue placeholder={placeholder} />
          )}
        </SelectTrigger>
        <SelectContent position="popper">
          {placeholder && (
            <SelectItem value={EMPTY} data-value="" className="text-muted-foreground">
              {placeholder}
            </SelectItem>
          )}
          {options.map((option) => (
            <SelectItem key={option.value} value={option.value} data-value={option.value}>
              <OptionLabel option={option} />
            </SelectItem>
          ))}
        </SelectContent>
      </ShadcnSelect>
    </Field>
  )
}
