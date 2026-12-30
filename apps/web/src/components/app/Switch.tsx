import { type ReactNode, useId } from 'react'
import { Label } from '@/components/ui/label'
import { Switch as ShadcnSwitch } from '@/components/ui/switch'
import { cn } from '@/lib/utils'

type SwitchProps = {
  label: ReactNode
  description?: ReactNode
  checked: boolean
  onChange: (checked: boolean) => void
  disabled?: boolean
  bordered?: boolean
  className?: string
}

export function Switch({ label, description, checked, onChange, disabled, bordered, className }: SwitchProps) {
  const id = useId()
  return (
    <div className={cn('flex items-start gap-3 text-sm', bordered && 'rounded-lg border p-3', className)}>
      <ShadcnSwitch id={id} className="mt-0.5" checked={checked} disabled={disabled} onCheckedChange={onChange} />
      <Label htmlFor={id} className="flex flex-col items-start gap-0.5">
        <span className={description ? 'font-medium' : undefined}>{label}</span>
        {description && <span className="text-xs font-normal text-muted-foreground">{description}</span>}
      </Label>
    </div>
  )
}
