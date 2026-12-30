import type { MascotPreference } from '@spendly/api-client'
import { Check } from 'lucide-react'
import { useState } from 'react'
import { Button, Card } from '../../components/app'
import { cn } from '../../lib/utils'
import { characters, colorFolder, defaultMascot, mascotColors, mascotImage } from '../../mascot/mascotCatalog'
import { MascotImage } from '../../mascot/MascotImage'

type MascotPickerProps = {
  saved: MascotPreference | null
  busy: boolean
  onSave: (mascot: MascotPreference) => void
}

export function MascotPicker({ saved, busy, onSave }: MascotPickerProps) {
  const [draft, setDraft] = useState<MascotPreference>(saved ?? defaultMascot)
  const changed = saved === null || saved.character !== draft.character || colorFolder(saved.color) !== colorFolder(draft.color)
  return (
    <Card heading="Seu mascote">
      <div className="flex flex-col gap-6">
        <p className="text-sm text-muted-foreground">
          Escolha quem acompanha as suas finanças e a cor da pelagem. O mascote muda de humor conforme o mês.
        </p>
        <fieldset className="grid gap-4 sm:grid-cols-2">
          <legend className="sr-only">Personagem</legend>
          {characters.map((character) => {
            const selected = draft.character === character.value
            return (
              <label
                key={character.value}
                className={cn(
                  'flex cursor-pointer items-center gap-4 rounded-2xl border p-4 transition-colors has-focus-visible:ring-2 has-focus-visible:ring-ring',
                  selected ? 'border-primary bg-secondary' : 'border-border/70 hover:bg-secondary/60',
                )}
              >
                <input
                  type="radio"
                  name="mascot-character"
                  className="sr-only"
                  checked={selected}
                  onChange={() => setDraft({ ...draft, character: character.value })}
                />
                <MascotImage
                  src={mascotImage({ character: character.value, color: draft.color }, 'feliz')}
                  alt=""
                  animated={selected}
                  className="h-28 w-24 shrink-0"
                />
                <span className="flex flex-col gap-1">
                  <span className="flex items-center gap-2 font-semibold">
                    {character.label}
                    {selected && <Check className="size-4 text-primary" aria-hidden="true" />}
                  </span>
                  <span className="text-sm text-muted-foreground">{character.description}</span>
                </span>
              </label>
            )
          })}
        </fieldset>
        <fieldset className="flex flex-col gap-3">
          <legend className="mb-3 text-sm font-medium">Cor</legend>
          <div className="flex flex-wrap gap-3">
            {mascotColors.map((color) => {
              const selected = colorFolder(draft.color) === color.folder
              return (
                <label
                  key={color.folder}
                  title={color.label}
                  className={cn(
                    'flex size-10 cursor-pointer items-center justify-center rounded-full border-2 transition-transform has-focus-visible:ring-2 has-focus-visible:ring-ring has-focus-visible:ring-offset-2',
                    selected ? 'scale-110 border-foreground' : 'border-transparent',
                  )}
                  style={{ backgroundColor: `var(${color.token})` }}
                >
                  <input
                    type="radio"
                    name="mascot-color"
                    className="sr-only"
                    aria-label={color.label}
                    checked={selected}
                    onChange={() => setDraft({ ...draft, color: color.hex })}
                  />
                  {selected && <Check className="size-4 text-foreground" aria-hidden="true" />}
                </label>
              )
            })}
          </div>
        </fieldset>
        <div>
          <Button disabled={busy || !changed} onClick={() => onSave(draft)}>
            Salvar mascote
          </Button>
        </div>
      </div>
    </Card>
  )
}
