import { CalendarClock, PieChart, Users } from 'lucide-react'
import { Outlet } from 'react-router'
import { BackgroundGlow } from '../../components/brand/BackgroundGlow'
import { BrandIcon } from '../../components/brand/BrandIcon'
import { BrandMark } from '../../components/brand/BrandMark'

const highlights = [
  { icon: PieChart, text: 'Orçamento 50/30/20 sem planilha manual' },
  { icon: CalendarClock, text: 'Parcelas distribuídas mês a mês' },
  { icon: Users, text: 'Despesas pessoais e do casal, sem confusão' },
]

export function AuthLayout() {
  return (
    <div className="relative grid min-h-dvh lg:grid-cols-[minmax(0,1fr)_minmax(0,1.1fr)]">
      <BackgroundGlow />
      <aside className="relative hidden overflow-hidden bg-linear-to-br from-primary-strong via-primary to-accent p-12 text-primary-foreground dark:from-secondary dark:via-card dark:to-background dark:text-foreground lg:flex lg:flex-col lg:justify-between">
        <div
          className="pointer-events-none absolute -top-24 -right-24 size-96 rounded-full bg-card/10 blur-2xl"
          aria-hidden="true"
        />
        <div
          className="pointer-events-none absolute -bottom-32 -left-16 size-96 rounded-full bg-foreground/15 blur-3xl"
          aria-hidden="true"
        />
        <span className="relative inline-flex items-center gap-2.5 font-display text-lg font-bold tracking-tight">
          <span
            className="grid size-9 place-items-center rounded-xl bg-card shadow-card"
            aria-hidden="true"
          >
            <BrandIcon className="size-6" />
          </span>
          spendly
        </span>
        <div className="relative flex max-w-md flex-col gap-6">
          <p className="text-4xl leading-tight font-bold tracking-tight text-balance">
            Suas finanças e as do casal, num lugar só.
          </p>
          <ul className="flex flex-col gap-3">
            {highlights.map(({ icon: Icon, text }) => (
              <li key={text} className="flex items-center gap-3 text-sm font-medium">
                <span
                  className="grid size-9 place-items-center rounded-lg bg-card/15 ring-1 ring-card/25"
                  aria-hidden="true"
                >
                  <Icon className="size-4" />
                </span>
                {text}
              </li>
            ))}
          </ul>
        </div>
        <p className="relative text-sm opacity-80">Organize, planeje e acompanhe cada mês.</p>
      </aside>
      <main className="flex items-center justify-center px-4 py-10 sm:px-8">
        <div className="flex w-full max-w-md animate-in flex-col gap-8 duration-500 fade-in slide-in-from-bottom-4">
          <BrandMark className="self-center lg:hidden" />
          <Outlet />
        </div>
      </main>
    </div>
  )
}
