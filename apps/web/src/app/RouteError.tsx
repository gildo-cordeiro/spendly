import { ArrowLeft } from 'lucide-react'
import { BackgroundGlow } from '../components/brand/BackgroundGlow'
import { buttonVariants } from '../components/app/buttonVariants'
import { PlaceholderPage } from '../pages/PlaceholderPage'

export function RouteError() {
  return (
    <main className="mx-auto flex max-w-2xl flex-col gap-6 px-4 py-12">
      <BackgroundGlow />
      <PlaceholderPage
        title="Algo deu errado"
        description="Não foi possível abrir esta página. Recarregue ou volte para o início."
      />
      <a className={buttonVariants({ variant: 'secondary', className: 'self-start' })} href="/">
        <ArrowLeft aria-hidden="true" />
        Voltar para o início
      </a>
    </main>
  )
}
