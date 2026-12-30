import { TextInput } from '../../components/app/TextInput'

interface RecurringUntilInputProps {
  value: string
  onChange: (value: string) => void
  error?: string
  disabled?: boolean
}

export function RecurringUntilInput({ value, onChange, error, disabled }: RecurringUntilInputProps) {
  return (
    <div className="flex items-end gap-2">
      <div className="flex-1">
        <TextInput
          label="Repetir até (opcional)"
          type="month"
          value={value}
          onChange={(event) => onChange(event.target.value)}
          error={error}
          hint="Mês da última cobrança. Vazio repete sem fim."
          disabled={disabled}
        />
      </div>
      {value !== '' && (
        <button
          type="button"
          className="mb-6 text-sm font-medium text-primary underline underline-offset-2"
          onClick={() => onChange('')}
          disabled={disabled}
        >
          Limpar
        </button>
      )}
    </div>
  )
}
