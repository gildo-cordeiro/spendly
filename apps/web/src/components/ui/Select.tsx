import * as RadixSelect from '@radix-ui/react-select'
import { Check, ChevronDown } from 'lucide-react'
import { useId, useRef, useState } from 'react'
import { cn } from '../../lib/cn'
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
    <span className="flex min-w-0 items-center gap-2">
      {option.color && (
        <span className="size-2.5 shrink-0 rounded-full" style={{ backgroundColor: option.color }} aria-hidden="true" />
      )}
      <span className="truncate">{option.label}</span>
    </span>
  )
}

export function Select({
  label,
  options,
  placeholder,
  error,
  hint,
  value,
  onChange,
  disabled,
  name,
  className,
}: SelectProps) {
  const id = useId()
  const triggerRef = useRef<HTMLButtonElement>(null)
  const [container, setContainer] = useState<HTMLElement | undefined>()
  const selected = options.find((option) => option.value === value)

  return (
    <Field id={id} label={label} error={error} hint={hint}>
      <RadixSelect.Root
        value={value}
        onValueChange={(next) => onChange?.({ target: { value: next === EMPTY ? '' : next } })}
        onOpenChange={(open) => open && setContainer(triggerRef.current?.closest('dialog') ?? undefined)}
        disabled={disabled}
        name={name}
      >
        <RadixSelect.Trigger
          id={id}
          ref={triggerRef}
          className={cn(
            'group -mx-3.5 flex h-full min-w-0 flex-1 cursor-pointer items-center justify-between gap-2 rounded-xl bg-transparent px-3.5 text-left text-sm text-foreground outline-none',
            'disabled:cursor-not-allowed disabled:opacity-60 data-[placeholder]:text-muted-foreground',
            className,
          )}
          aria-invalid={error ? true : undefined}
          aria-describedby={describedBy(id, error, hint)}
        >
          <span className="min-w-0 flex-1 truncate">
            {selected ? <OptionLabel option={selected} /> : <RadixSelect.Value placeholder={placeholder} />}
          </span>
          <RadixSelect.Icon asChild>
            <ChevronDown
              className="size-4 shrink-0 text-muted-foreground transition-transform duration-200 group-data-[state=open]:rotate-180"
              aria-hidden="true"
            />
          </RadixSelect.Icon>
        </RadixSelect.Trigger>
        <RadixSelect.Portal container={container}>
          <RadixSelect.Content
            position="popper"
            sideOffset={6}
            collisionPadding={12}
            className={cn(
              'z-50 max-h-[min(20rem,var(--radix-select-content-available-height))] min-w-[var(--radix-select-trigger-width)] overflow-hidden rounded-xl border border-border bg-card text-card-foreground shadow-float',
              'data-[state=open]:animate-in data-[state=open]:fade-in-0 data-[state=open]:zoom-in-95',
              'data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=closed]:zoom-out-95',
            )}
          >
            <RadixSelect.Viewport className="w-full min-w-[var(--radix-select-trigger-width)] p-1">
              {placeholder && <SelectItem value={EMPTY} dataValue="" label={placeholder} muted />}
              {options.map((option) => (
                <SelectItem
                  key={option.value}
                  value={option.value}
                  dataValue={option.value}
                  label={option.label}
                  color={option.color}
                />
              ))}
            </RadixSelect.Viewport>
          </RadixSelect.Content>
        </RadixSelect.Portal>
      </RadixSelect.Root>
    </Field>
  )
}

type SelectItemProps = { value: string; dataValue: string; label: string; color?: string; muted?: boolean }

function SelectItem({ value, dataValue, label, color, muted }: SelectItemProps) {
  return (
    <RadixSelect.Item
      value={value}
      data-value={dataValue}
      className="relative flex min-h-10 cursor-pointer select-none items-center justify-between gap-2 rounded-lg px-2.5 text-sm outline-none data-[highlighted]:bg-secondary data-[state=checked]:font-semibold data-[disabled]:pointer-events-none data-[disabled]:opacity-50"
    >
      <span className="flex min-w-0 items-center gap-2">
        {color && <span className="size-2.5 shrink-0 rounded-full" style={{ backgroundColor: color }} aria-hidden="true" />}
        <RadixSelect.ItemText>
          <span className={cn('truncate', muted && 'text-muted-foreground')}>{label}</span>
        </RadixSelect.ItemText>
      </span>
      <RadixSelect.ItemIndicator>
        <Check className="size-4 text-primary" aria-hidden="true" />
      </RadixSelect.ItemIndicator>
    </RadixSelect.Item>
  )
}
