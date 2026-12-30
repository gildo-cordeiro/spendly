import type { Settlement, SettlementSettingsRequest } from '@spendly/api-client'
import { type FormEvent, type ReactNode, useId, useState } from 'react'
import { Alert, Button, Select, Switch, TextInput } from '../../components/app'
import { useModalBusy } from '../../components/app/modalBusy'
import { cn } from '../../lib/utils'
import { addMonths, currentReferenceMonth, formatReferenceMonth } from '../../lib/referenceMonth'

type Mode = 'EQUAL' | 'INCOME' | 'CUSTOM'

const fullBasisPoints = 10_000

type Props = {
  settlement: Settlement
  busy: boolean
  error?: string
  onSave: (request: SettlementSettingsRequest) => Promise<void>
  onCancel: () => void
}

function ModeOption({
  name,
  checked,
  title,
  description,
  onSelect,
  children,
}: {
  name: string
  checked: boolean
  title: string
  description: string
  onSelect: () => void
  children?: ReactNode
}) {
  const id = useId()
  return (
    <div className={cn('flex items-start gap-3 rounded-xl border p-3 text-sm', checked ? 'border-primary bg-secondary/50' : 'border-border/70')}>
      <input id={id} type="radio" name={name} className="mt-1 size-4 accent-primary" checked={checked} onChange={onSelect} />
      <div className="flex min-w-0 flex-1 flex-col gap-2">
        <label htmlFor={id} className="flex cursor-pointer flex-col">
          <span className="font-medium">{title}</span>
          <span className="text-xs text-muted-foreground">{description}</span>
        </label>
        {children}
      </div>
    </div>
  )
}

export function SettlementSettingsForm({ settlement, busy, error, onSave, onCancel }: Props) {
  useModalBusy(busy)
  const groupName = useId()
  const [first, second] = settlement.people
  const rule = settlement.rule
  const initialFirstPercent =
    rule.mode === 'CUSTOM' && rule.customBasisPoints != null
      ? Math.round((rule.customUserId === first?.id ? rule.customBasisPoints : fullBasisPoints - rule.customBasisPoints) / 100)
      : 50
  const thisMonth = currentReferenceMonth()
  const [enabled, setEnabled] = useState(settlement.enabled)
  const [mode, setMode] = useState<Mode>(rule.mode)
  const [firstPercent, setFirstPercent] = useState(String(initialFirstPercent))
  const [effectiveFrom, setEffectiveFrom] = useState(addMonths(thisMonth, 1))
  const [percentError, setPercentError] = useState<string>()

  const secondPercent = firstPercent === '' || Number.isNaN(Number(firstPercent)) ? '' : String(100 - Number(firstPercent))
  const monthOptions = [-3, -2, -1, 0, 1].map((offset) => {
    const value = addMonths(thisMonth, offset)
    const suffix = offset === 1 ? ' (próximo mês)' : offset === 0 ? ' (mês atual)' : ''
    return { value, label: `${formatReferenceMonth(value)}${suffix}` }
  })
  const pastMonth = effectiveFrom < thisMonth
  const splitChanged =
    mode !== rule.mode ||
    (mode === 'CUSTOM' && (rule.customUserId !== first?.id || Number(firstPercent) * 100 !== rule.customBasisPoints))

  function changeFirst(value: string) {
    setFirstPercent(value.replace(/\D/g, '').slice(0, 2))
  }

  function changeSecond(value: string) {
    const digits = value.replace(/\D/g, '').slice(0, 2)
    setFirstPercent(digits === '' ? '' : String(100 - Number(digits)))
  }

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    setPercentError(undefined)
    let split: SettlementSettingsRequest['split']
    if (enabled && splitChanged) {
      const percent = Number(firstPercent)
      if (mode === 'CUSTOM' && (!Number.isInteger(percent) || percent < 1 || percent > 99)) {
        setPercentError('Use uma porcentagem de 1 a 99.')
        return
      }
      split = {
        mode,
        effectiveFrom,
        customUserId: mode === 'CUSTOM' ? first?.id : undefined,
        customBasisPoints: mode === 'CUSTOM' ? percent * 100 : undefined,
      }
    }
    await onSave({ enabled, split })
  }

  return (
    <form className="flex flex-col gap-4" onSubmit={submit} aria-label="Configurar acerto de contas" noValidate>
      {error && (
        <Alert tone="error" role="alert">
          {error}
        </Alert>
      )}
      <Switch
        bordered
        label="Usar acerto de contas"
        description="Desligado, some do Casal e dos avisos. Nada é apagado e, ao religar, tudo volta."
        checked={enabled}
        onChange={setEnabled}
      />
      {enabled && first && second && (
        <>
          <fieldset className="flex flex-col gap-2">
            <legend className="mb-2 text-sm font-semibold">Como dividir as despesas do casal</legend>
            <ModeOption name={groupName} checked={mode === 'EQUAL'} onSelect={() => setMode('EQUAL')} title="Meio a meio (50/50)" description="Cada um arca com metade do total." />
            <ModeOption
              name={groupName}
              checked={mode === 'INCOME'}
              onSelect={() => setMode('INCOME')}
              title="Proporcional à renda do mês"
              description="Quem ganha mais paga uma parte maior, conforme as receitas do Casal no mês. Sem receita lançada, divide meio a meio."
            />
            <ModeOption name={groupName} checked={mode === 'CUSTOM'} onSelect={() => setMode('CUSTOM')} title="Personalizado" description="Você define a porcentagem de cada um.">
              {mode === 'CUSTOM' && (
                <div className="grid grid-cols-2 gap-3">
                  <TextInput label={`${first.name.split(' ')[0]} (%)`} inputMode="numeric" value={firstPercent} onChange={(event) => changeFirst(event.target.value)} error={percentError} />
                  <TextInput label={`${second.name.split(' ')[0]} (%)`} inputMode="numeric" value={secondPercent} onChange={(event) => changeSecond(event.target.value)} />
                </div>
              )}
            </ModeOption>
          </fieldset>
          {splitChanged && (
            <>
              <Select
                label="Vale a partir de"
                options={monthOptions}
                value={effectiveFrom}
                onChange={(event) => setEffectiveFrom(event.target.value)}
                hint="Meses anteriores mantêm a regra que tinham."
              />
              {pastMonth && <Alert>Escolher um mês passado recalcula o saldo daquele mês e dos seguintes que usam esta regra.</Alert>}
            </>
          )}
        </>
      )}
      <div className="form-actions">
        <Button variant="secondary" onClick={onCancel} disabled={busy}>
          Cancelar
        </Button>
        <Button type="submit" loading={busy}>
          {busy ? 'Salvando' : 'Salvar'}
        </Button>
      </div>
    </form>
  )
}
