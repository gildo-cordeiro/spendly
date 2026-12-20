import { Sparkles } from 'lucide-react'
import { useEffect } from 'react'
import { Card } from '../components/ui'
import { PageHeader } from './PageHeader'

type PlaceholderPageProps = {
  title: string
  description: string
}

/** Tela ainda sem conteúdo: título, descrição e aviso de que a funcionalidade vem depois. */
export function PlaceholderPage({ title, description }: PlaceholderPageProps) {
  useEffect(() => {
    document.title = `${title} · Spendly`
  }, [title])

  return (
    <div className="flex flex-col gap-6">
      <PageHeader title={title} />
      <Card className="flex items-start gap-4 p-6">
        <span
          className="grid size-11 shrink-0 place-items-center rounded-xl bg-linear-to-br from-primary/15 to-accent/25 text-primary"
          aria-hidden="true"
        >
          <Sparkles className="size-5" />
        </span>
        <p className="pt-2.5 text-muted-foreground">{description}</p>
      </Card>
    </div>
  )
}
