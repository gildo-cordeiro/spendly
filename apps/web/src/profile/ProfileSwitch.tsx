import { Heart, User } from 'lucide-react'
import { cn } from '../lib/utils'
import { type Profile, useProfile } from './profileContext'

export function ProfileSwitch() {
  const { selected, account, select } = useProfile()
  const names = account?.members.map((member) => member.name.split(' ')[0]).join(' e ')
  const options: { value: Profile; label: string; detail?: string; icon: typeof User }[] = [
    { value: 'PERSONAL', label: 'Pessoal', icon: User },
    { value: 'COUPLE', label: 'Casal', detail: names, icon: Heart },
  ]
  return (
    <div role="group" aria-label="Perfil ativo" className="flex flex-col gap-1 rounded-2xl border border-border/70 bg-secondary/40 p-1">
      {options.map((option) => {
        const active = option.value === selected
        return (
          <button
            key={option.value}
            type="button"
            aria-pressed={active}
            onClick={() => select(option.value)}
            className={cn(
              'flex h-11 cursor-pointer items-center gap-3 rounded-xl px-3 text-left text-sm font-medium text-muted-foreground outline-none transition-all duration-200',
              'hover:text-foreground focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background',
              active && 'bg-card font-semibold text-foreground shadow-xs',
            )}
          >
            <option.icon className={cn('size-[18px]', active && 'text-primary')} aria-hidden="true" />
            <span className="flex min-w-0 flex-col leading-tight">
              <span>{option.label}</span>
              {option.detail && <span className="truncate text-xs font-normal text-muted-foreground">{option.detail}</span>}
            </span>
          </button>
        )
      })}
    </div>
  )
}
