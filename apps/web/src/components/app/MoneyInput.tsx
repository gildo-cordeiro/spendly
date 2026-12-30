import { useId } from 'react'
import { Input } from '@/components/ui/input'
import { formatCents, parseCents } from '../../lib/money'
import { Field } from './Field'
import { describedBy } from './fieldParts'

type MoneyInputProps = {
  label: string
  valueCents: number | null
  onChange: (cents: number | null) => void
  error?: string
  hint?: string
  disabled?: boolean
  required?: boolean
  name?: string
}

/**
 * Campo de valor em reais. O usuário digita só números e o valor é tratado em centavos:
 * digitar 1, 2, 3, 4 mostra "12,34" e informa 1234.
 */
export function MoneyInput({ label, valueCents, onChange, error, hint, disabled, required, name }: MoneyInputProps) {
  const id = useId()
  return (
    <Field id={id} label={label} error={error} hint={hint} prefix="R$">
      <Input
        id={id}
        name={name}
        className="h-11 rounded-xl pl-9"
        inputMode="numeric"
        autoComplete="off"
        placeholder="0,00"
        value={valueCents === null ? '' : formatCents(valueCents)}
        onChange={(event) => onChange(parseCents(event.target.value))}
        disabled={disabled}
        required={required}
        aria-invalid={error ? true : undefined}
        aria-describedby={describedBy(id, error, hint)}
      />
    </Field>
  )
}
