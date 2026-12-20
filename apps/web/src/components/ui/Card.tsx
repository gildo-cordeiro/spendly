import { type HTMLAttributes, useId } from 'react'
import { cn } from '../../lib/cn'

type CardProps = HTMLAttributes<HTMLElement> & {
  heading?: string
}

const cardClass = 'rounded-2xl border border-border/70 bg-card p-5 text-card-foreground shadow-card'

/** Cartão branco com borda suave e sombra leve. Com `heading`, vira uma seção rotulada. */
export function Card({ heading, className, children, ...rest }: CardProps) {
  const headingId = useId()
  if (!heading) {
    return (
      <div {...rest} className={cn(cardClass, className)}>
        {children}
      </div>
    )
  }
  return (
    <section {...rest} className={cn(cardClass, className)} aria-labelledby={headingId}>
      <h2 id={headingId} className="mb-4 text-base font-semibold tracking-tight">
        {heading}
      </h2>
      {children}
    </section>
  )
}
