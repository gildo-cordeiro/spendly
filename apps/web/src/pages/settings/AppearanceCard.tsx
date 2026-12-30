import { Monitor, Moon, Sun } from 'lucide-react'
import { useState } from 'react'
import { Card } from '../../components/app'
import { cn } from '../../lib/utils'
import { readThemeChoice, saveThemeChoice, type ThemeChoice } from '../../theme/theme'

const options = [
  { value: 'system', label: 'Automático', hint: 'Segue o sistema', icon: Monitor },
  { value: 'light', label: 'Claro', hint: 'Fundo claro', icon: Sun },
  { value: 'dark', label: 'Escuro', hint: 'Fundo escuro', icon: Moon },
] as const

export function AppearanceCard() {
  const [choice, setChoice] = useState<ThemeChoice>(readThemeChoice)

  function choose(next: ThemeChoice) {
    setChoice(next)
    saveThemeChoice(next)
  }

  return (
    <Card heading="Aparência">
      <div className="flex flex-col gap-4">
        <p className="text-sm text-muted-foreground">Vale só para este navegador.</p>
        <fieldset className="grid gap-3 sm:grid-cols-3">
          <legend className="sr-only">Tema</legend>
          {options.map(({ value, label, hint, icon: Icon }) => (
            <label
              key={value}
              className={cn(
                'flex cursor-pointer items-center gap-3 rounded-2xl border p-4 transition-colors has-focus-visible:ring-2 has-focus-visible:ring-ring',
                choice === value ? 'border-primary bg-secondary' : 'border-border/70 hover:bg-secondary/60',
              )}
            >
              <input
                type="radio"
                name="theme"
                className="sr-only"
                checked={choice === value}
                onChange={() => choose(value)}
              />
              <Icon className="size-5 text-primary" aria-hidden="true" />
              <span className="flex flex-col">
                <span className="font-semibold">{label}</span>
                <span className="text-sm text-muted-foreground">{hint}</span>
              </span>
            </label>
          ))}
        </fieldset>
      </div>
    </Card>
  )
}
