import { type ComponentProps, useId } from 'react'
import { Card as ShadcnCard, CardHeader } from '@/components/ui/card'
import { cn } from '@/lib/utils'

type CardProps = Omit<ComponentProps<'div'>, 'ref'> & {
  heading?: string
}

/** Cartão do shadcn. Com `heading`, vira uma região rotulada pelo título. */
export function Card({ heading, className, children, ...rest }: CardProps) {
  const headingId = useId()
  if (!heading) {
    return (
      <ShadcnCard {...rest} className={cn('gap-4 rounded-2xl p-5', className)}>
        {children}
      </ShadcnCard>
    )
  }
  return (
    <section {...rest} aria-labelledby={headingId} className={cn('flex flex-col', className)}>
      <ShadcnCard className="flex-1 gap-4 rounded-2xl p-5">
        <CardHeader className="px-0">
          <h2 id={headingId} className="text-base leading-none font-semibold tracking-tight">
            {heading}
          </h2>
        </CardHeader>
        {children}
      </ShadcnCard>
    </section>
  )
}
